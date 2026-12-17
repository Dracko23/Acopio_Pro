import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/services/clima_service.dart';
import 'package:lactoruta_tarija/data/services/comprobante_pdf_service.dart';
import 'package:lactoruta_tarija/data/services/noticias_agro_service.dart';
import 'package:lactoruta_tarija/main.dart';

AppDatabase emptyTestDatabase() =>
    AppDatabase.forTesting(NativeDatabase.memory(), seedDemoData: false);

LactoRutaApp testLactoRutaApp(AppDatabase database) => LactoRutaApp(
      database: database,
      climaService: ClimaService(
          client: MockClient((_) async => http.Response(
                '{"current":{"temperature_2m":23,"relative_humidity_2m":55,"precipitation":0,"wind_speed_10m":8,"time":"2026-12-16T09:00"},"daily":{"temperature_2m_max":[27],"temperature_2m_min":[12],"precipitation_probability_max":[10]}}',
                200,
                headers: {'content-type': 'application/json'},
              ))),
      noticiasService: NoticiasAgroService(
        client: MockClient((_) async => http.Response(
              '<rss><channel><item><title>Producción lechera en Tarija</title><link>https://example.com/agro</link><source>Agro</source><pubDate>Tue, 15 Dec 2026 08:00:00 GMT</pubDate></item></channel></rss>',
              200,
              headers: {'content-type': 'application/rss+xml'},
            )),
      ),
      comprobanteService: ComprobantePdfService(),
    );

const testSharedPreferences = {
  'lactoruta.setup.complete.v1': true,
  'lactoruta.setup.finca.v1': 'Finca de prueba',
  'lactoruta.setup.municipio.v1': 'San Lorenzo',
  'lactoruta.setup.precio.v1': 3.8,
};

void setTestViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
}
