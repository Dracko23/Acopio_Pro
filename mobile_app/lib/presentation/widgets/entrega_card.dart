import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/entrega_con_calidad.dart';
import 'estado_badge.dart';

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
      decoration: BoxDecoration(
        color: LactoColors.superficie,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LactoColors.borde),
        boxShadow: LactoShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                              fontWeight: FontWeight.w700,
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
                    const SizedBox(width: 8),
                    EstadoBadge.operativo(entrega.estadoOperativo),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      '${entrega.cantidadLitros.toStringAsFixed(1)} L',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: LactoColors.verdeProfundo,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${ctl.temperaturaCelsius.toStringAsFixed(1)} °C · '
                        '${ctl.pruebaAlcoholAprobada ? 'Alcohol OK' : 'Alcohol coag.'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: ctl.esRechazada
                              ? LactoColors.error
                              : LactoColors.textoSecundario,
                        ),
                      ),
                    ),
                    Text(
                      fecha,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 11,
                        color: LactoColors.textoSecundario,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: LactoColors.fondo,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: LactoColors.borde),
                        ),
                        child: Text(
                          '${entrega.codigoLoteTrazabilidad} · ${entrega.controlesCalidad.length} ctrl.',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: LactoColors.textoSecundario,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    EstadoBadge.sync(etiqueta: entrega.estadoSync.valor),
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
