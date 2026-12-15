import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/entrega_con_calidad.dart';
import 'estado_badge.dart';

/// Tarjeta Agro-Fintech Bento para entregas de leche con píldoras duales
/// perfectamente alineadas (Estado Sanitario a la izquierda + Sincronización a la derecha).
class EntregaCard extends StatelessWidget {
  const EntregaCard({
    super.key,
    required this.entrega,
    required this.onTap,
  });

  final EntregaConCalidad entrega;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ctl = entrega.controlCalidad;
    final fecha = DateFormat('dd/MM · HH:mm')
        .format(entrega.fechaHoraEntrega.toLocal());

    return Container(
      decoration: LactoDecor.card(),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(LactoRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(LactoRadius.card),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fila superior: píldoras duales alineadas (Sanitario izq | Sync der)
                Row(
                  children: [
                    EstadoBadge.operativo(entrega.estadoOperativo),
                    const Spacer(),
                    EstadoBadge.sync(etiqueta: entrega.estadoSync.valor),
                  ],
                ),
                const SizedBox(height: 10),
                // Productor + litros destacados
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entrega.productorNombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: LactoColors.textoPrincipal,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${entrega.comunidad} · ${entrega.rutaNombre}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              color: LactoColors.textoSecundario,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${entrega.cantidadLitros.toStringAsFixed(1)} L',
                          style: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: LactoColors.textoPrincipal,
                            fontFeatures: AppTheme.cifras,
                          ),
                        ),
                        Text(
                          fecha,
                          style: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 11,
                            color: LactoColors.textoSecundario,
                            fontFeatures: AppTheme.cifras,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 8),
                // Fila inferior: lote trazable + parámetros térmicos
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: LactoColors.fondo,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: LactoColors.borde),
                        ),
                        child: Text(
                          entrega.codigoLoteTrazabilidad,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: LactoColors.textoSecundario,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.thermostat_outlined,
                      size: 14,
                      color: ctl.esRechazada
                          ? LactoColors.error
                          : LactoColors.textoSecundario,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${ctl.temperaturaCelsius.toStringAsFixed(1)} °C · '
                      '${ctl.pruebaAlcoholAprobada ? 'Alcohol OK' : 'Coagulada'}',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: ctl.esRechazada
                            ? LactoColors.error
                            : LactoColors.textoSecundario,
                        fontFeatures: AppTheme.cifras,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
