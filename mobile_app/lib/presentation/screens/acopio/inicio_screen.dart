import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/usecases/queseria/calculador_queseria_costos_usecase.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../widgets/entrega_card.dart';
import '../../widgets/kpi_card.dart';
import 'entrega_detail_screen.dart';

/// Tablero Agro-Lechero & Rentabilidad del Valle Central de Tarija (V2).
class InicioScreen extends StatelessWidget {
  const InicioScreen({
    super.key,
    required this.onNuevaEntrega,
    required this.onVerEntregas,
    required this.onVerProductores,
    required this.onIrAQueseria,
    required this.onIrASincronizar,
  });

  final VoidCallback onNuevaEntrega;
  final VoidCallback onVerEntregas;
  final VoidCallback onVerProductores;
  final VoidCallback onIrAQueseria;
  final VoidCallback onIrASincronizar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('LactoRuta Tarija'),
            const SizedBox(height: 2),
            Text(
              'Valle Central · San Lorenzo · Cercado · Padcaya',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                color: context.tono(LactoColors.textoSecundario),
              ),
            ),
          ],
        ),
      ),
      body: BlocBuilder<AcopioBloc, AcopioState>(
        builder: (context, acopioState) {
          if (acopioState.status == AcopioStatus.cargando &&
              acopioState.entregas.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final recientes = acopioState.entregas.take(3).toList();
          final jornada = acopioState.jornadaActiva;
          final fechaJornada = jornada != null
              ? DateFormat('dd/MM/yyyy').format(jornada.fechaJornada.toLocal())
              : 'Jornada activa';

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              // Tarjeta Hero Verde Valle Profundo con liquidación en Bs.
              Container(
                padding: const EdgeInsets.all(18),
                decoration: LactoDecor.heroValle(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: context
                                  .tono(Colors.white)
                                  .withValues(alpha: 0.14),
                              borderRadius:
                                  BorderRadius.circular(LactoRadius.pill),
                            ),
                            child: Text(
                              '$fechaJornada · Bs ${CalculadorQueseriaCostosUseCase.tarifaNegociadaPlantaBs.toStringAsFixed(2)}/L ref.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: LactoColors.textoSobreOscuroSuave,
                                fontFeatures: AppTheme.cifras,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          acopioState.totalSinEnviar == 0
                              ? Icons.cloud_done_outlined
                              : Icons.cloud_upload_outlined,
                          size: 18,
                          color: acopioState.totalSinEnviar == 0
                              ? context.tono(LactoColors.verdeSuave)
                              : LactoColors.maiz,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Valor a liquidar hoy',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12,
                                  color: LactoColors.textoSobreOscuroSuave,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Bs ${acopioState.totalValorLiquidacionBs.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.5,
                                  color: Colors.white,
                                  fontFeatures: AppTheme.cifras,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Litros útiles',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 11.5,
                                color: LactoColors.textoSobreOscuroSuave,
                              ),
                            ),
                            Text(
                              '${acopioState.totalLitrosAceptados.toStringAsFixed(1)} L',
                              style: const TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFeatures: AppTheme.cifras,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _heroMiniStat(
                              'Planta EBA/PIL',
                              '${acopioState.totalLitrosPlantaIndustrial.toStringAsFixed(1)} L',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 26,
                            color: context
                                .tono(Colors.white)
                                .withValues(alpha: 0.2),
                          ),
                          Expanded(
                            child: _heroMiniStat(
                              'Quesería',
                              '${acopioState.totalLitrosQueseriaArtesanal.toStringAsFixed(1)} L',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 26,
                            color: context
                                .tono(Colors.white)
                                .withValues(alpha: 0.2),
                          ),
                          Expanded(
                            child: _heroMiniStat(
                              'En ordeño',
                              '${acopioState.totalVacasEnOrdeno} vacas',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Accesos directos táctiles de 1 toque (2x2)
              Row(
                children: [
                  Expanded(
                    child: _accionRapida(
                      context,
                      key: const Key('inicio_nueva_entrega_btn'),
                      icono: Icons.add_circle_outline_rounded,
                      titulo: 'Registrar entrega',
                      subtitulo: 'Acopio y frío',
                      color: context.tono(LactoColors.valleOscuro),
                      onTap: onNuevaEntrega,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _accionRapida(
                      context,
                      icono: Icons.soup_kitchen_outlined,
                      titulo: 'Quesería y Costos',
                      subtitulo: 'Queso · Bs/L',
                      color: context.tono(LactoColors.cobre),
                      onTap: onIrAQueseria,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _accionRapida(
                      context,
                      icono: Icons.upload_file_outlined,
                      titulo: 'Planilla CSV',
                      subtitulo: 'Carga Isolate',
                      color: context.tono(LactoColors.acentoTexto),
                      onTap: onVerEntregas,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _accionRapida(
                      context,
                      icono: Icons.sync_rounded,
                      titulo: 'Sincronizar 3 Nodos',
                      subtitulo: '${acopioState.totalSinEnviar} pendientes',
                      color: context.tono(LactoColors.cobalto),
                      onTap: onIrASincronizar,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // KPIs ganaderos y sanitarios (2x2)
              Row(
                children: [
                  Expanded(
                    child: KpiCard(
                      titulo: 'Fincas activas',
                      valor: '${acopioState.productores.length}',
                      icono: Icons.agriculture_outlined,
                      color: context.tono(LactoColors.valleOscuro),
                      subtitulo:
                          '${acopioState.totalVacasEnOrdeno}/${acopioState.totalCabezasHato} en ordeño',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: KpiCard(
                      titulo: 'Rechazadas',
                      valor: '${acopioState.totalRechazadas}',
                      icono: Icons.cancel_outlined,
                      color: acopioState.totalRechazadas > 0
                          ? context.tono(LactoColors.error)
                          : context.tono(LactoColors.acentoTexto),
                      subtitulo:
                          '${acopioState.totalLitrosRechazados.toStringAsFixed(1)} L fuera norma',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Entregas recientes
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Acopio reciente del valle',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: context.tono(LactoColors.textoPrincipal),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onVerEntregas,
                    child: const Text('Ver todo'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (recientes.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: LactoDecor.card(context),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 32,
                        color: context.tono(LactoColors.textoSecundario),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sin entregas registradas en esta jornada.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: context.tono(LactoColors.textoPrincipal),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...recientes.map(
                  (entrega) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EntregaCard(
                      entrega: entrega,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              EntregaDetailScreen(entregaId: entrega.id),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _heroMiniStat(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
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
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontFeatures: AppTheme.cifras,
            ),
          ),
        ],
      ),
    );
  }

  Widget _accionRapida(
    BuildContext context, {
    Key? key,
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: LactoDecor.card(context),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(LactoRadius.card),
        child: InkWell(
          key: key,
          onTap: onTap,
          borderRadius: BorderRadius.circular(LactoRadius.card),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icono, size: 19, color: color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: LactoColors.textoPrincipal,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitulo,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11,
                          color: LactoColors.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
