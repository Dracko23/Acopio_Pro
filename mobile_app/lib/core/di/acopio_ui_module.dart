import 'package:flutter/widgets.dart';

import '../../domain/repositories/concurrencia_repository.dart';
import '../../presentation/screens/acopio/main_shell_screen.dart';

/// Exposes the acopio feature as the application's home screen.
class AcopioUiModule {
  AcopioUiModule._();

  static Widget createHome({
    required ConcurrenciaRepository Function() crearConcurrenciaService,
  }) =>
      MainShellScreen(
        crearConcurrenciaService: crearConcurrenciaService,
      );
}
