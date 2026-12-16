import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 3 (Tab 1): Recepción comercial de lotes, tarifas configurables por
/// comprador y control de liquidaciones pendientes con abonos auditables.
class PlantaRecepcionScreen extends StatelessWidget {
  const PlantaRecepcionScreen({super.key});

  Future<void> _editarTarifaComprador(
    BuildContext context,
    CatalogoCompradorModel comp,
  ) async {
    final tarifaCtrl =
        TextEditingController(text: comp.tarifaReferenciaBs.toStringAsFixed(2));
    final criteriosCtrl =
        TextEditingController(text: comp.criteriosCalidad.join('\n'));

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Configurar comprador · ${comp.nombre}',
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Solo aplica a entregas futuras; las liquidaciones anteriores conservan su precio pactado.',
                style: TextStyle(fontSize: 12, color: LactoColors.grisNeutro),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tarifaCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Precio de referencia vigente (Bs/L)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: criteriosCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Criterios de recepción (uno por línea)',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Guardar configuración'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true && context.mounted) {
      final nuevaTarifa =
          double.tryParse(tarifaCtrl.text.replaceAll(',', '.')) ?? 0;
      final criterios = criteriosCtrl.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      context.read<GestionGanaderaBloc>().add(
            ActualizarTarifaCompradorEvent(
              compradorId: comp.id,
              nuevaTarifaBs: nuevaTarifa,
              criteriosCalidad: criterios,
            ),
          );
    }

    tarifaCtrl.dispose();
    criteriosCtrl.dispose();
  }

  Future<void> _registrarDesembolso(
    BuildContext context,
    LiquidacionEntregaModel liq,
  ) async {
    final montoCtrl =
        TextEditingController(text: liq.saldoPendienteBs.toStringAsFixed(2));
    final refCtrl = TextEditingController();

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Registrar pago a ${liq.productorNombre}',
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: montoCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText:
                    'Monto a pagar (máx. Bs ${liq.saldoPendienteBs.toStringAsFixed(2)})',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: refCtrl,
              decoration: const InputDecoration(
                labelText: 'N.° de comprobante / transferencia *',
                hintText: 'Ej. TRF-PLANTA-102',
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Emitir pago con respaldo'),
              ),
            ),
          ],
        ),
      ),
    );

    if (ok == true && context.mounted) {
      final monto = double.tryParse(montoCtrl.text.replaceAll(',', '.')) ?? 0;
      context.read<GestionGanaderaBloc>().add(
            RegistrarMovimientoPagoEvent(
              liquidacionId: liq.id,
              montoBs: monto,
              metodoPago: 'Liquidación de planta',
              referenciaComprobante: refCtrl.text,
            ),
          );
    }

    montoCtrl.dispose();
    refCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
      builder: (context, state) {
        final pendientes =
            state.liquidaciones.where((l) => l.saldoPendienteBs > 0).toList();
        final totalPorPagar =
            pendientes.fold(0.0, (acc, l) => acc + l.saldoPendienteBs);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            const Text(
              'Recepción comercial y liquidaciones',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: LactoColors.textoPrincipal,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Control de proveedores, tarifas configurables y pagos pendientes.',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12.5,
                color: LactoColors.grisNeutro,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: LactoDecor.card(),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Liquidaciones por cancelar',
                          style: TextStyle(
                            fontSize: 12,
                            color: LactoColors.grisNeutro,
                          ),
                        ),
                        Text(
                          'Bs ${totalPorPagar.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: LactoColors.terracota,
                            fontFeatures: AppTheme.cifras,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${pendientes.length} lotes',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: LactoColors.verdeOscuro,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Compradores y tarifas configurables (validar en campo)',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final comp in state.compradores)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: LactoDecor.card(),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            comp.nombre,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Tarifa ref.: Bs ${comp.tarifaReferenciaBs.toStringAsFixed(2)}/L · ${comp.criteriosCalidad.length} criterios',
                            style: const TextStyle(
                              fontSize: 12,
                              color: LactoColors.grisNeutro,
                              fontFeatures: AppTheme.cifras,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => _editarTarifaComprador(context, comp),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      child: const Text('Editar'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            const Text(
              'Lotes pendientes de liquidación / pago',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            if (pendientes.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: LactoDecor.card(),
                child: const Text(
                  'No existen liquidaciones pendientes por cancelar.',
                  style: TextStyle(fontSize: 13, color: LactoColors.grisNeutro),
                ),
              )
            else
              for (final liq in pendientes)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: LactoDecor.card(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${liq.productorNombre} · ${liq.compradorNombre}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            'Bs ${liq.saldoPendienteBs.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: LactoColors.terracota,
                              fontFeatures: AppTheme.cifras,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${DateFormat('dd/MM/yyyy').format(liq.fechaEntregaUtc.toLocal())} · ${liq.litros.toStringAsFixed(1)} L × Bs ${liq.precioPactadoBs.toStringAsFixed(2)} · ${liq.estado.etiqueta}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: LactoColors.grisNeutro,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (liq.estado ==
                              EstadoLiquidacion.pendienteLiquidacion)
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    context.read<GestionGanaderaBloc>().add(
                                          ActualizarEstadoLiquidacionEvent(
                                            liquidacionId: liq.id,
                                            nuevoEstado:
                                                EstadoLiquidacion.liquidado,
                                          ),
                                        ),
                                child: const Text('Aprobar liquidación'),
                              ),
                            ),
                          if (liq.estado ==
                              EstadoLiquidacion.pendienteLiquidacion)
                            const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _registrarDesembolso(context, liq),
                              child: const Text('Registrar abono'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }
}
