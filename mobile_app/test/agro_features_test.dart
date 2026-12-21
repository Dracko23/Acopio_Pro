import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/clima_service.dart';
import 'package:lactoruta_tarija/data/services/comprobante_pdf_service.dart';
import 'package:lactoruta_tarija/data/services/noticias_agro_service.dart';
import 'package:lactoruta_tarija/domain/models/clima_agro_model.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/usecases/calculadora/calculadora_campo_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _weatherJson = '''
{
  "current": {
    "temperature_2m": 24.0,
    "relative_humidity_2m": 60,
    "precipitation": 0.0,
    "wind_speed_10m": 8.0,
    "time": "2026-12-16T09:00"
  },
  "daily": {
    "temperature_2m_max": [28.0],
    "temperature_2m_min": [3.0],
    "precipitation_probability_max": [65]
  }
}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('ITH calcula confort y recomendaciones por rango', () {
    expect(
      IndiceConfortGanado.calcular(temperaturaC: 25, humedadRelativa: 60),
      closeTo(22.69, .01),
    );
    expect(IndiceConfortGanado.recomendacion(67.9), contains('óptimo'));
    expect(IndiceConfortGanado.recomendacion(68), contains('Calor leve'));
    expect(IndiceConfortGanado.recomendacion(72), contains('estrés térmico'));
    expect(IndiceConfortGanado.recomendacion(80), contains('extremo'));
  });

  test('Clima Open-Meteo usa municipio y vuelve a caché sin señal', () async {
    var offline = false;
    Uri? requested;
    final client = MockClient((request) async {
      requested = request.url;
      if (offline) return http.Response('sin señal', 503);
      return http.Response(_weatherJson, 200,
          headers: {'content-type': 'application/json'});
    });
    final service = ClimaService(client: client);

    final online = await service.obtenerClima('San Lorenzo');
    expect(requested!.queryParameters['timezone'], 'America/La_Paz');
    expect(requested!.queryParameters['latitude'], '-21.4167');
    expect(online.alertaHelada, isTrue);
    expect(online.avisoLluvia, isTrue);
    offline = true;
    final cached = await service.obtenerClima('San Lorenzo');
    expect(cached.desdeCache, isTrue);
    expect(cached.temperaturaC, 24);

    offline = false;
    await service.obtenerClima('Erquis');
    expect(requested!.queryParameters['latitude'], '-21.4167');
  });

  test('Noticias RSS se guardan en SQLite y se leen sin señal', () async {
    final database = AppDatabase.forTesting(
      NativeDatabase.memory(),
      seedDemoData: false,
    );
    addTearDown(database.close);
    const feed = '''<rss><channel><item>
      <title>Buenas prácticas de forraje</title>
      <link>https://example.org/forraje</link>
      <source>Agro Tarija</source>
      <pubDate>Tue, 15 Dec 2026 08:00:00 GMT</pubDate>
    </item></channel></rss>''';
    final online = NoticiasAgroService(
      database: database,
      client: MockClient((_) async => http.Response(feed, 200)),
    );
    final first = await online.cargarNoticias();
    expect(first.noticias, hasLength(1));
    expect(first.desdeCache, isFalse);

    final offline = NoticiasAgroService(
      database: database,
      client: MockClient((_) async => http.Response('sin señal', 503)),
    );
    final cached = await offline.cargarNoticias();
    expect(cached.noticias.single.titulo, 'Buenas prácticas de forraje');
    expect(cached.desdeCache, isTrue);
  });

  test('Boletas PDF reales de acopio y lote comienzan con cabecera PDF',
      () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final acopio = AcopioRepositoryImpl(database: database);
    final entrega = (await acopio.getEntregasConCalidad()).first;
    final service = ComprobantePdfService();

    final deliveryPdf = await service.generarBoletaAcopio(
      entrega,
      nombreFinca: 'Finca de prueba',
    );
    expect(String.fromCharCodes(deliveryPdf.take(5)), '%PDF-');

    final ganaderia = GestionGanaderaRepositoryImpl(database: database);
    final lote = await ganaderia.registrarElaboracionQueseria(
      producto: TipoDerivadoLacteo.quesoCriollo,
      litrosLecheUsados: 90,
      cantidadObtenida: 10,
      costoLecheBs: 342,
      costoCuajoCultivosBs: 15,
      costoSalIngredientesBs: 12,
      costoEnvasesBs: 14,
      costoManoObraBs: 45,
      costoEnergiaGasBs: 20,
      mermasCantidad: .3,
      precioVentaUnitarioBs: 50,
      rendimientoConfigurado: 9,
    );
    final lotPdf = await service.generarBoletaQueseria(
      lote,
      nombreFinca: 'Finca de prueba',
    );
    expect(String.fromCharCodes(lotPdf.take(5)), '%PDF-');
  });

  test('Cálculos de pago, rendimiento y costo por litro', () {
    final pago = CalculadoraCampoUseCase.calcularPago(
      litros: 100,
      precioPorLitroBs: 3.8,
      bonificacionBs: 10,
      descuentoBs: 5,
    );
    expect(pago.totalBs, 385);

    final queso = CalculadoraCampoUseCase.calcularQueso(
      litrosLeche: 90,
      litrosPorKilo: 9,
      precioVentaPorKiloBs: 44,
      precioLechePorLitroBs: 3.8,
    );
    expect(queso.kilosEstimados, 10);
    expect(queso.diferenciaBrutaBs, closeTo(98, .001));
    expect(
      CalculadoraCampoUseCase.calcularCostoPorLitro(
        costoTotalBs: 380,
        litrosProducidos: 100,
      ),
      3.8,
    );
    expect(
      () => CalculadoraCampoUseCase.calcularQueso(
        litrosLeche: 90,
        litrosPorKilo: 0,
        precioVentaPorKiloBs: 44,
        precioLechePorLitroBs: 3.8,
      ),
      throwsArgumentError,
    );
  });

  test('El margen unitario y el resultado total del lote son consistentes', () {
    final lote = ElaboracionQueseriaModel(
      id: 'lote-test',
      fechaUtc: DateTime.utc(2026, 12, 16),
      producto: TipoDerivadoLacteo.quesoCriollo,
      litrosLecheUsados: 90,
      cantidadObtenida: 10,
      unidad: 'kg',
      mermasCantidad: 0,
      costoLecheBs: 342,
      costoCuajoCultivosBs: 15,
      costoSalIngredientesBs: 12,
      costoEnvasesBs: 14,
      costoManoObraBs: 45,
      costoEnergiaGasBs: 20,
      precioVentaUnitarioBs: 50,
      rendimientoConfigurado: 9,
      notas: '',
      inventarioDisponible: 10,
    );
    expect(lote.margenUnitarioBs, closeTo(5.2, .01));
    expect(lote.resultadoLoteBs, closeTo(52, .01));
  });
}
