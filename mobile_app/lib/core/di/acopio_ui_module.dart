import 'package:flutter/widgets.dart';

import '../../domain/repositories/importacion_repository.dart';
import '../../domain/repositories/sincronizacion_repository.dart';
import '../../presentation/screens/acopio/main_shell_screen.dart';

/// Expone el contenedor principal de LactoRuta Tarija inyectando contratos puros.
class AcopioUiModule {
  AcopioUiModule._();

  static Widget createHome({
    required ImportacionRepository importacionRepository,
    required SincronizacionRepository Function() crearSincronizacionService,
  }) =>
      MainShellScreen(
        importacionRepository: importacionRepository,
        crearSincronizacionService: crearSincronizacionService,
      );
}
