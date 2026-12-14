import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/domain/models/tarjeta_recall_model.dart';
import 'package:lactoruta_tarija/domain/repositories/recall_repository.dart';
import 'package:lactoruta_tarija/domain/usecases/active_recall/evaluar_recuerdo_usecase.dart';

class _FakeRecallRepository implements RecallRepository {
  TarjetaRecallModel? ultimaTarjetaGuardada;
  final List<HistorialVerificacionModel> _historial = [];

  @override
  Future<List<TarjetaRecallModel>> getTarjetas() async =>
      ultimaTarjetaGuardada == null ? const [] : [ultimaTarjetaGuardada!];

  @override
  Future<List<HistorialVerificacionModel>> getHistorialReciente({
    int limite = 10,
  }) async =>
      _historial.take(limite).toList();

  @override
  Future<TarjetaRecallModel> guardarEvaluacionTarjeta({
    required TarjetaRecallModel tarjetaActualizada,
    required String respuestaUsuario,
    required ResultadoAutoevaluacionRecall resultado,
    required DateTime fechaUtc,
  }) async {
    ultimaTarjetaGuardada = tarjetaActualizada;
    _historial.insert(
      0,
      HistorialVerificacionModel(
        id: 'hist-1',
        tarjetaId: tarjetaActualizada.id,
        categoria: tarjetaActualizada.categoria,
        respuestaUsuario: respuestaUsuario,
        autoevaluacion: resultado.etiqueta,
        fechaUtc: fechaUtc,
      ),
    );
    return tarjetaActualizada;
  }
}

void main() {
  group('EvaluarRecuerdoUseCase — Lógica pura de dominio sin SQLite', () {
    test('calcula intervalos de dominio correctamente (Olvidado/Bien/Fácil)',
        () {
      expect(
        EvaluarRecuerdoUseCase.calcularNuevoNivelDominio(
          nivelActual: 3,
          resultado: ResultadoAutoevaluacionRecall.olvidado,
        ),
        0,
      );
      expect(
        EvaluarRecuerdoUseCase.calcularNuevoNivelDominio(
          nivelActual: 2,
          resultado: ResultadoAutoevaluacionRecall.bien,
        ),
        3,
      );
      expect(
        EvaluarRecuerdoUseCase.calcularNuevoNivelDominio(
          nivelActual: 4,
          resultado: ResultadoAutoevaluacionRecall.facil,
        ),
        5,
      );
    });

    test('actualiza contadores y delega persistencia al contrato puro',
        () async {
      final fakeRepo = _FakeRecallRepository();
      final useCase = EvaluarRecuerdoUseCase(fakeRepo);
      const tarjetaBase = TarjetaRecallModel(
        id: 't-1',
        categoria: 'Cadena de frío',
        pregunta: '¿Temperatura máxima óptima?',
        pista: 'Menor o igual a 4 °C',
        respuestaOficial: '<= 4.0 °C',
        explicacionCampo: 'Evita proliferación bacteriana.',
        fuente: 'Protocolo demostración',
        esEjemploDemostracion: true,
        nivelDominio: 1,
        vecesRepasada: 2,
        vecesOlvidada: 0,
      );

      final res = await useCase(
        const EvaluarRecuerdoParams(
          tarjeta: tarjetaBase,
          respuestaUsuario: 'Menor a 4 grados',
          resultado: ResultadoAutoevaluacionRecall.facil,
        ),
        fechaUtc: DateTime.utc(2026, 12, 11, 10),
      );

      expect(res.tarjetaActualizada.nivelDominio, 3);
      expect(res.tarjetaActualizada.vecesRepasada, 3);
      expect(res.tarjetaActualizada.vecesOlvidada, 0);
      expect(res.historialReciente.length, 1);
      expect(res.historialReciente.first.autoevaluacion, 'Fácil');
    });
  });
}
