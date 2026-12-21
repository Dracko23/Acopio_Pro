import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/comunidad_rural_models.dart';
import '../local/app_database.dart';
import 'ecosistema_rural_repository_impl.dart';

typedef FichaRed = ({PublicacionComunidadModel p, Map<String, dynamic> datos});
typedef Mensaje = Map<String, dynamic>;

class RedCampo {
  RedCampo(this.db) : base = EcosistemaRuralRepositoryImpl(database: db);
  final AppDatabase db;
  final EcosistemaRuralRepositoryImpl base;
  static const temas = [
    'Experiencia',
    'Pregunta',
    'Producción lechera',
    'Cultivos',
    'Quesería',
    'Granizada',
    'Helada',
    'Sequía',
    'Inundación',
    'Lluvia intensa',
    'Caminos afectados',
    'Falta de agua',
    'Daños en parcelas',
    'Problemas de recolección'
  ];
  static const limite = 100 * 1024 * 1024;
  static const uuid = Uuid();
  Future<List<FichaRed>> leer() async {
    final fichas = await db.customSelect(
        '''SELECT r.id,tema,departamento,r.org,propio,formato,lat,lon,util,
      COALESCE(length(archivo),(SELECT sum(length(datos)) FROM video_campo v WHERE v.id=r.id)) tam,EXISTS(SELECT 1 FROM red_cola c WHERE c.publicacion=r.id) pendiente,
      EXISTS(SELECT 1 FROM red_denuncias d WHERE d.publicacion=r.id) denunciada
      FROM red_campo r''').get();
    final mapa = {for (final f in fichas) f.data['id']: f.data};
    final posts = await base.getPublicacionesComunidad();
    posts.sort((a, b) => b.fechaUtc.compareTo(a.fechaUtc));
    return [
      for (final p in posts)
        if (!p.esDemo) (p: p, datos: mapa[p.id] ?? <String, dynamic>{})
    ];
  }

  Future<Uint8List?> archivo(String id) async =>
      (await db.customSelect('SELECT archivo FROM red_campo WHERE id=?',
              variables: [Variable.withString(id)]).getSingleOrNull())
          ?.data['archivo'] as Uint8List?;
  // El reproductor y la captura usan archivos privados. Los bloques permiten
  // conservar la atomicidad de la publicación y leer videos anteriores.
  Stream<List<int>> bloques(String id) async* {
    final v = Variable.withString(id);
    int i = 0;
    while (true) {
      final fila = await db.customSelect(
          'SELECT datos FROM video_campo WHERE id=? AND parte=?',
          variables: [v, Variable.withInt(i)]).getSingleOrNull();
      if (fila == null) break;
      yield fila.read<Uint8List>('datos');
      i++;
    }
    if (i != 0) return;
    for (int offset = 1;; offset += 65536) {
      final f = await db.customSelect(
          'SELECT substr(archivo,?,65536) parte FROM red_campo WHERE id=?',
          variables: [Variable.withInt(offset), v]).getSingleOrNull();
      final b = f?.readNullable<Uint8List>('parte');
      if (b == null || b.isEmpty) return;
      yield b;
    }
  }

  Future<void> _ponerVideo(
      String id, Stream<List<int>> partes, int longitud) async {
    int i = 0, n = 0;
    await for (final b in partes) {
      n += b.length;
      if (n > longitud) throw const FormatException('Video demasiado grande.');
      await db.customStatement('INSERT INTO video_campo VALUES(?,?,?)',
          [id, i++, b is Uint8List ? b : Uint8List.fromList(b)]);
    }
    if (n != longitud || n == 0) {
      throw const FormatException('Video incompleto.');
    }
  }

  Future<void> reproducible(String id, File archivo) async {
    await bloques(id).pipe(archivo.openWrite());
    if (await archivo.length() == 0) {
      throw const FormatException('Video fuera de la caché.');
    }
  }

  Future<int> usados() async => (await db
          .customSelect(
              'SELECT coalesce(sum(length(archivo)),0)+(SELECT coalesce(sum(length(datos)),0) FROM video_campo) n FROM red_campo')
          .getSingle())
      .read<int>('n');
  Future<void> _cola(String? org, String id, Mensaje evento) async {
    if (org == null) return;
    await db.customStatement(
        'INSERT OR IGNORE INTO red_enviados VALUES(?)', [evento['id']]);
    await db.customStatement('INSERT INTO red_cola VALUES(?,?,?,?)',
        [evento['id'], id, org, jsonEncode(evento)]);
  }

  Future<String> crear(
          {required String texto,
          required String tema,
          required String alias,
          required String municipio,
          required String comunidad,
          required String departamento,
          String? org,
          Uint8List? archivo,
          File? video,
          String? borrador,
          String? formato,
          double? lat,
          double? lon}) =>
      db.transaction(() async {
        if (texto.trim().length < 5 ||
            texto.length > 1500 ||
            !temas.contains(tema) ||
            [alias, municipio, comunidad, departamento]
                .any((s) => s.trim().isEmpty || s.length > 80)) {
          throw const FormatException(
              'Completa la ubicación, el alias y una descripción de al menos 5 letras.');
        }
        final largo = video == null ? 0 : await video.length();
        if ((video != null &&
                (formato != 'video' ||
                    archivo != null ||
                    largo < 1 ||
                    largo > 12582912)) ||
            (archivo != null &&
                (archivo.isEmpty ||
                    archivo.length > 12582912 ||
                    !['foto', 'video'].contains(formato))) ||
            (archivo == null && video == null && formato != null)) {
          throw const FormatException('Archivo no válido.');
        }
        if (await usados() + (archivo?.length ?? largo) > limite) {
          throw const FormatException(
              'Ya no hay espacio en Comunidad. Retira archivos que no necesites.');
        }
        final id = uuid.v4();
        final evento = {
          'id': id,
          'tipo': 'post',
          'padre': id,
          'texto': texto.trim(),
          'alias': alias.trim(),
          'tema': tema,
          'municipio': municipio.trim(),
          'comunidad': comunidad.trim(),
          'departamento': departamento.trim(),
          'formato': formato,
          'fecha': DateTime.now().millisecondsSinceEpoch,
          if (lat != null && lon != null) ...{
            'lat': (lat * 10).round() / 10,
            'lon': (lon * 10).round() / 10
          }
        };
        await _aplicar(evento, org, propio: true, bytes: archivo);
        if (video != null) await _ponerVideo(id, video.openRead(), largo);
        if (borrador != null) {
          await db.customStatement(
              'DELETE FROM borradores_campo WHERE clave=?', [borrador]);
        }
        await _cola(org, id, evento);
        return id;
      });
  Future<void> comentar(FichaRed f, String texto, String alias) =>
      db.transaction(() async {
        if (texto.length > 600 || alias.trim().isEmpty || alias.length > 80) {
          throw const FormatException('Revisa tu alias y comentario.');
        }
        final c = await base.responderPublicacion(
            publicacionId: f.p.id,
            autorAlias: alias,
            procedencia: ProcedenciaPublicacion.experienciaPersonal,
            contenido: texto);
        await _cola(f.datos['org'], f.p.id, {
          'id': c.id,
          'tipo': 'comentario',
          'padre': f.p.id,
          'texto': c.contenido,
          'alias': c.autorAlias,
          'fecha': c.fechaUtc.millisecondsSinceEpoch
        });
      });
  Future<void> util(FichaRed f) => db.transaction(() async {
        await db.customStatement(
            "INSERT OR IGNORE INTO red_campo(id,tema,departamento,propio) VALUES(?,?,?,0)",
            [f.p.id, f.p.categoria.etiqueta, '']);
        final r = await db.customUpdate(
            'UPDATE red_campo SET util=1 WHERE id=? AND util=0',
            variables: [Variable.withString(f.p.id)]);
        if (r == 1) {
          await base.votarUtilPublicacion(f.p.id);
          await _cola(f.datos['org'], f.p.id,
              {'id': uuid.v4(), 'tipo': 'util', 'padre': f.p.id});
        }
      });
  Future<void> ocultar(FichaRed f,
          {required bool eliminar,
          bool administrador = false,
          String motivo = 'Contenido inapropiado'}) =>
      db.transaction(() async {
        final row = await db.customSelect(
            'SELECT propio,org FROM red_campo WHERE id=?',
            variables: [Variable.withString(f.p.id)]).getSingleOrNull();
        if (eliminar && row?.data['propio'] != 1 && !administrador) {
          throw StateError('Sin permiso');
        }
        final evento = {
          'id': uuid.v4(),
          'tipo': eliminar ? 'borrar' : 'denuncia',
          'padre': f.p.id,
          if (!eliminar) 'texto': motivo
        };
        if (eliminar) {
          await db.customStatement(
              'DELETE FROM red_cola WHERE publicacion=?', [f.p.id]);
          await _aplicar(evento, row?.data['org']);
        } else {
          await base.reportarPublicacion(publicacionId: f.p.id, motivo: motivo);
        }
        await _cola(row?.data['org'], f.p.id, evento);
      });
  Future<void> _aplicar(Mensaje e, String? org,
      {bool propio = false, Uint8List? bytes}) async {
    final id = e['id'] as String, padre = e['padre'] as String;
    switch (e['tipo']) {
      case 'post':
        final cat = switch (e['tema']) {
          'Producción lechera' => 'PRODUCCION_LECHE',
          'Quesería' => 'QUESERIA_DERIVADOS',
          _ => 'AGRICULTURA_CULTIVOS'
        };
        await db.customStatement(
            """INSERT OR IGNORE INTO comunidad_publicaciones(id,titulo,municipio,comunidad,categoria,tipo_explotacion,especie,raza,temporada,problema,solucion_propuesta,resultado_observado,autor_alias,procedencia,fecha_utc)
         VALUES(?,?,?,?,?,'','','','',?,'','',?,'EXPERIENCIA_PERSONAL',?)""",
            [
              id,
              e['tema'],
              e['municipio'],
              e['comunidad'],
              cat,
              e['texto'],
              e['alias'],
              e['fecha']
            ]);
        await db.customStatement(
            'INSERT OR IGNORE INTO red_campo(id,tema,departamento,org,propio,formato,archivo,lat,lon) VALUES(?,?,?,?,?,?,?,?,?)',
            [
              id,
              e['tema'],
              e['departamento'],
              org,
              propio ? 1 : 0,
              e['formato'],
              bytes,
              e['lat'],
              e['lon']
            ]);
      case 'comentario':
        await db.customStatement(
            """INSERT OR IGNORE INTO comunidad_respuestas(id,publicacion_id,autor_alias,procedencia,contenido,fecha_utc)
          SELECT ?,id,?,'EXPERIENCIA_PERSONAL',?,? FROM comunidad_publicaciones WHERE id=?""",
            [id, e['alias'], e['texto'], e['fecha'], padre]);
      case 'util':
        await base.votarUtilPublicacion(padre);
      case 'denuncia':
        await db.customStatement(
            'INSERT OR IGNORE INTO red_denuncias VALUES(?,?,?)',
            [id, padre, e['texto']]);
      case 'borrar':
        await db.customStatement(
            'DELETE FROM comunidad_publicaciones WHERE id=? AND EXISTS(SELECT 1 FROM red_campo WHERE id=? AND org IS ?)',
            [padre, padre, org]);
        await db.customStatement(
            'DELETE FROM red_denuncias WHERE publicacion=?', [padre]);
    }
  }

  Future<bool> intercambiar(
      String org, Future<Mensaje> Function(Mensaje) enviar) async {
    bool cambio = false;
    for (var i = 0; i < 12; i++) {
      final v = [Variable.withString(org)];
      final cursor = (await db
                  .customSelect('SELECT ultimo FROM red_avance WHERE org=?',
                      variables: v)
                  .getSingleOrNull())
              ?.data['ultimo'] ??
          0;
      final fila = await db
          .customSelect(
              'SELECT * FROM red_cola WHERE org=? ORDER BY rowid LIMIT 1',
              variables: v)
          .getSingleOrNull();
      final Mensaje? evento =
          fila == null ? null : jsonDecode(fila.read<String>('datos'));
      if (evento?['formato'] != null) {
        final media =
            await bloques(evento!['id']).transform(base64.encoder).join();
        if (media.isNotEmpty) evento['media'] = media;
      }
      final r = await enviar({'cursor': cursor, 'evento': evento});
      final eventos = r['eventos'] as List;
      if (eventos.isEmpty && fila == null) break;
      await db.transaction(() async {
        if (fila != null) {
          await db.customStatement(
              'DELETE FROM red_cola WHERE id=?', [fila.data['id']]);
        }
        for (final dato in eventos) {
          final e = dato['valor'] as Mensaje;
          if ((await db.customSelect('SELECT 1 FROM red_enviados WHERE id=?',
                  variables: [Variable.withString(e['id'])]).get())
              .isEmpty) {
            Uint8List? b;
            if (e['formato'] == 'video' && e['media'] is String) {
              final texto = e['media'] as String;
              final largo = texto.length ~/ 4 * 3 -
                  (texto.endsWith('==')
                      ? 2
                      : texto.endsWith('=')
                          ? 1
                          : 0);
              await _aplicar(e, org, propio: dato['mio'] == true);
              if (largo > 0 &&
                  largo <= 12582912 &&
                  await usados() + largo <= limite) {
                Stream<List<int>> partes() async* {
                  for (int i = 0; i < texto.length; i += 65536) {
                    yield base64Decode(
                        texto.substring(i, (i + 65536).clamp(0, texto.length)));
                  }
                }

                await _ponerVideo(e['id'], partes(), largo);
              }
            } else {
              if (e['media'] != null) {
                b = base64Decode(e['media']);
                if (await usados() + b.length > limite) b = null;
              }
              await _aplicar(e, org, bytes: b, propio: dato['mio'] == true);
            }
          }
          await db.customStatement(
              'INSERT OR REPLACE INTO red_avance VALUES(?,?)',
              [org, dato['numero']]);
        }
      });
      cambio = true;
    }
    return cambio;
  }
}
