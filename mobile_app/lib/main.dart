import 'package:flutter/material.dart';
import 'data/repositories/cuaderno_repository.dart';
import 'presentation/bloc/cuaderno_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/services/captura_campo.dart';
import 'data/local/app_database.dart';

import 'data/services/clima_service.dart';
import 'data/services/comprobante_pdf_service.dart';
import 'data/services/noticias_agro_service.dart';
import 'core/di/acopio_bloc_module.dart';
import 'core/di/acopio_ui_module.dart';
import 'core/di/active_recall_module.dart';
import 'core/di/data_module.dart';
import 'core/di/ecosistema_rural_module.dart';
import 'core/di/gestion_ganadera_module.dart';
import 'core/theme/app_theme.dart';
import 'presentation/widgets/jornada_v9.dart';
import 'domain/repositories/acopio_repository.dart';
import 'domain/repositories/ecosistema_rural_repository.dart';
import 'domain/repositories/gestion_ganadera_repository.dart';
import 'domain/repositories/importacion_repository.dart';
import 'domain/repositories/queseria_repository.dart';
import 'domain/repositories/recall_repository.dart';
import 'presentation/widgets/mobile_viewport_frame.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LactoRutaApp());
}

/// Raíz StatefulWidget de LactoRuta Tarija.
///
/// Mantiene estables la base de datos local y los repositorios entre rebuilds
/// y hot-reloads para evitar desmontajes prematuros de `InheritedElement`s
/// (`_dependents.isEmpty`).
class LactoRutaApp extends StatefulWidget {
  const LactoRutaApp({
    super.key,
    this.database,
    this.climaService,
    this.noticiasService,
    this.comprobanteService,
  });

  final Object? database;
  final ClimaService? climaService;
  final NoticiasAgroService? noticiasService;
  final ComprobantePdfService? comprobanteService;

  @override
  State<LactoRutaApp> createState() => _LactoRutaAppState();
}

class _LactoRutaAppState extends State<LactoRutaApp> {
  late final Object _localDatabase;
  late final bool _ownsDatabase;
  late final AcopioRepository _acopioRepo;
  late final RecallRepository _recallRepo;
  late final ImportacionRepository _importacionRepo;
  late final QueseriaRepository _queseriaRepo;
  late final GestionGanaderaRepository _gestionRepo;
  late final EcosistemaRuralRepository _ecosistemaRepo;
  late final ClimaService climaService;
  late final NoticiasAgroService noticiasService;
  late final ComprobantePdfService comprobanteService;
  late final bool _ownsClimaService;
  late final bool _ownsNoticiasService;
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _ownsDatabase = widget.database == null;
    _localDatabase = widget.database ?? DataModule.createDatabase();
    _ownsClimaService = widget.climaService == null;
    _ownsNoticiasService = widget.noticiasService == null;
    climaService = widget.climaService ?? DataModule.provideClimaService();
    noticiasService = widget.noticiasService ??
        DataModule.provideNoticiasAgroService(database: _localDatabase);
    comprobanteService =
        widget.comprobanteService ?? DataModule.provideComprobantePdfService();
    _acopioRepo = DataModule.provideAcopioRepository(_localDatabase);
    _recallRepo = DataModule.provideRecallRepository(_localDatabase);
    _importacionRepo = DataModule.provideImportacionRepository(_localDatabase);
    _queseriaRepo = DataModule.provideQueseriaRepository(_localDatabase);
    _gestionRepo = DataModule.provideGestionGanaderaRepository(_localDatabase);
    _ecosistemaRepo =
        DataModule.provideEcosistemaRuralRepository(_localDatabase);
  }

  @override
  void dispose() {
    if (_ownsClimaService) climaService.dispose();
    if (_ownsNoticiasService) noticiasService.dispose();
    if (_ownsDatabase) {
      DataModule.closeDatabase(_localDatabase);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AcopioBlocModule.provide(
      repository: _acopioRepo,
      child: GestionGanaderaModule.provide(
        repository: _gestionRepo,
        child: EcosistemaRuralModule.provide(
          repository: _ecosistemaRepo,
          child: ActiveRecallModule.provide(
            repository: _recallRepo,
            child: MaterialApp(
              title: 'LactoRuta Tarija',
              debugShowCheckedModeBanner: false,
              scaffoldMessengerKey: _messengerKey,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              builder: (context, child) => RepositoryProvider.value(
                  value: CapturaCampo(_localDatabase as AppDatabase),
                  child: BlocProvider(
                      create: (_) =>
                          CuadernoCubit(CuadernoRepository(_localDatabase)),
                      child: AjustesVista(
                          child: MobileViewportFrame(
                              child: child ?? const SizedBox.shrink())))),
              home: AcopioUiModule.createHome(
                acopioRepository: _acopioRepo,
                gestionRepository: _gestionRepo,
                importacionRepository: _importacionRepo,
                queseriaRepository: _queseriaRepo,
                climaService: climaService,
                noticiasService: noticiasService,
                comprobanteService: comprobanteService,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
