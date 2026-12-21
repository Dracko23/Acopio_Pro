import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:sqlite3/sqlite3.dart';
import 'territorio.dart';

typedef FichaMapa = ({
  int desde,
  int hasta,
  double lat,
  double lon,
  String fuente
});
const limiteMapa = 512 * 1024 * 1024;
const _lado = 256;

/// Coordenadas de tesela XYZ. MBTiles almacena y en orden inverso (TMS).
(double, double) pixelMapa(Coordenada p, int z) {
  final escala = (1 << z) * _lado;
  final s = math.sin(p.lat.clamp(-85.0511, 85.0511) * math.pi / 180);
  return (
    (p.lon + 180) / 360 * escala,
    (.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi)) * escala
  );
}

class Cartografia {
  Cartografia(this.carpeta, this.zona) {
    if (zona < 0 || zona >= zonas.length) throw const FormatException();
  }
  final Directory carpeta;
  final int zona;
  File get instalada => File('${carpeta.path}/zona-$zona.mbtiles');
  File get parcial => File('${instalada.path}.parte');
  File get ficha => File('${parcial.path}.json');
  Database? _archivo;
  bool _pausa = false, _cancelar = false, _ocupado = false;
  http.Client? _cliente;
  static Database _abrir(String ruta) {
    final db = sqlite3.open(ruta, mode: OpenMode.readOnly);
    db.execute('PRAGMA trusted_schema=OFF');
    db.execute('PRAGMA query_only=ON');
    return db;
  }

  static FichaMapa _verificar(String ruta) {
    final db = _abrir(ruta);
    try {
      if (db.select('PRAGMA quick_check(1)').single.values.first != 'ok') {
        throw const FormatException('Mapa dañado.');
      }
      final meta = {
        for (final r in db.select(
            "SELECT name,substr(value,1,1200) valor FROM metadata LIMIT 80"))
          r['name']: r['valor'].toString()
      };
      if (!['png', 'jpg', 'jpeg', 'webp'].contains(meta['format'])) {
        throw const FormatException('Se requiere MBTiles ráster.');
      }
      final atribucion = meta['attribution'] ?? '';
      if (atribucion.trim().isEmpty) {
        throw const FormatException('El paquete debe identificar su fuente.');
      }
      final zoom = db
          .select('SELECT MIN(zoom_level) a,MAX(zoom_level) b FROM tiles')
          .single;
      final min = zoom['a'] as int?, max = zoom['b'] as int?;
      if (min == null || max == null || min < 0 || max > 22) {
        throw const FormatException('Niveles inválidos.');
      }
      final tile = db.select(
          'SELECT tile_column x,tile_row y FROM tiles WHERE zoom_level=? LIMIT 1',
          [min]).single;
      final size = 1 << min;
      final y = math.pi * (2 * (tile['y'] + .5) / size - 1);
      final lat = math.atan((math.exp(y) - math.exp(-y)) / 2) * 180 / math.pi;
      final lon = (tile['x'] + .5) * 360 / size - 180;
      return (
        desde: min,
        hasta: max,
        lat: lat,
        lon: lon as double,
        fuente: atribucion.replaceAll(RegExp('<[^>]*>'), ' ')
      );
    } finally {
      db.close();
    }
  }

  Future<FichaMapa?> abrir() async {
    if (!await instalada.exists()) return null;
    final path = instalada.path;
    final datos = await Isolate.run(() => _verificar(path));
    cerrar();
    _archivo = _abrir(path);
    return datos;
  }

  Uint8List? tesela(int z, int x, int y) {
    if (_archivo == null ||
        z < 0 ||
        z > 22 ||
        x < 0 ||
        y < 0 ||
        x >= (1 << z) ||
        y >= (1 << z)) {
      return null;
    }
    final filas = _archivo!.select(
        'SELECT tile_data FROM tiles WHERE zoom_level=? AND tile_column=? AND tile_row=? AND length(tile_data) BETWEEN 1 AND 2097152 LIMIT 1',
        [z, x, (1 << z) - 1 - y]);
    if (filas.isEmpty) return null;
    return filas.first['tile_data'] as Uint8List?;
  }

  void cerrar() {
    _archivo?.close();
    _archivo = null;
  }

  void pausar() {
    _pausa = true;
    _cliente?.close();
  }

  Future<void> cancelar() async {
    _cancelar = true;
    pausar();
    if (!_ocupado) await _limpiar();
  }

  Future<void> _limpiar() async {
    for (final f in [parcial, ficha]) {
      if (await f.exists()) await f.delete();
    }
  }

  Future<void> quitar() async {
    cerrar();
    if (await instalada.exists()) await instalada.delete();
  }

  Future<List<String>?> pendiente() async {
    if (!await ficha.exists()) return null;
    return (jsonDecode(await ficha.readAsString()) as List).cast<String>();
  }

  Future<bool> descargar(String enlace, String hash, http.Client cliente,
      void Function(int, int) avance) async {
    final uri = Uri.tryParse(enlace);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.host.endsWith('openstreetmap.org') ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.userInfo.isNotEmpty ||
        !RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(hash)) {
      throw const FormatException(
          'Usa la URL HTTPS pública del paquete y la huella SHA-256 facilitada por tu organización.');
    }
    if (_ocupado) throw StateError('Descarga activa');
    _ocupado = true;
    _pausa = false;
    _cancelar = false;
    _cliente = cliente;
    try {
      await carpeta.create(recursive: true);
      final previo = await pendiente();
      if (previo == null || previo.first != enlace || previo.last != hash) {
        await _limpiar();
      }
      await ficha.writeAsString(jsonEncode([enlace, hash]), flush: true);
      var n = await parcial.exists() ? await parcial.length() : 0;
      final peticion = http.Request('GET', uri)..followRedirects = false;
      if (n > 0) peticion.headers['Range'] = 'bytes=$n-';
      final r =
          await cliente.send(peticion).timeout(const Duration(seconds: 18));
      if (r.statusCode == 200) {
        n = 0;
      } else if (r.statusCode != 206 ||
          !(r.headers['content-range'] ?? '').startsWith('bytes $n-')) {
        throw const FormatException(
            'No se recibió el paquete. Comprueba la dirección o cancela y reinicia.');
      }
      final total = n + (r.contentLength ?? 0);
      if (total <= n || total > limiteMapa) {
        throw const FormatException(
            'Se necesita un tamaño conocido de hasta 512 MiB.');
      }
      avance(n, total);
      final file =
          await parcial.open(mode: n > 0 ? FileMode.append : FileMode.write);
      try {
        await for (final datos
            in r.stream.timeout(const Duration(seconds: 25))) {
          if (_pausa) return false;
          n += datos.length;
          if (n > total) throw const FormatException('Descarga incompleta.');
          await file.writeFrom(datos);
          avance(n, total);
        }
      } finally {
        await file.close();
      }
      if (_pausa || n != total) return false;
      if ((await sha256.bind(parcial.openRead()).first).toString() !=
          hash.toLowerCase()) {
        await _limpiar();
        throw const FormatException(
            'El mapa recibido no coincide con su huella. Se conserva el anterior.');
      }
      final ruta = parcial.path;
      try {
        await Isolate.run(() => _verificar(ruta));
      } catch (_) {
        await _limpiar();
        rethrow;
      }
      if (_pausa) {
        await _limpiar();
        return false;
      }
      cerrar();
      await parcial.rename(instalada.path);
      if (await ficha.exists()) await ficha.delete();
      return true;
    } catch (_) {
      if (_pausa) return false;
      rethrow;
    } finally {
      _ocupado = false;
      _cliente = null;
      cliente.close();
      if (_cancelar) await _limpiar();
    }
  }
}
