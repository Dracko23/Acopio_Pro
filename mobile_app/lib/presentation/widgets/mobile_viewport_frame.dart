import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Marco responsivo «Valle Lechero de Tarija» para escritorio/Linux y móvil.
///
/// - Ancho <= 520 px (teléfono Android): ocupa el 100 % natural.
/// - Ancho > 520 px (Linux / Web / Desktop): centra la app en un viewport
///   espacioso de `maxWidth: 460` con cabecera sutil «LactoRuta Tarija · Valle Central».
class MobileViewportFrame extends StatelessWidget {
  const MobileViewportFrame({super.key, required this.child});

  static const double breakpoint = 520;
  static const double maxWidth = 460;
  static const double margenVertical = 20;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;

    if (size.width <= breakpoint) return child;

    final alto = (size.height - margenVertical * 2).clamp(520.0, 960.0);

    return ColoredBox(
      color: LactoColors.marcoFondo,
      child: Center(
        child: Container(
          width: maxWidth,
          height: alto,
          decoration: BoxDecoration(
            color: LactoColors.fondo,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: LactoColors.borde, width: 1.2),
            boxShadow: LactoShadows.marco,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: Column(
              children: [
                Container(
                  height: 30,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: const BoxDecoration(
                    color: LactoColors.valleOscuro,
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.agriculture_outlined,
                        size: 14,
                        color: Color(0xFFD1FAE5),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'LactoRuta Tarija · Valle Central',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      Spacer(),
                      Text(
                        'Offline-First',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFA7F3D0),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: MediaQuery(
                    data: media.copyWith(
                      size: Size(maxWidth, alto - 30),
                      padding: EdgeInsets.zero,
                      viewPadding: EdgeInsets.zero,
                      viewInsets: EdgeInsets.zero,
                    ),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
