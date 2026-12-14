import '../../data/local/app_database.dart';
import '../../data/repositories/acopio_repository_impl.dart';
import '../../data/repositories/recall_repository_impl.dart';
import '../../data/services/lote_masivo_stream_service.dart';
import '../../domain/repositories/acopio_repository.dart';
import '../../domain/repositories/concurrencia_repository.dart';
import '../../domain/repositories/recall_repository.dart';

/// Crea la persistencia local y enlaza las implementaciones de `data/` con los
/// contratos puros de `domain/repositories/` (Inversión de Dependencias).
class DataModule {
  DataModule._();

  static AppDatabase createDatabase() => AppDatabase();

  static AcopioRepository provideAcopioRepository(Object database) =>
      AcopioRepositoryImpl(database: database as AppDatabase);

  static RecallRepository provideRecallRepository(Object database) =>
      RecallRepositoryImpl(database: database as AppDatabase);

  static ConcurrenciaRepository provideConcurrenciaRepository(
    Object database,
  ) =>
      LoteMasivoStreamService(database: database as AppDatabase);
}
