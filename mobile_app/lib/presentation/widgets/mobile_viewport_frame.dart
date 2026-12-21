import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Envuelve la aplicación con una jerarquía de widgets **inmutable** entre
/// resoluciones móviles y escritorio para que el `Navigator`/`Overlay` interno
/// nunca sea desmontado ni reparentado al redimensionar la ventana
/// (prevención estructural de `_dependents.isEmpty`).
class MobileViewportFrame extends StatelessWidget {
  const MobileViewportFrame({super.key, required this.child});

  final Widget child;

  static const double desktopBreakpoint = 900;
  static const double maxMobileWidth = 900;
  static const double maxDesktopWidth = 1480;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
        color: context.tono(LactoColors.fondoEscritorio),
        child: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxDesktopWidth),
                child: child)));
  }
}
