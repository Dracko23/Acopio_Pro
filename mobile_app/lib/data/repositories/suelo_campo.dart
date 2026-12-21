import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../local/app_database.dart';
import '../services/territorio.dart';
import 'trabajo_campo.dart';

enum OrigenSuelo {
  campo('Observación de campo'),
  laboratorio('Laboratorio'),
  modelo('Estimación de modelo');

  const OrigenSuelo(this.etiqueta);
  final String etiqueta;
}

const camposSuelo = {
  'tipo': 'Tipo o textura del suelo',
  'uso': 'Uso de la tierra',
  'fuenteAgua': 'Fuente de agua',
  'agua': 'Agua disponible y unidad',
  'cultivo': 'Cultivo',
  'pastura': 'Pasturas',
  'profundidad': 'Profundidad de la muestra (cm)',
  'ph': 'pH',
  'organica': 'Materia orgánica (%)',
  'elevacion': 'Elevación (m)',
  'pendiente': 'Pendiente (%)',
  'nota': 'Observaciones y otros resultados',
};

const numerosSuelo = {'ph', 'organica', 'elevacion', 'pendiente', 'area'};
String? validarDatoSuelo(String campo, String dato) {
  if (dato.trim().isEmpty) return null;
  if (!numerosSuelo.contains(campo)) return null;
  final valor = double.tryParse(dato.trim().replaceAll(',', '.'));
  if (valor == null || !valor.isFinite) {
    return 'Usa un número con su unidad indicada';
  }
  if (campo == 'ph' && (valor < 0 || valor > 14)) {
    return 'Escribe un pH entre 0 y 14';
  }
  if (campo == 'organica' && (valor < 0 || valor > 100)) {
    return 'Usa un porcentaje entre 0 y 100';
  }
  if (campo == 'pendiente' && valor < 0) {
    return 'La pendiente debe ser positiva o cero';
  }
  if (campo == 'area' && valor <= 0) {
    return 'La superficie debe ser mayor que cero';
  }
  return null;
}

typedef NotaSuelo = ({
  String id,
  String nombre,
  DateTime fecha,
  String fuente,
  OrigenSuelo origen,
  String? parcela,
  double? area,
  Map<String, String> datos,
  bool foto
});

/// Persistencia privada por finca. La foto viaja en la misma transacción y nunca
/// entra en la cola de evidencias de entregas o publicaciones.
class SueloRepository {
  SueloRepository(this.db, this.finca);
  final AppDatabase db;
  final String finca;
  Future<void> _preparar() async {
    if (finca.trim().isEmpty) {
      throw const FormatException('Primero selecciona tu finca.');
    }
    await db.customStatement('''CREATE TABLE IF NOT EXISTS suelo_campo(
      id TEXT PRIMARY KEY, finca TEXT NOT NULL, nombre TEXT NOT NULL, fecha INTEGER NOT NULL,
      origen TEXT NOT NULL, fuente TEXT NOT NULL, parcela TEXT, area REAL CHECK(area>0),
      datos TEXT NOT NULL, foto BLOB CHECK(length(foto) BETWEEN 1 AND 6000000))''');
    await db.customStatement(
        'CREATE INDEX IF NOT EXISTS suelo_finca_fecha ON suelo_campo(finca, fecha DESC)');
  }

  Future<String> guardar({
    required String nombre,
    required DateTime fecha,
    required OrigenSuelo origen,
    required Map<String, String> datos,
    String fuente = '',
    String? parcela,
    double? hectareas,
    Uint8List? foto,
  }) async {
    final guardados = {
      for (final d in datos.entries)
        if (d.value.trim().isNotEmpty) d.key: d.value.trim()
    };
    if (nombre.trim().isEmpty ||
        nombre.trim().length > 100 ||
        fecha.isAfter(DateTime.now()) ||
        fuente.length > 200 ||
        (origen != OrigenSuelo.campo && fuente.trim().isEmpty) ||
        (hectareas != null && (!hectareas.isFinite || hectareas <= 0)) ||
        (foto != null && (foto.isEmpty || foto.length > 6000000)) ||
        guardados.entries.any((e) =>
            !camposSuelo.containsKey(e.key) ||
            e.value.length > 1000 ||
            validarDatoSuelo(e.key, e.value) != null) ||
        (guardados.isEmpty &&
            foto == null &&
            hectareas == null &&
            parcela == null)) {
      throw const FormatException(
          'Revisa los datos de la parcela y el origen.');
    }
    await _preparar();
    final id = const Uuid().v4();
    return db.transaction(() async {
      double? area = hectareas;
      String sitio = nombre.trim();
      if (parcela != null) {
        final fila = await db.customSelect(
            "SELECT nombre,metros FROM trabajo_campo WHERE finca=? AND id=? AND tipo='parcela' AND finalizado=1",
            variables: [
              Variable.withString(finca),
              Variable.withString(parcela)
            ]).getSingleOrNull();
        if (fila == null) {
          throw const FormatException(
              'La parcela ya no está disponible en esta finca.');
        }
        area = fila.read<double>('metros') / 10000;
        sitio = fila.read<String>('nombre');
      }
      await db.customStatement(
          'INSERT INTO suelo_campo (id,finca,nombre,fecha,origen,fuente,parcela,area,datos,foto) VALUES(?,?,?,?,?,?,?,?,?,?)',
          [
            id,
            finca,
            sitio,
            fecha.millisecondsSinceEpoch,
            origen.name,
            fuente.trim(),
            parcela,
            area,
            jsonEncode(guardados),
            foto
          ]);
      return id;
    });
  }

  Future<List<NotaSuelo>> historial() async {
    await _preparar();
    final filas = await db.customSelect(
        '''SELECT id,nombre,fecha,origen,fuente,parcela,area,datos,foto IS NOT NULL AS imagen
    FROM suelo_campo WHERE finca=? ORDER BY fecha DESC,rowid DESC''',
        variables: [Variable.withString(finca)]).get();
    return [
      for (final r in filas)
        (
          id: r.read<String>('id'),
          nombre: r.read<String>('nombre'),
          fecha: DateTime.fromMillisecondsSinceEpoch(r.read<int>('fecha')),
          origen: OrigenSuelo.values.byName(r.read<String>('origen')),
          fuente: r.read<String>('fuente'),
          parcela: r.readNullable<String>('parcela'),
          area: r.readNullable<double>('area'),
          datos: (jsonDecode(r.read<String>('datos')) as Map)
              .cast<String, String>(),
          foto: r.read<int>('imagen') == 1
        )
    ];
  }

  Future<Uint8List?> foto(String id) async {
    await _preparar();
    final row = await db.customSelect(
        'SELECT foto FROM suelo_campo WHERE finca=? AND id=?',
        variables: [
          Variable.withString(finca),
          Variable.withString(id)
        ]).getSingleOrNull();
    return row?.readNullable<Uint8List>('foto');
  }

  Future<void> quitar(String id) async {
    await _preparar();
    await db.customStatement(
        'DELETE FROM suelo_campo WHERE finca=? AND id=?', [finca, id]);
  }

  Future<void> _estrellas() async {
    if (finca.trim().isEmpty) throw const FormatException('Elige una finca.');
    await db.customStatement('''CREATE TABLE IF NOT EXISTS favoritos_campo(
    finca TEXT NOT NULL, lugar TEXT NOT NULL REFERENCES lugares_campo(id) ON DELETE CASCADE,PRIMARY KEY(finca,lugar))''');
  }

  Future<Set<String>> favoritos() async {
    if (finca.trim().isEmpty) return {};
    await _estrellas();
    final filas = await db.customSelect(
        'SELECT lugar FROM favoritos_campo JOIN lugares_campo ON lugares_campo.id=lugar WHERE finca=?',
        variables: [Variable.withString(finca)]).get();
    return {for (final r in filas) r.read<String>('lugar')};
  }

  Future<void> favorito(String id, bool marcar) async {
    await _estrellas();
    if (marcar) {
      await db.customStatement(
          'INSERT OR IGNORE INTO favoritos_campo(finca,lugar) SELECT ?,id FROM lugares_campo WHERE id=?',
          [finca, id]);
    } else {
      await db.customStatement(
          'DELETE FROM favoritos_campo WHERE finca=? AND lugar=?', [finca, id]);
    }
  }
}

/// Una consulta de cinco celdas Copernicus GLO-90. Diferencias centrales
/// en m/m entre los vecinos norte-sur y este-oeste del punto redondeado.
Future<({double altura, double pendiente})> estimarRelieve(
    http.Client cliente, Coordenada p) async {
  if (!p.lat.isFinite ||
      !p.lon.isFinite ||
      p.lat.abs() > 89.99 ||
      p.lon.abs() > 179.99) {
    throw const FormatException();
  }
  final x = double.parse(p.lon.toStringAsFixed(3)),
      y = double.parse(p.lat.toStringAsFixed(3));
  final puntos = [
    (lat: y, lon: x),
    (lat: y + .001, lon: x),
    (lat: y - .001, lon: x),
    (lat: y, lon: x + .001),
    (lat: y, lon: x - .001)
  ];
  final url = Uri.https('api.open-meteo.com', '/v1/elevation', {
    'latitude': puntos.map((p) => p.lat.toStringAsFixed(3)).join(','),
    'longitude': puntos.map((p) => p.lon.toStringAsFixed(3)).join(','),
  });
  final r = await cliente.get(url).timeout(const Duration(seconds: 15));
  if (r.statusCode != 200) throw const FormatException();
  final z = jsonDecode(r.body)['elevation'];
  if (z is! List ||
      z.length != 5 ||
      z.any((v) => v is! num || !v.isFinite || v < -500 || v > 9000)) {
    throw const FormatException();
  }
  final dy = (z[1] - z[2]) / distanciaCampo(puntos[1], puntos[2]);
  final dx = (z[3] - z[4]) / distanciaCampo(puntos[3], puntos[4]);
  return (
    altura: (z[0] as num).toDouble(),
    pendiente: 100 * math.sqrt(dx * dx + dy * dy)
  );
}
