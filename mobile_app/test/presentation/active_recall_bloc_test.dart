import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/core/di/active_recall_module.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/recall_repository_impl.dart';
import 'package:lactoruta_tarija/domain/repositories/recall_repository.dart';
import 'package:lactoruta_tarija/presentation/bloc/active_recall/active_recall_bloc.dart';
import 'package:lactoruta_tarija/presentation/bloc/active_recall/active_recall_event.dart';
import 'package:lactoruta_tarija/presentation/bloc/active_recall/active_recall_state.dart';

void main() {
  late AppDatabase db;
  late RecallRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = RecallRepositoryImpl(database: db);
  });

  tearDown(() async {
    await db.close();
  });

  group('ActiveRecallBloc — Verificación Operativa de Calidad', () {
    blocTest<ActiveRecallBloc, ActiveRecallState>(
      'bloquea revelar criterio mientras no exista respuesta del usuario',
      build: () => ActiveRecallModule.createBloc(repository),
      act: (bloc) async {
        bloc.add(const CargarTarjetasRecallEvent());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(const RevelarRespuestaRecallEvent());
      },
      verify: (bloc) {
        expect(bloc.state.fase, RecallFase.oculta);
        expect(bloc.state.puedeRevelar, isFalse);
        expect(bloc.state.errorMessage, isNotNull);
      },
    );

    blocTest<ActiveRecallBloc, ActiveRecallState>(
      'ejecuta ciclo completo oculta -> respuesta -> revelada -> autoevaluación en SQLite',
      build: () => ActiveRecallModule.createBloc(repository),
      act: (bloc) async {
        bloc.add(const CargarTarjetasRecallEvent());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(
          const ActualizarRespuestaUsuarioEvent(
            'Verificar temperatura, alcohol, densidad y envase limpio',
          ),
        );
        bloc.add(const RevelarRespuestaRecallEvent());
        bloc.add(
          const AutoevaluarTarjetaEvent(ResultadoAutoevaluacionRecall.bien),
        );
      },
      wait: const Duration(milliseconds: 80),
      verify: (bloc) {
        expect(bloc.state.fase, RecallFase.oculta);
        expect(bloc.state.indiceActual, 1);
        expect(bloc.state.repasadasEnSesion, 1);
        expect(bloc.state.historialReciente.length, 1);
        expect(bloc.state.historialReciente.first.autoevaluacion, 'Bien');
      },
    );
  });
}
