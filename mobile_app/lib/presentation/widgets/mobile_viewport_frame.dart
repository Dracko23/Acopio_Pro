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
  static const double maxMobileWidth = 440;
  static const double maxDesktopWidth = 1480;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isDesktop = size.width > desktopBreakpoint;

    return ColoredBox(
      color: isDesktop ? LactoColors.fondoEscritorio : LactoColors.fondo,
      child: Center(
        child: Padding(
          padding: isDesktop
              ? const EdgeInsets.symmetric(vertical: 14, horizontal: 16)
              : EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: isDesktop
                ? const BoxConstraints(maxWidth: maxDesktopWidth)
                : const BoxConstraints(maxWidth: maxMobileWidth),
            child: DecoratedBox(
              decoration: isDesktop
                  ? BoxDecoration(
                      color: LactoColors.fondo,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: LactoColors.borde, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color:
                              LactoColors.textoPrincipal.withValues(alpha: 0.1),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    )
                  : const BoxDecoration(color: LactoColors.fondo),
              child: ClipRRect(
                borderRadius:
                    isDesktop ? BorderRadius.circular(23) : BorderRadius.zero,
                child: Column(
                  children: [
                    if (isDesktop)
                      Container(
                        height: 30,
                        width: double.infinity,
                        color: LactoColors.azulTinta,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.landscape_outlined,
                              size: 14,
                              color: LactoColors.maiz,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'LactoRuta Tarija · Tierra & Territorio',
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
                              'Offline-First',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 10.5,
                                color: LactoColors.maiz,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      key: const ValueKey<String>('mobile_viewport_child_slot'),
                      child: child,
                    ),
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
