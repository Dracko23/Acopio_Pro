import 'package:flutter/material.dart';

/// Safe V1 home screen. Part 4 replaces this module with the acopio interface.
class AcopioUiModule {
  AcopioUiModule._();

  static Widget createHome() => const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'LactoRuta Tarija · V1\n\nLa base está lista. Las interfaces de acopio se incorporarán desde el paquete del equipo.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
}
