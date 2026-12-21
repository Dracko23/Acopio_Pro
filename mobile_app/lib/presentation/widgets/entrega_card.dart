import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/entrega_con_calidad.dart';
import '../../domain/models/queseria_costos_models.dart';
import 'estado_badge.dart';

/// Tarjeta editorial de entrega de leche cruda (Valle Central de Tarija):
/// píldoras duales (Sanitario + Sync), monto en Bs., raza del hato y
/// enrutamiento inteligente (Planta Industrial vs Quesería Artesanal vs Rechazada).
class EntregaCard extends StatelessWidget {
  const EntregaCard({
    super.key,
    required this.entrega,
    required this.onTap,
    this.onGenerarBoleta,
  });

  final EntregaConCalidad entrega;
  final VoidCallback onTap;
  final VoidCallback? onGenerarBoleta;

  @override
  Widget build(BuildContext context) {
    final ctl = entrega.controlCalidad;
    final destino = entrega.destinoSugerido;
    final aceptados = entrega.litrosAceptados;
    final fecha =
        DateFormat('dd/MM · HH:mm').format(entrega.fechaHoraEntrega.toLocal());

    final (Color destinoBg, Color destinoFg, IconData destinoIcon) =
        switch (destino) {
      DestinoLecheTarija.plantaIndustrial => (
          context.tono(LactoColors.verdeSuave),
          context.tono(LactoColors.acentoTexto),
          Icons.factory_outlined,
        ),
      DestinoLecheTarija.queseriaArtesanal => (
          context.tono(LactoColors.cobreSuave),
          context.tono(LactoColors.cobre),
          Icons.soup_kitchen_outlined,
        ),
      DestinoLecheTarija.rechazada => (
          context.tono(LactoColors.errorSuave),
          context.tono(LactoColors.error),
          Icons.block_outlined,
        ),
    };

    return Container(
      decoration: LactoDecor.card(context),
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
                // Fila superior: Píldoras duales sin cortes
                Row(
                  children: [
                    Flexible(
                      child: EstadoBadge.operativo(entrega.estadoOperativo),
                    ),
                    const SizedBox(width: 8),
                    if (entrega.rechazoTotal > 0)
                      Flexible(
                          child: Text('${entrega.rechazoTotal} L rechazados',
                              style: TextStyle(
                                  color: context.tono(LactoColors.error),
                                  fontWeight: FontWeight.bold))),
                  ],
                ),
                const SizedBox(height: 10),
                // Productor, comunidad/raza + Litros y Liquidación en Bs.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entrega.productorNombre,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: context.tono(LactoColors.textoPrincipal),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${entrega.comunidad} · Hato ${entrega.razaHato}',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              color: context.tono(LactoColors.textoSecundario),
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
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: context.tono(LactoColors.textoPrincipal),
                            fontFeatures: AppTheme.cifras,
                          ),
                        ),
                        Text(
                          aceptados > 0
                              ? '${aceptados.toStringAsFixed(1)} L útiles'
                              : 'Sin aceptar',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: aceptados > 0
                                ? context.tono(LactoColors.acentoTexto)
                                : context.tono(LactoColors.error),
                            fontFeatures: AppTheme.cifras,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Enrutamiento inteligente de destino
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: destinoBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(destinoIcon, size: 15, color: destinoFg),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Destino: ${destino.etiqueta}',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: destinoFg,
                          ),
                        ),
                      ),
                      Text(
                        fecha,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11,
                          color: context.tono(LactoColors.textoSecundario),
                          fontFeatures: AppTheme.cifras,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Pie con lote y parámetros sanitarios (Wrap para cero truncamiento)
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: context.tono(LactoColors.fondo),
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: context.tono(LactoColors.borde)),
                      ),
                      child: Text(
                        entrega.codigoLoteTrazabilidad,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: context.tono(LactoColors.textoSecundario),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.thermostat_outlined,
                          size: 14,
                          color: ctl.esRechazada
                              ? context.tono(LactoColors.error)
                              : context.tono(LactoColors.textoSecundario),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${ctl.temperaturaCelsius.toStringAsFixed(1)} °C · '
                          '${ctl.pruebaAlcoholAprobada ? 'Alcohol 72° OK' : 'Coagulada'}',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: ctl.esRechazada
                                ? context.tono(LactoColors.error)
                                : context.tono(LactoColors.textoSecundario),
                            fontFeatures: AppTheme.cifras,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (onGenerarBoleta != null) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: onGenerarBoleta,
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                      label: const Text('Boleta PDF'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
