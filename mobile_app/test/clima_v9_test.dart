import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lactoruta_tarija/data/services/clima_service.dart';
import 'package:lactoruta_tarija/data/services/historico_clima.dart';
import 'package:lactoruta_tarija/presentation/screens/tiempo_campo.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _archivo(int desde, {bool incompleto = false}) {
  final dias = [
    for (DateTime d = DateTime.utc(desde);
        d.year <= 2025;
        d = d.add(const Duration(days: 1)))
      d
  ];
  return jsonEncode({
    'daily': {
      'time': [for (final d in dias) d.toIso8601String().substring(0, 10)],
      'temperature_2m_mean': [for (final d in dias) d.month == 2 ? 20 : 10],
      'temperature_2m_min': [
        for (final d in dias) d.month == 2 && d.day == 29 ? -4 : 1
      ],
      'temperature_2m_max': [
        for (final d in dias) d.month == 12 && d.day == 31 ? 38 : 24
      ],
      'precipitation_sum': [
        for (final d in dias)
          incompleto && d == dias.first ? null : (d.month == 3 ? 2 : 1)
      ]
    }
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ahora = DateTime.utc(2026, 3);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
      'Compara años civiles completos, incluidos bisiestos, en una sola consulta',
      () async {
    int peticiones = 0;
    final servicio = ClimaService(client: MockClient((req) async {
      peticiones++;
      final p = req.url.queryParameters;
      expect(req.url.host, 'archive-api.open-meteo.com');
      expect(p['start_date'], '2024-01-01');
      expect(p['end_date'], '2025-12-31');
      expect(p['timezone'], 'America/La_Paz');
      expect(p['models'], 'era5');
      return http.Response(_archivo(2024, incompleto: peticiones > 1), 200);
    }));
    final serie = await servicio.historico(0, 0, anios: 2, ahora: ahora);
    expect(peticiones, 1);
    final bisiesto = serie.anios.first;
    expect(bisiesto.lluvia, 397);
    expect(bisiesto.media, closeTo(10 + 290 / 366, 1e-8));
    expect(bisiesto.lluvioso.mes, 3);
    expect(bisiesto.frio.diaFrio, 29);
    expect(bisiesto.calido.diaCalido, 31);
    expect(bisiesto.meses[1].dias, 29);
    expect(serie.anios.last.lluvia, 396);
    expect(await servicio.historicoGuardado(0, 1), isNull);
    await expectLater(servicio.historico(0, 0, anios: 2, ahora: ahora),
        throwsA(isA<ClimaServiceException>()));
    expect((await servicio.historicoGuardado(0, 0))!.codificar(),
        serie.codificar());
    expect(peticiones, 2);
  });
  test('Valida coordenadas y años antes de consultar. Ignora copias dañadas',
      () async {
    SharedPreferences.setMockInitialValues({'clima.era5.v1.0.00.0.00': '{}'});
    int solicitudes = 0;
    final servicio = ClimaService(client: MockClient((req) async {
      solicitudes++;
      return http.Response('', 500);
    }));
    for (final n in [1, 6]) {
      await expectLater(servicio.historico(0, 0, anios: n),
          throwsA(isA<ClimaServiceException>()));
    }
    await expectLater(servicio.historico(double.nan, 0, anios: 2),
        throwsA(isA<ClimaServiceException>()));
    expect(await servicio.historicoGuardado(0, 0), isNull);
    expect(solicitudes, 0);
  });
  test('Pronóstico incorpora variables agrarias sin enviar nombres de finca',
      () async {
    int intentos = 0;
    final servicio = ClimaService(client: MockClient((req) async {
      if (intentos++ > 0) return http.Response('', 500);
      expect(req.url.toString(), isNot(contains('Privada')));
      final datos = req.url.queryParameters;
      expect(datos['current'], contains('apparent_temperature'));
      for (final campo in [
        'shortwave_radiation_sum',
        'uv_index_max',
        'et0_fao_evapotranspiration'
      ]) {
        expect(datos['daily'], contains(campo));
      }
      return http.Response(
          jsonEncode({
            'current': {'time': '2026-01-01T10:00', 'apparent_temperature': 23},
            'hourly': {'time': []},
            'daily': {'time': []}
          }),
          200);
    }));
    final datos = await servicio.pronostico(0, 0, lugar: 'Privada');
    expect(datos.cache, isFalse);
    final guardado = await servicio.pronostico(0, 0);
    expect(guardado.cache, isTrue);
    expect(guardado.datos['current']['apparent_temperature'], 23);
  });
  testWidgets(
      'Cinco años se abren sin red y permiten cambiar la selección en un teléfono angosto',
      (t) async {
    final serie = resumirEra5(
        (json: _archivo(2021), desde: 2021, hasta: 2025, consulta: ahora));
    expect(serie.anios.length, 5);
    SharedPreferences.setMockInitialValues(
        {'clima.era5.v1.0.00.0.00': serie.codificar()});
    int consultas = 0;
    final servicio = ClimaService(client: MockClient((req) async {
      consultas++;
      return http.Response('', 500);
    }));
    t.view.physicalSize = const Size(320, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
        home: HistoricoCampo(servicio, 'Zona ficticia', (lat: 0.0, lon: 0.0))));
    await t.pumpAndSettle();
    expect(find.text('2021 a 2025'), findsOneWidget);
    expect(find.text('Consultar 5 años'), findsOneWidget);
    await t.tap(find.text('3 años'));
    await t.pumpAndSettle();
    expect(find.text('Consultar 3 años'), findsOneWidget);
    expect(consultas, 0);
    expect(t.takeException(), isNull);
  });
}
