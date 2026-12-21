import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/estado_operativo.dart';

/// Píldoras de estado diferenciando estrictamente la clasificación sanitaria
/// (`EstadoOperativoEntrega`) del estado de sincronización (`Sincronizado` / `Pendiente`).
class EstadoBadge extends StatelessWidget {
  const EstadoBadge({
    super.key,
    required this.texto,
    required this.fondo,
    required this.colorTexto,
    this.icono,
  });

  factory EstadoBadge.operativo(EstadoOperativoEntrega estado) {
    return switch (estado) {
      EstadoOperativoEntrega.aceptada => const EstadoBadge(
          texto: 'Aceptada',
          fondo: LactoColors.verdeSuave,
          colorTexto: LactoColors.verdeFuncional,
          icono: Icons.check_circle_outline_rounded,
        ),
      EstadoOperativoEntrega.observada => const EstadoBadge(
          texto: 'Observada',
          fondo: LactoColors.advertenciaSuave,
          colorTexto: LactoColors.advertencia,
          icono: Icons.warning_amber_rounded,
        ),
      EstadoOperativoEntrega.rechazada => const EstadoBadge(
          texto: 'Rechazada',
          fondo: LactoColors.errorSuave,
          colorTexto: LactoColors.error,
          icono: Icons.cancel_outlined,
        ),
      EstadoOperativoEntrega.pendienteRevision => const EstadoBadge(
          texto: 'Por revisar',
          fondo: LactoColors.cobaltoSuave,
          colorTexto: LactoColors.cobalto,
          icono: Icons.pending_actions_rounded,
        ),
      EstadoOperativoEntrega.registrada => const EstadoBadge(
          texto: 'Registrada',
          fondo: LactoColors.neutroSuave,
          colorTexto: LactoColors.textoSecundario,
          icono: Icons.assignment_turned_in_outlined,
        ),
    };
  }

  factory EstadoBadge.sync({required String etiqueta}) {
    final esSincronizado = etiqueta.trim().toUpperCase() == 'SINCRONIZADO';
    if (esSincronizado) {
      return const EstadoBadge(
        texto: 'Recibido por el centro',
        fondo: LactoColors.verdeSuave,
        colorTexto: LactoColors.esmeraldaVivo,
        icono: Icons.cloud_done_outlined,
      );
    }
    return const EstadoBadge(
      texto: 'Guardado en el teléfono',
      fondo: LactoColors.advertenciaSuave,
      colorTexto: LactoColors.advertencia,
      icono: Icons.phone_android_outlined,
    );
  }

  final String texto;
  final Color fondo;
  final Color colorTexto;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(LactoRadius.pill),
        border: Border.all(color: colorTexto.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 13, color: colorTexto),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colorTexto,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
