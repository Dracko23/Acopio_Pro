import 'package:flutter/material.dart';

import 'core/di/acopio_bloc_module.dart';
import 'core/di/acopio_ui_module.dart';
import 'core/di/active_recall_module.dart';
import 'core/di/data_module.dart';
import 'core/di/gestion_ganadera_module.dart';
import 'core/theme/app_theme.dart';
import 'presentation/widgets/mobile_viewport_frame.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LactoRutaApp());
}

class LactoRutaApp extends StatelessWidget {
  const LactoRutaApp({super.key, this.database});

  final Object? database;

  @override
  Widget build(BuildContext context) {
    final localDatabase = database ?? DataModule.createDatabase();
    final acopioRepo = DataModule.provideAcopioRepository(localDatabase);
    final recallRepo = DataModule.provideRecallRepository(localDatabase);
    final importacionRepo =
        DataModule.provideImportacionRepository(localDatabase);
    final queseriaRepo = DataModule.provideQueseriaRepository(localDatabase);
    final gestionRepo =
        DataModule.provideGestionGanaderaRepository(localDatabase);

    return AcopioBlocModule.provide(
      repository: acopioRepo,
      child: GestionGanaderaModule.provide(
        repository: gestionRepo,
        child: ActiveRecallModule.provide(
          repository: recallRepo,
          child: MaterialApp(
            title: 'LactoRuta Tarija',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            builder: (context, child) =>
                MobileViewportFrame(child: child ?? const SizedBox.shrink()),
            home: AcopioUiModule.createHome(
              importacionRepository: importacionRepo,
              queseriaRepository: queseriaRepo,
              crearSincronizacionService: () =>
                  DataModule.provideSincronizacionRepository(
                database: localDatabase,
                acopioRepository: acopioRepo,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
