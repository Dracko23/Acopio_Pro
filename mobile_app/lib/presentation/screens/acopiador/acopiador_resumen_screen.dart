import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 2 (Tab 3): Resumen de la jornada de ruta del Acopiador y envío a planta.
class AcopiadorResumenScreen extends StatelessWidget {
  const AcopiadorResumenScreen({
    super.key,
    required this.onIrASincronizar,
  });

  final VoidCallback onIrASincronizar;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AcopioBloc, AcopioState>(
      builder: (context, aState) {
        final gState = context.watch<GestionGanaderaBloc>().state;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            const Text(
              'Resumen de ruta',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: LactoColors.textoPrincipal,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: LactoDecor.heroValle(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total leche recibida útil',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      color: Color(0xFFD1FAE5),
                    ),
                  ),
                  Text(
                    '${aState.totalLitrosAceptados.toStringAsFixed(1)} L',
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFeatures: AppTheme.cifras,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _mini(
                          'Puntos visitados',
                          '${gState.visitasRutaHoy.length}/${aState.productores.length}',
                        ),
                      ),
                      Expanded(
                        child: _mini(
                          'Pendiente enviar',
                          '${aState.totalSinEnviar} reg.',
                        ),
                      ),
                      Expanded(
                        child: _mini(
                          'Rechazadas',
                          '${aState.totalRechazadas}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: LactoDecor.card(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Control de seguridad del acopiador',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: LactoColors.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Cada entrega se guarda primero en SQLite con UUID v4 para evitar duplicados al sincronizar. Las liquidaciones ya pagadas quedan protegidas contra edición.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12.5,
                      color: LactoColors.grisNeutro,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onIrASincronizar,
                      icon: const Icon(Icons.sync_rounded),
                      label: Text(
                        aState.totalSinEnviar > 0
                            ? 'Enviar ${aState.totalSinEnviar} lotes pendientes a la planta'
                            : 'Abrir consola de sincronización',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _mini(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 10.5,
            color: Color(0xFFA7F3D0),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }
}
