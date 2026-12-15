import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/active_recall/active_recall_bloc.dart';
import '../../bloc/active_recall/active_recall_state.dart';
import '../../widgets/entrega_card.dart';
import '../../widgets/kpi_card.dart';
import '../../widgets/recall_progreso_card.dart';
import 'entrega_detail_screen.dart';

/// Pantalla 1: Inicio operativo de LactoRuta Tarija.
class InicioScreen extends StatelessWidget {
  const InicioScreen({
    super.key,
    required this.onNuevaEntrega,
    required this.onVerEntregas,
    required this.onVerProductores,
    required this.onIrACalidad,
  });

  final VoidCallback onNuevaEntrega;
  final VoidCallback onVerEntregas;
  final VoidCallback onVerProductores;
  final VoidCallback onIrACalidad;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'LactoRuta Tarija',
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 2),
            Text(
              'Acopio lechero offline-first',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: LactoColors.textoSecundario,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: LactoColors.verdeSuave,
              borderRadius: BorderRadius.circular(LactoRadius.pill),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.offline_pin_outlined,
                  size: 14,
                  color: LactoColors.acentoTexto,
                ),
                SizedBox(width: 5),
                Text(
                  'SQLite local',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: LactoColors.acentoTexto,
                  ),
                ),
              ],
            ),
          ),
        ],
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
              : 'Sin jornada';

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              // Cabecera de jornada: tarjeta limpia con borde fino
              Container(
                padding: const EdgeInsets.all(16),
                decoration: LactoDecor.card(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.event_note_outlined,
                          size: 18,
                          color: LactoColors.textoSecundario,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            jornada != null
                                ? '${jornada.centroNombre} · $fechaJornada · ${jornada.turno}'
                                : 'Control y trazabilidad de la leche · Tarija',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              color: LactoColors.textoSecundario,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Recolección y control de calidad sin conexión',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: LactoColors.textoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${acopioState.rutas.length} rutas · ${acopioState.productores.length} productores · ${acopioState.jornadas.length} jornadas locales',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12.5,
                        color: LactoColors.textoSecundario,
                        fontFeatures: AppTheme.cifras,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            key: const Key('inicio_nueva_entrega_btn'),
                            onPressed: onNuevaEntrega,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Registrar entrega'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: onVerProductores,
                          icon: const Icon(
                            Icons.people_outline_rounded,
                            size: 18,
                          ),
                          label: const Text('Productores'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // KPIs operativos (separando clasificación de leche vs. estadoSync)
              Row(
                children: [
                  Expanded(
                    child: KpiCard(
                      titulo: 'Litros útiles',
                      valor:
                          '${acopioState.totalLitrosAceptados.toStringAsFixed(1)} L',
                      icono: Icons.water_drop_outlined,
                      color: LactoColors.acento,
                      subtitulo:
                          '${acopioState.totalAceptadas} acept. · ${acopioState.totalObservadas} obs.',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: KpiCard(
                      titulo: 'Entregas locales',
                      valor: '${acopioState.totalEntregas}',
                      icono: Icons.local_shipping_outlined,
                      color: LactoColors.textoSecundario,
                      subtitulo:
                          '${acopioState.totalPendienteRevision} por revisar',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: KpiCard(
                      titulo: 'Rechazadas',
                      valor: '${acopioState.totalRechazadas}',
                      icono: Icons.cancel_outlined,
                      color: acopioState.totalRechazadas > 0
                          ? LactoColors.error
                          : LactoColors.textoSecundario,
                      subtitulo:
                          '${acopioState.totalLitrosRechazados.toStringAsFixed(1)} L separados',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: KpiCard(
                      titulo: 'Sin sincronizar',
                      valor: '${acopioState.totalSinEnviar}',
                      icono: Icons.cloud_off_outlined,
                      color: LactoColors.textoSecundario,
                      subtitulo: 'estadoSync: PENDIENTE',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Acceso a Verificación Operativa de Calidad (Active Recall)
              BlocBuilder<ActiveRecallBloc, ActiveRecallState>(
                builder: (context, recallState) {
                  return RecallProgresoCard(
                    state: recallState,
                    onPracticar: onIrACalidad,
                  );
                },
              ),
              const SizedBox(height: 18),

              // Entregas recientes
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Entregas recientes',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: LactoColors.textoPrincipal,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onVerEntregas,
                    child: const Text('Ver todas'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (recientes.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: LactoColors.superficie,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: LactoColors.borde),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 36,
                        color: LactoColors.textoSecundario,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Aún no hay entregas registradas en el dispositivo.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: LactoColors.textoPrincipal,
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

              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: LactoDecor.banner(
                  fondo: LactoColors.neutroSuave,
                  acento: LactoColors.borde,
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: LactoColors.textoSecundario,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Almacenamiento offline-first en SQLite: todas las entregas, planillas CSV y controles se resguardan localmente hasta su sincronización.',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12,
                          color: LactoColors.textoSecundario,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
