import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Envuelve la aplicación en un marco móvil proporcionado (`440px`) cuando se
/// ejecuta en pantallas anchas de escritorio/Linux, ocupando el 100 % natural
/// en teléfonos Android (`360x800` / `412x915`).
class MobileViewportFrame extends StatelessWidget {
  const MobileViewportFrame({super.key, required this.child});

  final Widget child;

  static const double desktopBreakpoint = 520;
  static const double maxMobileWidth = 440;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width <= desktopBreakpoint) {
      return child;
    }

    return ColoredBox(
      color: LactoColors.fondoEscritorio,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxMobileWidth),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: LactoColors.fondo,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: LactoColors.borde, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: LactoColors.verdeOscuro.withValues(alpha: 0.1),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(23),
                child: Column(
                  children: [
                    Container(
                      height: 30,
                      width: double.infinity,
                      color: LactoColors.verdeOscuro,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.eco_outlined,
                            size: 13,
                            color: Color(0xFFA7F3D0),
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'LactoRuta Tarija · Modo Offline-First',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            'SQLite + Sync',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 10.5,
                              color: Color(0xFFA7F3D0),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: child),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
