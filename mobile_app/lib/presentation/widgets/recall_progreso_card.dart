import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../bloc/active_recall/active_recall_state.dart';

class RecallProgresoCard extends StatelessWidget {
  const RecallProgresoCard({
    super.key,
    required this.state,
    this.onPracticar,
  });

  final ActiveRecallState state;
  final VoidCallback? onPracticar;

  @override
  Widget build(BuildContext context) {
    final pct = (state.porcentajeDominio * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LactoColors.superficie,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LactoColors.borde),
        boxShadow: LactoShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: LactoColors.azulSuave,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.verified_user_outlined,
                  size: 20,
                  color: LactoColors.azulInformativo,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Verificación Operativa de Calidad',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: LactoColors.textoPrincipal,
                      ),
                    ),
                    Text(
                      '${state.tarjetasDominadas} de ${state.tarjetas.length} criterios dominados · ${state.totalRepasosAcumulados} ejercicios',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        color: LactoColors.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: LactoColors.verdeSuave,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$pct %',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: LactoColors.verdeProfundo,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: state.porcentajeDominio,
              minHeight: 7,
              backgroundColor: LactoColors.fondo,
              color: LactoColors.turquesaSuave,
            ),
          ),
          if (onPracticar != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onPracticar,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('Abrir verificación'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
