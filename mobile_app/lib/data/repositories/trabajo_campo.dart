import 'dart:convert';
import 'dart:math' as math;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../local/app_database.dart';
import '../services/territorio.dart';

const _radio = 6371008.8;
const _rad = math.pi / 180;
double distanciaCampo(Coordenada a, Coordenada b) {
  final h = math.pow(math.sin((a.lat - b.lat) * _rad / 2), 2) +
      math.cos(a.lat * _rad) *
          math.cos(b.lat * _rad) *
          math.pow(math.sin((a.lon - b.lon) * _rad / 2), 2);
  return 2 * _radio * math.asin(math.sqrt(h.clamp(0, 1)));
}

/// Proyección local para parcelas pequeñas. No constituye un levantamiento catastral.
double superficieCampo(List<Coordenada> puntos) {
  if (puntos.length < 3) return 0;
  final inicial = puntos.first;
  final k = _rad * _radio;
  final escalax = k * math.cos(inicial.lat * _rad);
  double s = 0;
  for (int i = 0; i < puntos.length; i++) {
    final a = puntos[i], b = puntos[(i + 1) % puntos.length];
    s += ((a.lon - inicial.lon) * (b.lat - inicial.lat) -
            (a.lat - inicial.lat) * (b.lon - inicial.lon)) *
        escalax *
        k;
  }
  return s.abs() / 2;
}

typedef PuntoCampo = ({Coordenada pos, int tramo, int ms});
typedef Trabajo = ({
  String id,
  String tipo,
  String nombre,
  int segundos,
  DateTime fecha,
  double metros,
  List<PuntoCampo> puntos,
  bool cerrado
});
String exportarTrabajo(Trabajo t) {
  final lineas = <int, List<List<double>>>{};
  for (final p in t.puntos) {
    lineas
        .putIfAbsent(t.tipo == 'parcela' ? 0 : p.tramo, () => [])
        .add([p.pos.lon, p.pos.lat]);
  }
  if (lineas.isEmpty) throw const FormatException('Faltan puntos.');
  final poligono = t.tipo == 'parcela';
  final figuras = <Map<String, Object>>[];
  for (final l in lineas.values) {
    if (poligono && l.length < 3) {
      throw const FormatException('Faltan vértices.');
    }
    figuras.add({
      'type': 'Feature',
      'properties': {
        'nombre': t.nombre,
        'fecha': t.fecha.toUtc().toIso8601String(),
        'segundos': t.segundos,
        if (poligono) 'm2': t.metros
      },
      'geometry': {
        'type': poligono
            ? 'Polygon'
            : l.length == 1
                ? 'Point'
                : 'LineString',
        'coordinates': poligono
            ? [
                [...l, l.first]
              ]
            : l.length == 1
                ? l.first
                : l
      }
    });
  }
  return jsonEncode({'type': 'FeatureCollection', 'features': figuras});
}

class TrabajoRepository {
  const TrabajoRepository(this.db, this.finca);
  final AppDatabase db;
  final String finca;
  Future<String> guardar(
      {String? id,
      required String nombre,
      required String tipo,
      required List<PuntoCampo> puntos,
      int segundos = 0,
      bool cerrar = true}) async {
    final parcela = tipo == 'parcela';
    if (finca.isEmpty ||
        nombre.trim().isEmpty ||
        puntos.isEmpty ||
        puntos.length > 6000 ||
        segundos < 0 ||
        puntos.any((p) =>
            !p.pos.lat.isFinite ||
            !p.pos.lon.isFinite ||
            p.pos.lat.abs() > 90 ||
            p.pos.lon.abs() > 180)) {
      throw const FormatException('Revisa la finca y los puntos.');
    }
    double metros = 0;
    if (parcela) {
      metros = superficieCampo(puntos.map((p) => p.pos).toList());
      if (metros < 1) {
        throw const FormatException('Marca tres o más esquinas diferentes.');
      }
    } else {
      for (int i = 1; i < puntos.length; i++) {
        if (puntos[i].tramo == puntos[i - 1].tramo) {
          metros += distanciaCampo(puntos[i - 1].pos, puntos[i].pos);
        }
      }
    }
    final clave = id ?? const Uuid().v4();
    final datos = jsonEncode([
      for (final p in puntos) [p.pos.lat, p.pos.lon, p.tramo, p.ms]
    ]);
    final n = await db
        .customUpdate('''INSERT INTO trabajo_campo VALUES (?,?,?,?,?,?,?,?,?)
    ON CONFLICT(id) DO UPDATE SET segundos=excluded.segundos,metros=excluded.metros,puntos=excluded.puntos,finalizado=excluded.finalizado
    WHERE trabajo_campo.finca=excluded.finca AND trabajo_campo.finalizado=0''',
            variables: [
          Variable.withString(clave),
          Variable.withString(finca),
          Variable.withString(tipo),
          Variable.withString(nombre.trim()),
          Variable.withInt(puntos.first.ms),
          Variable.withInt(segundos),
          Variable.withReal(metros),
          Variable.withString(datos),
          Variable.withInt(cerrar ? 1 : 0)
        ]);
    if (n != 1) throw const FormatException('Este trabajo ya está cerrado.');
    return clave;
  }

  Future<List<Trabajo>> historial() async => [
        for (final r in await db.customSelect(
            'SELECT * FROM trabajo_campo WHERE finca=? ORDER BY fecha DESC',
            variables: [Variable.withString(finca)]).get())
          (
            id: r.read<String>('id'),
            tipo: r.read<String>('tipo'),
            nombre: r.read<String>('nombre'),
            fecha: DateTime.fromMillisecondsSinceEpoch(r.read<int>('fecha')),
            segundos: r.read<int>('segundos'),
            metros: r.read<double>('metros'),
            cerrado: r.read<int>('finalizado') == 1,
            puntos: [
              for (final v in jsonDecode(r.read<String>('puntos')) as List)
                (
                  pos: (
                    lat: (v[0] as num).toDouble(),
                    lon: (v[1] as num).toDouble()
                  ),
                  tramo: v[2] as int,
                  ms: v[3] as int
                )
            ]
          )
      ];
  Future<void> borrar(String id) => db.customStatement(
      'DELETE FROM trabajo_campo WHERE id=? AND finca=?', [id, finca]);
}
