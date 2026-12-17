import '../../data/local/app_database.dart';
import '../../data/repositories/acopio_repository_impl.dart';
import '../../data/repositories/ecosistema_rural_repository_impl.dart';
import '../../data/repositories/gestion_ganadera_repository_impl.dart';
import '../../data/repositories/queseria_repository_impl.dart';
import '../../data/repositories/recall_repository_impl.dart';
import '../../data/services/importacion_planilla_service.dart';
import '../../data/services/clima_service.dart';
import '../../data/services/comprobante_pdf_service.dart';
import '../../data/services/noticias_agro_service.dart';
import '../../data/services/sincronizacion_stream_service.dart';
import '../../domain/repositories/acopio_repository.dart';
import '../../domain/repositories/ecosistema_rural_repository.dart';
import '../../domain/repositories/gestion_ganadera_repository.dart';
import '../../domain/repositories/importacion_repository.dart';
import '../../domain/repositories/queseria_repository.dart';
import '../../domain/repositories/recall_repository.dart';
import '../../domain/repositories/sincronizacion_repository.dart';

/// Crea la persistencia local y enlaza las implementaciones de `data/` con los
/// contratos puros de `domain/repositories/` (Inversión de Dependencias).
class DataModule {
  DataModule._();

  static AppDatabase createDatabase() => AppDatabase();

  static Future<void> closeDatabase(Object database) =>
      (database as AppDatabase).close();

  static AcopioRepository provideAcopioRepository(Object database) =>
      AcopioRepositoryImpl(database: database as AppDatabase);

  static RecallRepository provideRecallRepository(Object database) =>
      RecallRepositoryImpl(database: database as AppDatabase);

  static QueseriaRepository provideQueseriaRepository(Object database) =>
      QueseriaRepositoryImpl(database: database as AppDatabase);

  static GestionGanaderaRepository provideGestionGanaderaRepository(
    Object database,
  ) =>
      GestionGanaderaRepositoryImpl(database: database as AppDatabase);

  static EcosistemaRuralRepository provideEcosistemaRuralRepository(
    Object database,
  ) =>
      EcosistemaRuralRepositoryImpl(database: database as AppDatabase);

  static ImportacionRepository provideImportacionRepository(Object database) =>
      ImportacionPlanillaService(database: database as AppDatabase);

  static ClimaService provideClimaService() => ClimaService();

  static NoticiasAgroService provideNoticiasAgroService({Object? database}) =>
      NoticiasAgroService(database: database as AppDatabase?);

  static ComprobantePdfService provideComprobantePdfService() =>
      ComprobantePdfService();

  static SincronizacionRepository provideSincronizacionRepository({
    required Object database,
    required AcopioRepository acopioRepository,
  }) =>
      SincronizacionStreamService(
        database: database as AppDatabase,
        acopioRepository: acopioRepository,
      );
}
