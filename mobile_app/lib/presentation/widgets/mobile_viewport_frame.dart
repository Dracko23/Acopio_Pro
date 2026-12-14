import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Marco responsivo que conserva proporciones móviles en escritorio y web.
///
/// - Ancho <= 500 px (teléfono Android real): ocupa el 100 % natural.
/// - Ancho > 500 px (Linux / Web / Desktop): centra la app en un viewport
///   móvil de 430 px con esquinas de 24 px, borde sutil y sombra ligera sobre
///   un fondo neutro, evitando que tarjetas y controles se estiren.
class MobileViewportFrame extends StatelessWidget {
  const MobileViewportFrame({super.key, required this.child});

  static const double breakpoint = 500;
  static const double maxWidth = 430;
  static const double margenVertical = 24;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;

    if (size.width <= breakpoint) return child;

    final alto = (size.height - margenVertical * 2).clamp(480.0, 960.0);

    return ColoredBox(
      color: LactoColors.marcoFondo,
      child: Center(
        child: Container(
          width: maxWidth,
          height: alto,
          decoration: BoxDecoration(
            color: LactoColors.fondo,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: LactoColors.borde),
            boxShadow: LactoShadows.marco,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: MediaQuery(
              // Las pantallas, diálogos y snackbars calculan su layout con el
              // tamaño real del viewport móvil y no con el del monitor.
              data: media.copyWith(
                size: Size(maxWidth, alto),
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
                viewInsets: EdgeInsets.zero,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
