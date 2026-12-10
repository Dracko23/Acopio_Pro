import 'package:flutter/widgets.dart';

import '../../presentation/screens/acopio/main_shell_screen.dart';

/// Exposes the acopio feature as the application's home screen.
class AcopioUiModule {
  AcopioUiModule._();

  static Widget createHome() => const MainShellScreen();
}
