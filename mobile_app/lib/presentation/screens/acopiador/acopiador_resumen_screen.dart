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
    required this.onIrAEntregas,
  });

  final VoidCallback onIrASincronizar;
  final VoidCallback onIrAEntregas;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AcopioBloc, AcopioState>(
      builder: (context, aState) {
        final gState = context.watch<GestionGanaderaBloc>().state;
        final paradasTotales = aState.productores.length;
        final paradasVisitadas = gState.visitasRutaHoy.length;
        final cobertura = paradasTotales == 0
            ? 0.0
            : (paradasVisitadas / paradasTotales).clamp(0.0, 1.0).toDouble();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Text(
              'Resumen de ruta',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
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
                      color: LactoColors.textoSobreOscuroSuave,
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Avance de ruta',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 11,
                            color: LactoColors.textoSobreOscuroSuave,
                          ),
                        ),
                      ),
                      Text(
                        '$paradasVisitadas/$paradasTotales paradas',
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFeatures: AppTheme.cifras,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(LactoRadius.pill),
                    child: LinearProgressIndicator(
                      value: cobertura,
                      minHeight: 6,
                      backgroundColor:
                          context.tono(Colors.white).withValues(alpha: 0.18),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        LactoColors.maiz,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (aState.totalRechazadas > 0) ...[
              Material(
                color: context.tono(LactoColors.rojoSuave),
                borderRadius: BorderRadius.circular(LactoRadius.card),
                child: InkWell(
                  onTap: onIrAEntregas,
                  borderRadius: BorderRadius.circular(LactoRadius.card),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.tono(Colors.white),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.report_gmailerrorred_outlined,
                            color: context.tono(LactoColors.rojoAlerta),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${aState.totalRechazadas} entrega(s) rechazadas',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      context.tono(LactoColors.textoPrincipal),
                                ),
                              ),
                              Text(
                                '${aState.totalLitrosRechazados.toStringAsFixed(1)} L · Revisa el detalle de calidad',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 11.5,
                                  color: context.tono(LactoColors.grisNeutro),
                                  fontFeatures: AppTheme.cifras,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: context.tono(LactoColors.rojoAlerta),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Container(
              padding: const EdgeInsets.all(14),
              decoration: LactoDecor.card(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Control de seguridad del acopiador',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: context.tono(LactoColors.textoPrincipal),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Las entregas se guardan en este teléfono. Las liquidaciones ya pagadas quedan protegidas contra edición.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12.5,
                      color: context.tono(LactoColors.grisNeutro),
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
            color: LactoColors.maiz,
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
