import '../../data/local/app_database.dart';
import '../../data/repositories/acopio_repository.dart';
import '../../data/repositories/recall_repository.dart';

/// Creates local persistence and the repositories that use it.
class DataModule {
  DataModule._();

  static AppDatabase createDatabase() => AppDatabase();

  static AcopioRepository provideAcopioRepository(Object database) =>
      AcopioRepository(database: database as AppDatabase);

  static RecallRepository provideRecallRepository(Object database) =>
      RecallRepository(database: database as AppDatabase);
}
