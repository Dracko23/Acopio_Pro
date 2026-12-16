import 'package:flutter/material.dart';

import 'core/di/acopio_bloc_module.dart';
import 'core/di/acopio_ui_module.dart';
import 'core/di/active_recall_module.dart';
import 'core/di/data_module.dart';
import 'core/di/ecosistema_rural_module.dart';
import 'core/di/gestion_ganadera_module.dart';
import 'core/theme/app_theme.dart';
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
  const LactoRutaApp({super.key, this.database});

  final Object? database;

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
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _ownsDatabase = widget.database == null;
    _localDatabase = widget.database ?? DataModule.createDatabase();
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
              builder: (context, child) =>
                  MobileViewportFrame(child: child ?? const SizedBox.shrink()),
              home: AcopioUiModule.createHome(
                importacionRepository: _importacionRepo,
                queseriaRepository: _queseriaRepo,
                crearSincronizacionService: () =>
                    DataModule.provideSincronizacionRepository(
                  database: _localDatabase,
                  acopioRepository: _acopioRepo,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
