import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lactoruta_tarija/data/services/cartografia.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  const url = 'https://example.org/sur.mbtiles';
  late Directory dir;
  late Cartografia mapa;
  late Uint8List bytes;
  late String hash;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('mapas-');
    mapa = Cartografia(dir, 1);
    final f = File('${dir.path}/datos');
    final db = sqlite3.open(f.path);
    db.execute(
        "CREATE TABLE metadata(name TEXT,value TEXT);INSERT INTO metadata VALUES ('format','png'),('attribution','Datos sintéticos');CREATE TABLE tiles(zoom_level INTEGER,tile_column INTEGER,tile_row INTEGER,tile_data BLOB);");
    db.execute('INSERT INTO tiles VALUES (1,0,0,?)', [
      Uint8List.fromList([1, 2, 3])
    ]);
    db.close();
    bytes = await f.readAsBytes();
    hash = sha256.convert(bytes).toString();
  });
  tearDown(() async {
    mapa.cerrar();
    await dir.delete(recursive: true);
  });
  test('Consulta sin red, atribución, TMS y actualización dañada', () async {
    MockClient red() =>
        MockClient((r) async => http.Response.bytes(bytes, 200));
    expect(
        await mapa.descargar(
            url, hash, red(), (n, total) => expect(total, bytes.length)),
        isTrue);
    final info = (await mapa.abrir())!;
    expect(info.fuente, 'Datos sintéticos');
    expect(pixelMapa((lat: info.lat, lon: info.lon), 1).$2, closeTo(384, .1));
    expect(mapa.tesela(1, 0, 1), [1, 2, 3]);
    expect(mapa.tesela(1, 0, 0), isNull);
    await expectLater(mapa.descargar(url, 'f' * 64, red(), (_, __) {}),
        throwsFormatException);
    expect(mapa.tesela(1, 0, 1), [1, 2, 3]);
    await mapa.quitar();
    expect(await mapa.abrir(), isNull);
  });
  test('Reanuda desde archivo parcial y permite cancelar una pausa', () async {
    await mapa.ficha.writeAsString(jsonEncode([url, hash]));
    await mapa.parcial.writeAsBytes(bytes.take(100).toList());
    expect(
        await mapa.descargar(url, hash, MockClient((r) async {
          expect(r.headers['Range'], 'bytes=100-');
          return http.Response.bytes(bytes.sublist(100), 206, headers: {
            'content-range': 'bytes 100-${bytes.length - 1}/${bytes.length}'
          });
        }), (_, __) {}),
        isTrue);
    expect(
        await mapa.descargar(
            url,
            hash,
            MockClient((r) async => http.Response.bytes(bytes, 200)),
            (n, t) => mapa.pausar()),
        isFalse);
    expect(await mapa.pendiente(), [url, hash]);
    await mapa.cancelar();
    expect(await mapa.pendiente(), isNull);
    expect(await mapa.instalada.exists(), isTrue);
  });
  test('Rechaza servidores públicos de teselas y claves incrustadas', () async {
    for (final uri in [
      'https://tile.openstreetmap.org/x',
      '$url?secreto=123',
      'http://localhost/mapa'
    ]) {
      await expectLater(
          mapa.descargar(
              uri, hash, MockClient((r) async => fail('sin red')), (_, __) {}),
          throwsFormatException);
    }
  });
}
