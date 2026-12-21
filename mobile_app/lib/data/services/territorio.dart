import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../local/app_database.dart';
import 'captura_campo.dart';

typedef Lugar = ({
  String id,
  String nombre,
  String tipo,
  double lat,
  double lon
});
typedef Coordenada = ({double lat, double lon});
const zonas = ['Valle Central', 'Sur', 'Chaco'];
const tiposLugar = [
  'Finca',
  'Ganado',
  'Parcela',
  'Potrero',
  'Punto de agua',
  'Centro de acopio',
  'Parada',
  'Incidencia'
];
Coordenada? posicion(String datos) {
  final m = RegExp(r'(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)').firstMatch(datos);
  if (m == null) return null;
  final a = double.tryParse(m[1]!), b = double.tryParse(m[2]!);
  return a != null && b != null && a.abs() <= 90 && b.abs() <= 180
      ? (lat: a, lon: b)
      : null;
}

String _seleccionar((Uint8List, List<String>) dato) {
  final f = (jsonDecode(utf8.decode(dato.$1))['features'] as List).where((f) {
    dynamic x = f['geometry']['coordinates'];
    while (x.first is List) {
      x = x.first;
    }
    return x[1] > -23 &&
        x[1] < -20 &&
        x[0] > -66 &&
        x[0] < -62 &&
        dato.$2.contains(f['properties']['shapeName']);
  }).toList();
  if (f.length != dato.$2.length) {
    throw const FormatException('Zona incompleta');
  }
  return jsonEncode(f);
}

class Territorio {
  Territorio(this.db);
  final AppDatabase db;
  Future<List<Lugar>> lugares({bool todos = false}) async {
    final r = <Lugar>[];
    for (final f in await db
        .customSelect('SELECT * FROM lugares_campo ORDER BY nombre')
        .get()) {
      r.add((
        id: f.read<String>('id'),
        nombre: f.read<String>('nombre'),
        tipo: f.read<String>('tipo'),
        lat: f.read<double>('lat'),
        lon: f.read<double>('lon')
      ));
    }
    if (todos) {
      for (final f in await db
          .customSelect(
              'SELECT notas FROM visitas_ruta_acopiador WHERE es_demo=0 ORDER BY fecha_llegada_utc')
          .get()) {
        final nota = f.read<String>('notas'), p = posicion(nota);
        if (p != null) {
          r.add((
            id: '',
            nombre: nota.split(RegExp(r'-?\d+\.\d+,')).first,
            tipo: 'Visita',
            lat: p.lat,
            lon: p.lon
          ));
        }
      }
      for (final f in await db
          .customSelect(
              'SELECT tema,comunidad,lat,lon FROM red_campo r JOIN comunidad_publicaciones p ON p.id=r.id WHERE lat IS NOT NULL AND es_oculta_por_moderacion=0')
          .get()) {
        r.add((
          id: '',
          nombre: '${f.data['tema']} · ${f.data['comunidad']}',
          tipo: 'Reporte sin verificar',
          lat: f.read<double>('lat'),
          lon: f.read<double>('lon')
        ));
      }
    }
    return r;
  }

  Future<void> guardar(String nombre, String tipo, Coordenada c) async {
    if (nombre.trim().isEmpty ||
        !tiposLugar.contains(tipo) ||
        !c.lat.isFinite ||
        !c.lon.isFinite ||
        c.lat.abs() > 90 ||
        c.lon.abs() > 180) {
      throw const FormatException();
    }
    await db.customStatement('INSERT INTO lugares_campo VALUES (?,?,?,?,?)',
        [const Uuid().v4(), nombre.trim(), tipo, c.lat, c.lon]);
  }

  Future<void> quitar(String id) => db.transaction(() async {
        if (id.isEmpty) return;
        await db.customStatement("DELETE FROM lugares_campo WHERE id=?", [id]);
        await db.customStatement(
            "DELETE FROM evidencias_locales WHERE clave=?", ['lugar:$id']);
        await db.customStatement(
            "DELETE FROM cola_fotos WHERE clave=?", ['lugar:$id']);
      });
  Future<String> incluida(int zona) async {
    final datos = await rootBundle.load('assets/campo/zona$zona.json');
    return utf8.decode(
        datos.buffer.asUint8List(datos.offsetInBytes, datos.lengthInBytes));
  }

  Future<QueryRow?> paquete(int zona) =>
      db.customSelect('SELECT * FROM zonas_campo WHERE zona=?',
          variables: [Variable.withInt(zona)]).getSingleOrNull();
  Future<void> borrar(int zona) =>
      db.customStatement('DELETE FROM zonas_campo WHERE zona=?', [zona]);
  Future<String> espacio() async {
    try {
      if (Platform.isAndroid) {
        final n = await CapturaCampo.canal.invokeMethod<int>('espacio');
        return '${n! ~/ 1048576} MB libres';
      }
      final res =
          await Process.run('df', ['-Pk', Platform.environment['HOME'] ?? '.']);
      final n = int.parse(
          res.stdout.trim().split('\n').last.split(RegExp(r'\s+'))[3]);
      return '${n ~/ 1024} MB libres';
    } catch (_) {
      return 'Espacio sin consultar';
    }
  }

  Future<void> descargar(int zona, http.Client client,
      void Function(double) avance, bool Function() cancelar) async {
    final nombres = (jsonDecode(await incluida(zona)) as List)
        .map((e) => e['properties']['shapeName'] as String)
        .toList();
    final uri = Uri.parse(
        (await rootBundle.loadString('assets/campo/FUENTE.txt'))
            .split('\n')[1]);
    final resp = await client
        .send(http.Request('GET', uri))
        .timeout(const Duration(seconds: 20));
    if (resp.statusCode != 200) throw const HttpException('Sin mapa');
    final b = BytesBuilder(copy: false);
    await for (final parte
        in resp.stream.timeout(const Duration(seconds: 30))) {
      if (cancelar()) return;
      b.add(parte);
      if (b.length > 12000000) throw const FormatException();
      avance((b.length / (resp.contentLength ?? 4500000)).clamp(0, .98));
    }
    if (cancelar()) return;
    final datos = await compute(_seleccionar, (b.takeBytes(), nombres));
    if (cancelar()) return;
    await db.customStatement('INSERT OR REPLACE INTO zonas_campo VALUES(?,?,?)',
        [zona, datos, DateTime.now().millisecondsSinceEpoch]);
    avance(1);
  }
}
