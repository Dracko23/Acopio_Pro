import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'captura_campo.dart';
import '../repositories/red_campo.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../local/app_database.dart';

typedef Datos = Map<String, dynamic>;

class DiferenciaEntrega {
  const DiferenciaEntrega(
      this.local, this.remota, this.revision, this.admiteLocal);
  final Datos local, remota;
  final int revision;
  final bool admiteLocal;

  static String describir(Datos v) => [
        if (v['fecha_hora_utc'] case final int segundos)
          DateFormat('dd/MM/yyyy HH:mm')
              .format(DateTime.fromMillisecondsSinceEpoch(segundos * 1000)),
        '${v['litros']} L',
        if (v['comprador_nombre'] != null) v['comprador_nombre'],
        if (v['precio_pactado_bs'] != null) 'Bs ${v['precio_pactado_bs']}/L',
        v['estado'] == 'ANULADA' ? 'Anulada' : 'Declarada',
        v['observaciones'],
      ].where((s) => s != null && s != '').join(' · ');
}

/// Los registros locales son la cola durable. Solo se confirma una revisión
/// después de aplicar sus dependencias en la misma transacción.
class JornadaSync extends ChangeNotifier {
  DiferenciaEntrega? diferencia;
  String? get organizacion =>
      _cuenta?['red'] == true ? _cuenta!['org'] as String : null;
  String? get rol => _cuenta?['role'] as String?;
  final cambiosRed = ValueNotifier<int>(0);
  // Las dos versiones se archivan antes de aplicar la elección del usuario.
  Future<void> resolver(DiferenciaEntrega d, {required bool usarLocal}) async {
    if (!activo ||
        _closed ||
        _busy ||
        d != diferencia ||
        usarLocal && !d.admiteLocal) {
      return;
    }
    _busy = true;
    try {
      final key = 'declaracion/${d.local['id']}';
      await db.transaction(() async {
        if (!mapEquals((await _rows())[key], d.local)) {
          throw StateError('Cambio posterior');
        }
        await db.customStatement(
            'INSERT INTO decisiones_entrega(productor_id,fecha_ms,local,remota,uso_local) VALUES(?,?,?,?,?)',
            [
              _productor,
              DateTime.now().millisecondsSinceEpoch,
              jsonEncode(d.local),
              jsonEncode(d.remota),
              usarLocal ? 1 : 0
            ]);
        if (!usarLocal) {
          await _insertar('declaracion', d.remota, true);
          await db.customStatement(
              'UPDATE entregas_declaradas SET sync_status=0 WHERE id=? AND productor_id=?',
              [d.local['id'], _productor]);
          if ((await db
                  .customSelect(
                      'SELECT 1 FROM saldo_ordeno WHERE disponible < -0.000001 LIMIT 1')
                  .get())
              .isNotEmpty) {
            throw StateError('Sin saldo');
          }
        }
        await db.customStatement(
            'INSERT OR REPLACE INTO revisiones_jornada VALUES(?,?,?)',
            [key, d.revision, jsonEncode(d.remota)]);
      });
      diferencia = null;
      onRecepcion?.call();
    } catch (_) {
      _mensaje(
          'No se aplicó el cambio. Revisa los litros disponibles y vuelve a consultar.');
      return;
    } finally {
      _busy = false;
    }
    await actualizar();
  }

  Future<void> _comparar() async {
    final remoto = await _http('jornada', {..._cuenta!, 'changes': []});
    final filas = await _rows();
    for (final r in await db
        .customSelect(
            "SELECT * FROM revisiones_jornada WHERE clave LIKE 'declaracion/%'")
        .get()) {
      final key = r.read<String>('clave');
      final local = filas[key];
      final item = remoto[key];
      if (local == null ||
          item == null ||
          jsonEncode(local) == r.read<String>('datos')) {
        continue;
      }
      final otra = {
        for (final k in _fields['declaracion']!.split(' ')) k: item['data'][k]
      };
      final cerrada = otra['estado'] == 'ANULADA' ||
          remoto.entries.any((e) =>
              e.key.startsWith('recepcion/') &&
              e.value['data']['declaracion_id'] == local['id']);
      if (key != 'declaracion/${otra['id']}' ||
          mapEquals(local, otra) ||
          (!cerrada && item['rev'] == r.read<int>('revision'))) {
        continue;
      }
      if (activo && !_closed) {
        diferencia = DiferenciaEntrega(
            local, otra, item['rev'] as int, !cerrada && _puede('declaracion'));
      }
      break;
    }
  }

  JornadaSync(this.db,
      {http.Client? client, this.intervalo = const Duration(seconds: 30)})
      : _client = client ?? http.Client();
  final AppDatabase db;
  final http.Client _client;
  final Duration intervalo;
  Timer? _retry;
  int _fallosConsecutivos = 0;
  int get fallosConsecutivos => _fallosConsecutivos;
  Duration calcularEsperaReintento() {
    if (_fallosConsecutivos <= 0) return intervalo;
    final factor = 1 << (_fallosConsecutivos - 1).clamp(0, 4);
    final calculado = intervalo * factor;
    const maximo = Duration(minutes: 5);
    return calculado > maximo ? maximo : calculado;
  }

  String _token = '', _url = '', _productor = '';
  Datos? _cuenta;
  String estado = 'Solo en este dispositivo';
  bool _busy = false, _closed = false;
  bool get administrador => _cuenta?['role'] == 'administrador';

  Future<String> resumenTecnico() async {
    if (!administrador) {
      throw StateError('Se necesita acceso de administración');
    }
    final r = await db
        .customSelect(
            'SELECT (SELECT COUNT(*) FROM revisiones_jornada) AS filas,(SELECT COUNT(*) FROM cola_fotos WHERE pendiente=1) AS fotos')
        .getSingle();
    return 'Revisiones locales: ${r.read<int>('filas')}\nFotos en espera: ${r.read<int>('fotos')}';
  }

  bool get activo => _cuenta != null;
  bool permite(String finca, String operacion) =>
      finca.isNotEmpty && (!activo || _productor == finca && _puede(operacion));
  Future<bool> accesoLocal(String finca) async {
    if (finca.isEmpty) return false;
    final fila = await db
        .customSelect('SELECT identidad FROM vinculo_jornada')
        .getSingleOrNull();
    if (fila == null) return !activo;
    return activo &&
        _productor == finca &&
        fila.read<String>('identidad') ==
            jsonEncode([
              _url,
              _cuenta!['org'],
              _cuenta!['farm'],
              _cuenta!['user'],
              finca
            ]);
  }

  String get identidad => activo
      ? '${_cuenta!['user']} · ${_cuenta!['org']} · ${_cuenta!['farm']} · ${_cuenta!['role']}'
      : '';
  void _mensaje(String s) {
    if (!_closed) {
      estado = s;
      notifyListeners();
    }
  }

  static const _fields = {
    'animal':
        'id codigo_identificacion nombre raza fecha_nacimiento_utc estado_productivo produccion_individual_litros total_partos notas',
    'ordeno': 'id fecha_utc turno litros vacas_en_ordeno destino observaciones',
    'declaracion':
        'id comprador_nombre origen_ordeno_id fecha_hora_utc litros precio_pactado_bs estado observaciones updated_at_ms fecha_creacion fecha_actualizacion',
    'recepcion':
        'id codigo_lote_trazabilidad origen_ordeno_id fecha_hora_entrega cantidad_litros tipo_envase estado_operativo observaciones declaracion_id rechazados control_id temperatura_celsius prueba_alcohol_aprobada densidad motivo_rechazo fecha_evaluacion',
    'cuenta':
        'id entrega_id comprador_id comprador_nombre fecha_entrega_utc litros precio_pactado_bs descuentos_bs total_esperado_bs comprobante_local observaciones',
    'pago':
        'id liquidacion_id fecha_pago_utc monto_bs metodo_pago referencia_comprobante registrado_por_perfil',
  };
  static const _queries = {
    'animal': 'SELECT * FROM animales_hato WHERE productor_id=? AND es_demo=0',
    'ordeno':
        'SELECT * FROM registros_ordeno WHERE productor_id=? AND es_demo=0',
    'declaracion':
        'SELECT * FROM entregas_declaradas WHERE productor_id=? AND is_deleted=0',
    'recepcion':
        '''SELECT e.*,r.declaracion_id,CASE WHEN e.estado_operativo='RECHAZADA' THEN e.cantidad_litros ELSE r.rechazados END rechazados,
 c.id control_id,c.temperatura_celsius,c.prueba_alcohol_aprobada,c.densidad,c.motivo_rechazo,c.fecha_evaluacion
 FROM entregas_leche e JOIN reparto_recepcion r ON r.entrega_id=e.id
 JOIN controles_calidad c ON c.entrega_leche_id=e.id WHERE e.productor_id=? AND r.declaracion_id IS NOT NULL AND e.is_deleted=0''',
    'cuenta':
        'SELECT l.* FROM liquidaciones_entregas l JOIN reparto_recepcion r ON l.entrega_id=r.entrega_id WHERE l.productor_id=? AND r.declaracion_id IS NOT NULL AND l.es_demo=0',
    'pago':
        'SELECT m.* FROM movimientos_pago m JOIN liquidaciones_entregas l ON m.liquidacion_id=l.id JOIN reparto_recepcion r ON l.entrega_id=r.entrega_id WHERE l.productor_id=? AND r.declaracion_id IS NOT NULL AND m.es_demo=0',
  };
  Future<Map<String, Datos>> _rows() async {
    final result = <String, Datos>{};
    for (final q in _queries.entries) {
      final rs = await db.customSelect(q.value,
          variables: [Variable.withString(_productor)]).get();
      for (final row in rs) {
        result['${q.key}/${row.data['id']}'] = {
          for (final f in _fields[q.key]!.split(' ')) f: row.data[f]
        };
      }
    }
    return result;
  }

  Future<Datos> _http(String endpoint, [Datos? data]) async {
    final request = http.Request(
        data == null ? 'GET' : 'POST', Uri.parse('$_url/api/v62/$endpoint'))
      ..followRedirects = false;
    request.headers.addAll({
      'Authorization': 'Bearer $_token',
      'Content-Type': 'application/json'
    });
    if (data != null) request.bodyBytes = utf8.encode(jsonEncode(data));
    final response = await _client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw response.statusCode;
    return jsonDecode(utf8.decode(response.bodyBytes)) as Datos;
  }

  static bool _esHostLocalPermitido(String host) {
    if (['127.0.0.1', 'localhost', '::1', '10.0.2.2'].contains(host)) {
      return true;
    }
    if (!kDebugMode) return false;
    return host.startsWith('192.168.') ||
        host.startsWith('10.') ||
        RegExp(r'^172\.(1[6-9]|2\d|3[0-1])\.').hasMatch(host);
  }

  String get servidorActual => _url;

  Future<bool> conectar(String url, String token, String productor,
      Future<bool> Function(String) confirmar) async {
    if (_busy || activo || _closed) return false;
    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        !(uri.scheme == 'https' ||
            (uri.scheme == 'http' && _esHostLocalPermitido(uri.host))) ||
        token.trim().length < 32 ||
        productor.isEmpty) {
      _mensaje('Revisa la dirección segura, la clave y la finca.');
      return false;
    }
    _busy = true;
    _token = token.trim();
    _url = uri.origin;
    _productor = productor;
    try {
      final c = await _http('sesion');
      final identidad =
          '${c['user']} · ${c['org']} · ${c['farm']} · ${c['role']}';
      final binding =
          jsonEncode([_url, c['org'], c['farm'], c['user'], _productor]);
      final existing = await db
          .customSelect('SELECT identidad FROM vinculo_jornada')
          .getSingleOrNull();
      if (existing != null && existing.read<String>('identidad') != binding) {
        _mensaje('Esta finca ya está vinculada a otra cuenta.');
        return false;
      }
      if (_closed || !await confirmar(identidad) || _closed) return false;
      if (existing == null) {
        await db.customStatement(
            'INSERT INTO vinculo_jornada VALUES (1,?)', [binding]);
      }
      _cuenta = c;
    } catch (e) {
      if (e == 401) {
        _mensaje('Clave no válida');
      } else if (e is TimeoutException) {
        _mensaje('Tiempo agotado al conectar con $_url. Revisa tu red o la IP del servidor.');
      } else if (e is HandshakeException || e is TlsException) {
        _mensaje('Error de certificado HTTPS en $_url. Verifica la fecha del teléfono.');
      } else if (e is SocketException || e is http.ClientException) {
        _mensaje('No se pudo conectar con $_url. Verifica Wi-Fi/USB (adb reverse) o la IP LAN.');
      } else if (e is int) {
        _mensaje('El servidor respondió HTTP $e.');
      } else {
        _mensaje('No se pudo verificar la cuenta.');
      }
      return false;
    } finally {
      if (!activo) _token = '';
      _busy = false;
    }
    await actualizar();
    return true;
  }

  void salir() {
    unawaited(_olvidar());
    _retry?.cancel();
    _token = '';
    _cuenta = null;
    diferencia = null;
    _mensaje('Sesión cerrada · datos locales');
  }

  bool _puede(String tipo) => switch (_cuenta?['role']) {
        'administrador' => true,
        'productor' => tipo != 'recepcion',
        'acopiador' || 'queseria' => tipo == 'recepcion',
        'centro' => ['recepcion', 'cuenta', 'pago'].contains(tipo),
        _ => false
      };
  static const _prefAhorro = 'comunidad.ahorro';
  static Future<bool> ahorro() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_prefAhorro) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> ahorrar(bool valor) async {
    if (!await (await SharedPreferences.getInstance())
        .setBool(_prefAhorro, valor)) {
      throw const FormatException('No se pudo guardar tu preferencia.');
    }
  }

  Future<bool> actualizar({bool solicitarComunidad = false}) async {
    if (_busy || !activo || _closed) return false;
    _busy = true;
    _retry?.cancel();
    _mensaje('Comprobando la jornada…');
    try {
      final before = await db.transaction(_rows);
      final ack = {
        for (final r
            in await db.customSelect('SELECT * FROM revisiones_jornada').get())
          r.read<String>('clave'): r
      };
      final changes = <Datos>[];
      var local = 0;
      for (final e in before.entries) {
        if (ack[e.key]?.read<String>('datos') == jsonEncode(e.value)) continue;
        final tipo = e.key.split('/').first;
        if (!_puede(tipo)) {
          local++;
          continue;
        }
        changes.add({
          'type': tipo,
          'rev': ack[e.key]?.read<int>('revision') ?? 0,
          'data': e.value
        });
      }
      final incoming =
          await _http('jornada', {..._cuenta!, 'changes': changes});
      if (!activo || _closed) return false;
      var received = false;
      await db.transaction(() async {
        final current = await _rows();
        for (final tipo in _fields.keys) {
          for (final item
              in incoming.entries.where((e) => e.key.startsWith('$tipo/'))) {
            final key = item.key;
            final rev = item.value['rev'] as int;
            if (ack[key]?.read<int>('revision') == rev) continue;
            final data = item.value['data'] as Datos;
            final clean = {
              for (final f in _fields[tipo]!.split(' ')) f: data[f]
            };
            if (key != '$tipo/${clean['id']}') throw const FormatException();
            final sent = before[key];
            if (!mapEquals(clean, sent)) {
              if (!mapEquals(current[key], sent) ||
                  (sent != null &&
                      ack[key]?.read<String>('datos') != jsonEncode(sent))) {
                throw 409;
              }
              await _insertar(tipo, clean, sent != null);
              received = true;
            }
            if (tipo == 'declaracion' && mapEquals(current[key], sent)) {
              await db.customStatement(
                  'UPDATE entregas_declaradas SET sync_status=0 WHERE id=? AND productor_id=?',
                  [data['id'], _productor]);
            }
            await db.customStatement(
                'INSERT OR REPLACE INTO revisiones_jornada VALUES(?,?,?)',
                [key, rev, jsonEncode(clean)]);
          }
        }
        if (received) {
          final negativos = await db
              .customSelect(
                  'SELECT 1 FROM saldo_ordeno WHERE disponible < -0.000001 LIMIT 1')
              .get();
          if (negativos.isNotEmpty) throw 409;
        }
      });
      if (received) onRecepcion?.call();
      if (incoming['_fotos'] is Datos) await _fotos(incoming);
      if (organizacion case final String org
          when solicitarComunidad || !await ahorro()) {
        final actualizada = await RedCampo(db).intercambiar(org, (data) {
          if (!activo || _closed || organizacion != org) {
            throw StateError('Sesión cerrada');
          }
          return _http('red', {..._cuenta!, ...data});
        });
        if (actualizada && !_closed) cambiosRed.value++;
      }
      diferencia = null;
      _fallosConsecutivos = 0;
      _mensaje(local == 0
          ? 'Recibido por el centro'
          : 'Recibido por el centro · $local registros solo en el teléfono');

      return true;
    } catch (e) {
      if (e == 401 || e == 403) {
        _fallosConsecutivos = 0;
        salir();
        _mensaje('Acceso denegado. Revisa tu cuenta.');
      } else if (activo) {
        _fallosConsecutivos++;
        if (e == 409) {
          try {
            await _comparar();
          } catch (_) {/* La siguiente consulta reintentará la comparación. */}
          if (!activo || _closed) return false;
        }
        _mensaje(e == 409
            ? 'Hay una diferencia que revisar. Se conservan tus datos.'
            : e is TimeoutException || e is http.ClientException
                ? 'Guardado en el teléfono · Sin conexión, se enviará cuando vuelva la conexión.'
                : 'Guardado en el teléfono · Se enviará cuando vuelva la conexión.');
      }
      return false;
    } finally {
      _busy = false;
      if (activo && !_closed) {
        _retry = Timer(calcularEsperaReintento(), actualizar);
      }
    }
  }

  VoidCallback? onRecepcion;
  Future<void> _fotos(Datos jornada) async {
    final indices = jornada['_fotos'] as Datos;
    final cola = {
      for (final r in await db.customSelect('SELECT * FROM cola_fotos').get())
        r.read<String>('clave'): r
    };
    final servicio = CapturaCampo(db);
    for (final k in {...indices.keys, ...cola.keys}) {
      final partes = k.split(':');
      if (!activo || _closed) return;
      if (partes.length != 2) continue;
      final type = partes.first == 'arete' ? 'animal' : partes.first;
      if (!jornada.containsKey('$type/${partes.last}')) continue;
      final rev = cola[k]?.read<int>('revision') ?? 0;
      final pendiente = cola[k]?.read<int>('pendiente') == 1;
      if (!pendiente && rev == (indices[k] ?? 0)) continue;
      if (pendiente && !_puede(type)) continue;
      final previa = await servicio.foto(k);
      final r = await _http('foto', {
        ..._cuenta!,
        'key': k,
        'rev': rev,
        if (pendiente && previa != null) 'bytes': base64Encode(previa)
      });
      if (!activo || _closed) return;
      await db.transaction(() async {
        if (!listEquals(previa, await servicio.foto(k))) throw 409;
        if (r['bytes'] != null) {
          await servicio.guardar(k, base64Decode(r['bytes']));
        }
        await db.customStatement(
            'INSERT OR REPLACE INTO cola_fotos VALUES(?,?,0)', [k, r['rev']]);
      });
    }
  }

  /// Recupera una sesión Android guardada con permiso y vuelve a verificar su identidad.
  Future<void> restaurar() async {
    if (activo || _closed || _busy) return;
    try {
      final raw = await CapturaCampo.canal.invokeMethod<String>('recuperar');
      if (raw == null || _closed) return;
      final cred = jsonDecode(raw) as List;
      final ok = await conectar(
          cred[0], cred[1], cred[2], (id) async => id == cred[3]);
      if (!ok && !_closed && estado == 'No se pudo verificar la cuenta.') {
        _retry?.cancel();
        _retry = Timer(intervalo, restaurar);
      }
    } on MissingPluginException {
      return;
    } catch (_) {
      _mensaje('Vuelve a iniciar sesión para actualizar.');
    }
  }

  Future<bool> recordar() async {
    if (!activo) return false;
    try {
      await CapturaCampo.canal.invokeMethod<void>(
          'recordar', jsonEncode([_url, _token, _productor, identidad]));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _olvidar() async {
    try {
      await CapturaCampo.canal.invokeMethod<void>('olvidar');
    } catch (_) {
      return;
    }
  }

  Future<void> _insertar(String tipo, Datos d, bool exists) async {
    // Los nombres SQL proceden solo de las listas de campos de esta clase.
    Future<void> add(String table, Datos data) async {
      final names = data.keys.join(',');
      final args = List.filled(data.length, '?').join(',');
      await db.customStatement(
          'INSERT INTO $table ($names) VALUES ($args)', data.values.toList());
    }

    if (exists && tipo != 'declaracion') throw 409;
    switch (tipo) {
      case 'animal':
        await add('animales_hato', {...d, 'productor_id': _productor});
      case 'ordeno':
        await add('registros_ordeno', {...d, 'productor_id': _productor});
      case 'declaracion':
        if (exists) {
          final fields = d.keys.where((k) => k != 'id');
          await db.customStatement(
              'UPDATE entregas_declaradas SET ${fields.map((k) => "$k=?").join(",")} WHERE id=? AND productor_id=?',
              [for (final k in fields) d[k], d['id'], _productor]);
        } else {
          await add('entregas_declaradas',
              {...d, 'productor_id': _productor, 'sync_status': 0});
        }
      case 'recepcion':
        final j = await db.customSelect(
            'SELECT j.id,j.recolector_id FROM jornadas j JOIN productores p ON p.ruta_acopio_id=j.ruta_acopio_id WHERE p.id=? ORDER BY j.fecha_jornada DESC LIMIT 1',
            variables: [Variable.withString(_productor)]).getSingle();
        await add('entregas_leche', {
          for (final k in _fields[tipo]!.split(' ').take(8)) k: d[k],
          'productor_id': _productor,
          'jornada_id': j.data['id'],
          'recolector_id': j.data['recolector_id'],
          'sync_status': 0,
          'estado_sync': 'SINCRONIZADO'
        });
        await add('controles_calidad', {
          'id': d['control_id'],
          'entrega_leche_id': d['id'],
          for (final k in _fields[tipo]!.split(' ').skip(11)) k: d[k],
          'estado_sync': 'SINCRONIZADO'
        });
        await add('reparto_recepcion', {
          'entrega_id': d['id'],
          'declaracion_id': d['declaracion_id'],
          'rechazados': d['rechazados']
        });
      case 'cuenta':
        await db.customStatement(
            "INSERT OR IGNORE INTO catalogo_compradores_tarifas(id,nombre,tarifa_referencia_bs,criterios_calidad,nota_validacion) VALUES(?,?,?,'[]','')",
            [d['comprador_id'], d['comprador_nombre'], d['precio_pactado_bs']]);
        await add('liquidaciones_entregas', {...d, 'productor_id': _productor});
      case 'pago':
        await add('movimientos_pago', d);
        await db.customStatement(
            """UPDATE liquidaciones_entregas SET estado=CASE WHEN ROUND(total_esperado_bs*100)=(SELECT ROUND(SUM(monto_bs)*100) FROM movimientos_pago WHERE liquidacion_id=?) THEN 'PAGADO' ELSE 'PAGADO_PARCIAL' END WHERE id=? AND productor_id=?""",
            [d['liquidacion_id'], d['liquidacion_id'], _productor]);
    }
  }

  @override
  void dispose() {
    _closed = true;
    _retry?.cancel();
    _client.close();
    cambiosRed.dispose();
    super.dispose();
  }
}
