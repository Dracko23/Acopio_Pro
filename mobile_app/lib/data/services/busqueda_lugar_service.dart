import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import 'territorio.dart';

class SugerenciaLugar {
  const SugerenciaLugar({
    required this.titulo,
    required this.subtitulo,
    required this.lat,
    required this.lon,
    required this.esLocal,
    this.tipo = 'Lugar',
  });

  final String titulo;
  final String subtitulo;
  final double lat;
  final double lon;
  final bool esLocal;
  final String tipo;
}

/// Buscador híbrido Offline-First de lugares y comunidades de Tarija.
/// 1) Primero consulta lugares guardados localmente en SQLite y el catálogo
///    departamental de municipios/comunidades lecheras de Tarija (0 ms, sin red).
/// 2) Si hay red y la consulta tiene ≥ 3 caracteres, complementa con Photon
///    (sesgado a Tarija) y respaldo de Nominatim (Bolivia), con User-Agent
///    propio y timeout corto. Nunca lanza excepciones si falla la red.
class BusquedaLugarService {
  BusquedaLugarService({
    http.Client? client,
    this.habilitarRed = true,
  }) : _client = client;

  static const userAgent =
      'LactoRutaTarija/1.0 (bo.upds.agroacopio.agroacopio_tarija)';

  final http.Client? _client;
  final bool habilitarRed;

  static const List<SugerenciaLugar> catalogoTarija = [
    SugerenciaLugar(
      titulo: 'Tarija (Cercado)',
      subtitulo: 'Capital · Valle Central de Tarija',
      lat: -21.5355,
      lon: -64.7296,
      esLocal: true,
      tipo: 'Municipio',
    ),
    SugerenciaLugar(
      titulo: 'San Lorenzo',
      subtitulo: 'Provincia Méndez · Cuenca lechera principal',
      lat: -21.4167,
      lon: -64.7500,
      esLocal: true,
      tipo: 'Municipio',
    ),
    SugerenciaLugar(
      titulo: 'Erquis',
      subtitulo: 'San Lorenzo · Comunidad lechera',
      lat: -21.4714,
      lon: -64.7731,
      esLocal: true,
      tipo: 'Comunidad',
    ),
    SugerenciaLugar(
      titulo: 'Canasmoro',
      subtitulo: 'San Lorenzo · Zona ganadera y forraje',
      lat: -21.3833,
      lon: -64.7333,
      esLocal: true,
      tipo: 'Comunidad',
    ),
    SugerenciaLugar(
      titulo: 'Rancho Norte',
      subtitulo: 'San Lorenzo · Cuenca lechera',
      lat: -21.4480,
      lon: -64.7610,
      esLocal: true,
      tipo: 'Comunidad',
    ),
    SugerenciaLugar(
      titulo: 'Sella Méndez',
      subtitulo: 'San Lorenzo · Comunidad rural',
      lat: -21.4333,
      lon: -64.6667,
      esLocal: true,
      tipo: 'Comunidad',
    ),
    SugerenciaLugar(
      titulo: 'Tomatitas',
      subtitulo: 'San Lorenzo · Valle Central',
      lat: -21.4847,
      lon: -64.7544,
      esLocal: true,
      tipo: 'Comunidad',
    ),
    SugerenciaLugar(
      titulo: 'Coimata',
      subtitulo: 'San Lorenzo · Comunidad productiva',
      lat: -21.4958,
      lon: -64.7917,
      esLocal: true,
      tipo: 'Comunidad',
    ),
    SugerenciaLugar(
      titulo: 'Tolomosa',
      subtitulo: 'Cercado · Zona agropecuaria y lechera',
      lat: -21.6011,
      lon: -64.7658,
      esLocal: true,
      tipo: 'Comunidad',
    ),
    SugerenciaLugar(
      titulo: 'Uriondo (Valle de la Concepción)',
      subtitulo: 'Provincia Avilés · Valle Central',
      lat: -21.6947,
      lon: -64.6589,
      esLocal: true,
      tipo: 'Municipio',
    ),
    SugerenciaLugar(
      titulo: 'Padcaya',
      subtitulo: 'Provincia Arce · Tarija Sur',
      lat: -21.8833,
      lon: -64.7167,
      esLocal: true,
      tipo: 'Municipio',
    ),
    SugerenciaLugar(
      titulo: 'Entre Ríos',
      subtitulo: 'Provincia O’Connor · Cuenca ganadera',
      lat: -21.5267,
      lon: -64.1731,
      esLocal: true,
      tipo: 'Municipio',
    ),
    SugerenciaLugar(
      titulo: 'El Puente',
      subtitulo: 'Provincia Méndez · Zona Alta',
      lat: -21.2389,
      lon: -65.2072,
      esLocal: true,
      tipo: 'Municipio',
    ),
    SugerenciaLugar(
      titulo: 'Yunchará',
      subtitulo: 'Provincia Avilés · Zona Alta',
      lat: -21.8167,
      lon: -65.1833,
      esLocal: true,
      tipo: 'Municipio',
    ),
    SugerenciaLugar(
      titulo: 'Bermejo',
      subtitulo: 'Provincia Arce · Frontera Sur',
      lat: -22.7322,
      lon: -64.3425,
      esLocal: true,
      tipo: 'Municipio',
    ),
    SugerenciaLugar(
      titulo: 'Villa Montes',
      subtitulo: 'Gran Chaco · Tarija',
      lat: -21.2625,
      lon: -63.4694,
      esLocal: true,
      tipo: 'Municipio',
    ),
    SugerenciaLugar(
      titulo: 'Yacuiba',
      subtitulo: 'Gran Chaco · Tarija',
      lat: -22.0167,
      lon: -63.6775,
      esLocal: true,
      tipo: 'Municipio',
    ),
    SugerenciaLugar(
      titulo: 'Caraparí',
      subtitulo: 'Gran Chaco · Tarija',
      lat: -21.8278,
      lon: -63.7458,
      esLocal: true,
      tipo: 'Municipio',
    ),
  ];

  static String _norm(String texto) {
    var v = texto.toLowerCase().trim();
    for (final r in const [
      ('á', 'a'),
      ('é', 'e'),
      ('í', 'i'),
      ('ó', 'o'),
      ('ú', 'u'),
      ('ü', 'u'),
      ('ñ', 'n'),
    ]) {
      v = v.replaceAll(r.$1, r.$2);
    }
    return v;
  }

  static bool _esMismoLugar(SugerenciaLugar a, SugerenciaLugar b) {
    final dLat = (a.lat - b.lat).abs();
    final dLon = (a.lon - b.lon).abs();
    if (dLat < 0.002 && dLon < 0.002) {
      final na = _norm(a.titulo);
      final nb = _norm(b.titulo);
      if (na == nb || na.contains(nb) || nb.contains(na)) return true;
    }
    return false;
  }

  /// Retorna sugerencias locales al instante (sin red).
  List<SugerenciaLugar> buscarLocal(
    String consulta, {
    List<Lugar> lugaresGuardados = const [],
  }) {
    final q = _norm(consulta);
    final resultados = <SugerenciaLugar>[];

    for (final l in lugaresGuardados) {
      if (q.isEmpty ||
          _norm(l.nombre).contains(q) ||
          _norm(l.tipo).contains(q)) {
        resultados.add(SugerenciaLugar(
          titulo: l.nombre,
          subtitulo: '${l.tipo} · Guardado en el teléfono',
          lat: l.lat,
          lon: l.lon,
          esLocal: true,
          tipo: l.tipo,
        ));
      }
    }

    for (final c in catalogoTarija) {
      if (q.isEmpty ||
          _norm(c.titulo).contains(q) ||
          _norm(c.subtitulo).contains(q)) {
        if (!resultados.any((r) => _esMismoLugar(r, c))) {
          resultados.add(c);
        }
      }
    }

    return resultados.take(6).toList();
  }

  /// Búsqueda híbrida: primero local/offline, y luego complementa en línea
  /// con Photon (Komoot) o Nominatim (Bolivia) si la red responde.
  Future<List<SugerenciaLugar>> buscar(
    String consulta, {
    List<Lugar> lugaresGuardados = const [],
    double? latReferencia,
    double? lonReferencia,
  }) async {
    final texto = consulta.trim();
    final locales = buscarLocal(texto, lugaresGuardados: lugaresGuardados);
    if (!habilitarRed || texto.length < 3) {
      return locales;
    }

    final cliente = _client ?? http.Client();
    final propio = _client == null;
    try {
      var remotos = await _consultarPhoton(
        cliente,
        texto,
        lat: latReferencia ?? -21.5355,
        lon: lonReferencia ?? -64.7296,
      );
      if (remotos.isEmpty) {
        remotos = await _consultarNominatim(cliente, texto);
      }

      final combinados = <SugerenciaLugar>[...locales];
      for (final r in remotos) {
        if (!combinados.any((e) => _esMismoLugar(e, r))) {
          combinados.add(r);
        }
        if (combinados.length >= 8) break;
      }
      return combinados;
    } catch (_) {
      return locales;
    } finally {
      if (propio) cliente.close();
    }
  }

  Future<List<SugerenciaLugar>> _consultarPhoton(
    http.Client cliente,
    String consulta, {
    required double lat,
    required double lon,
  }) async {
    try {
      final uri = Uri.https('photon.komoot.io', '/api/', {
        'q': consulta,
        'lat': lat.toStringAsFixed(4),
        'lon': lon.toStringAsFixed(4),
        'limit': '5',
      });
      final resp = await cliente.get(
        uri,
        headers: const {
          'User-Agent': userAgent,
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return const [];
      final json = jsonDecode(utf8.decode(resp.bodyBytes));
      if (json is! Map<String, dynamic>) return const [];
      final features = json['features'];
      if (features is! List) return const [];
      final out = <SugerenciaLugar>[];
      for (final f in features) {
        if (f is! Map) continue;
        final props = f['properties'];
        final geom = f['geometry'];
        if (props is! Map || geom is! Map) continue;
        final coords = geom['coordinates'];
        if (coords is! List || coords.length < 2) continue;
        final pLon = (coords[0] as num?)?.toDouble();
        final pLat = (coords[1] as num?)?.toDouble();
        if (pLat == null || pLon == null) continue;
        final nombre = (props['name'] ??
                props['street'] ??
                props['city'] ??
                props['county'] ??
                '')
            .toString()
            .trim();
        if (nombre.isEmpty) continue;
        final partes = <String>[
          for (final k in const ['street', 'locality', 'city', 'state', 'country'])
            if ((props[k]?.toString().trim() ?? '').isNotEmpty &&
                props[k].toString().trim() != nombre)
              props[k].toString().trim(),
        ];
        out.add(SugerenciaLugar(
          titulo: nombre,
          subtitulo: partes.isEmpty ? 'Tarija, Bolivia' : partes.take(3).join(' · '),
          lat: pLat,
          lon: pLon,
          esLocal: false,
          tipo: (props['osm_value']?.toString() ?? 'Lugar'),
        ));
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  Future<List<SugerenciaLugar>> _consultarNominatim(
    http.Client cliente,
    String consulta,
  ) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'format': 'jsonv2',
        'countrycodes': 'bo',
        'limit': '5',
        'q': consulta,
      });
      final resp = await cliente.get(
        uri,
        headers: const {
          'User-Agent': userAgent,
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return const [];
      final lista = jsonDecode(utf8.decode(resp.bodyBytes));
      if (lista is! List) return const [];
      final out = <SugerenciaLugar>[];
      for (final item in lista) {
        if (item is! Map) continue;
        final pLat = double.tryParse(item['lat']?.toString() ?? '');
        final pLon = double.tryParse(item['lon']?.toString() ?? '');
        if (pLat == null || pLon == null) continue;
        final display = item['display_name']?.toString().trim() ?? '';
        final nombre = (item['name']?.toString().trim() ?? '').isNotEmpty
            ? item['name'].toString().trim()
            : display.split(',').first.trim();
        if (nombre.isEmpty) continue;
        final resto = display
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty && e != nombre)
            .take(3)
            .join(' · ');
        out.add(SugerenciaLugar(
          titulo: nombre,
          subtitulo: resto.isEmpty ? 'Bolivia' : resto,
          lat: pLat,
          lon: pLon,
          esLocal: false,
          tipo: item['type']?.toString() ?? 'Lugar',
        ));
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  /// Extrae precisión en metros (ej. `±18 m`) de una cadena GPS nativa.
  static double extraerPrecisionMetros(String? texto) {
    if (texto == null || texto.isEmpty) return 35.0;
    final m = RegExp(r'±\s*(\d+(?:[.,]\d+)?)\s*m', caseSensitive: false)
        .firstMatch(texto);
    if (m == null) return 35.0;
    final valor = double.tryParse(m.group(1)!.replaceAll(',', '.'));
    if (valor == null || !valor.isFinite) return 35.0;
    return math.max(8.0, math.min(valor, 500.0));
  }
}
