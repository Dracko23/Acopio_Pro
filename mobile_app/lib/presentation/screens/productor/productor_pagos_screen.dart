import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 1 (Tab 5): Entregas comerciales, liquidaciones, cuentas por cobrar
/// ("¿Cuánto me deben y desde cuándo?") y pagos auditables con comprobante.
class ProductorPagosScreen extends StatelessWidget {
  const ProductorPagosScreen({super.key});

  Future<void> _abrirNuevaLiquidacion(
    BuildContext context,
    String productorId,
    List<CatalogoCompradorModel> compradores,
  ) async {
    if (compradores.isEmpty) return;
    var comprador = compradores.first;
    final litrosCtrl = TextEditingController();
    final precioCtrl =
        TextEditingController(text: comprador.tarifaReferenciaBs.toStringAsFixed(2));
    final descCtrl = TextEditingController(text: '0');
    final obsCtrl = TextEditingController();

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
                const Text(
                  'Registrar entrega para liquidación',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'El precio pactado queda fijo para esta entrega aunque cambien tarifas futuras.',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    color: LactoColors.grisNeutro,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<CatalogoCompradorModel>(
                  isExpanded: true,
                  initialValue: comprador,
                  decoration: const InputDecoration(labelText: 'Comprador *'),
                  items: compradores
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(
                            '${c.nombre} (ref. Bs ${c.tarifaReferenciaBs.toStringAsFixed(2)}/L)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setModalState(() {
                        comprador = v;
                        precioCtrl.text = v.tarifaReferenciaBs.toStringAsFixed(2);
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('liq_litros_field'),
                        controller: litrosCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration:
                            const InputDecoration(labelText: 'Litros *'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        key: const Key('liq_precio_field'),
                        controller: precioCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Precio pactado Bs/L *',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Descuentos (Bs, opcional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: obsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nota o quincena (opcional)',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('btn_guardar_liquidacion'),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Guardar entrega pendiente de cobro'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true && context.mounted) {
      final litros = double.tryParse(litrosCtrl.text.replaceAll(',', '.')) ?? 0;
      final precio = double.tryParse(precioCtrl.text.replaceAll(',', '.')) ?? 0;
      final desc = double.tryParse(descCtrl.text.replaceAll(',', '.')) ?? 0;
      context.read<GestionGanaderaBloc>().add(
            CrearLiquidacionEntregaEvent(
              entregaId: const Uuid().v4(),
              productorId: productorId,
              compradorId: comprador.id,
              fechaEntregaUtc: DateTime.now().toUtc(),
              litros: litros,
              precioPactadoBs: precio,
              descuentosBs: desc,
              observaciones: obsCtrl.text,
            ),
          );
    }

    litrosCtrl.dispose();
    precioCtrl.dispose();
    descCtrl.dispose();
    obsCtrl.dispose();
  }

  Future<void> _abrirRegistrarPago(
    BuildContext context,
    LiquidacionEntregaModel liq,
  ) async {
    final montoCtrl =
        TextEditingController(text: liq.saldoPendienteBs.toStringAsFixed(2));
    final refCtrl = TextEditingController();
    var metodo = 'Transferencia bancaria';

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
                  'Registrar cobro · ${liq.compradorNombre}',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Saldo pendiente actual: Bs ${liq.saldoPendienteBs.toStringAsFixed(2)} (permite abono parcial o total).',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12.5,
                    color: LactoColors.grisNeutro,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('pago_monto_field'),
                  controller: montoCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Monto recibido (Bs) *',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: metodo,
                  decoration: const InputDecoration(labelText: 'Forma de pago'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Transferencia bancaria',
                      child: Text('Transferencia bancaria'),
                    ),
                    DropdownMenuItem(
                      value: 'Efectivo con recibo',
                      child: Text('Efectivo con recibo'),
                    ),
                    DropdownMenuItem(
                      value: 'QR / Depósito',
                      child: Text('QR / Depósito'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => metodo = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('pago_comprobante_field'),
                  controller: refCtrl,
                  decoration: const InputDecoration(
                    labelText: 'N.° de recibo o comprobante *',
                    hintText: 'Ej. REC-2026-089',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('btn_confirmar_pago'),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Confirmar movimiento de pago'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true && context.mounted) {
      final monto = double.tryParse(montoCtrl.text.replaceAll(',', '.')) ?? 0;
      context.read<GestionGanaderaBloc>().add(
            RegistrarMovimientoPagoEvent(
              liquidacionId: liq.id,
              montoBs: monto,
              metodoPago: metodo,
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
        final acopioState = context.watch<AcopioBloc>().state;
        final productorId = state.productorActivoId ??
            (acopioState.productores.isNotEmpty
                ? acopioState.productores.first.id
                : '');
        final liquidaciones = state.liquidacionesProductorActivo;
        final res = state.resumenProductor;

        return Scaffold(
          backgroundColor: LactoColors.fondo,
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('fab_nueva_liquidacion'),
            heroTag: 'fab_pagos',
            onPressed: productorId.isEmpty
                ? null
                : () => _abrirNuevaLiquidacion(
                      context,
                      productorId,
                      state.compradores,
                    ),
            icon: const Icon(Icons.add),
            label: const Text('Registrar entrega'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              const Text(
                'Entregas y cuentas por cobrar',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: LactoColors.textoPrincipal,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                '¿Cuánto me deben y desde cuándo? Cada cobro exige recibo auditable.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: LactoColors.grisNeutro,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: LactoDecor.card(
                  color: res.dineroPendienteCobroBs > 0
                      ? LactoColors.terracotaSuave
                      : LactoColors.verdeSuave,
                  borderColor: res.dineroPendienteCobroBs > 0
                      ? LactoColors.terracota.withValues(alpha: 0.4)
                      : LactoColors.verdeProductivo.withValues(alpha: 0.4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total pendiente de cobro',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        color: LactoColors.textoPrincipal,
                      ),
                    ),
                    Text(
                      'Bs ${res.dineroPendienteCobroBs.toStringAsFixed(2)}',
                      key: const Key('pagos_total_por_cobrar'),
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: res.dineroPendienteCobroBs > 0
                            ? LactoColors.terracota
                            : LactoColors.verdeProductivo,
                        fontFeatures: AppTheme.cifras,
                      ),
                    ),
                    Text(
                      res.dineroPendienteCobroBs > 0
                          ? 'Antigüedad máxima sin cancelar: ${res.diasMayorAntiguedadDeuda} días'
                          : 'Todas las entregas registradas están al día.',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        color: LactoColors.grisNeutro,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (liquidaciones.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: LactoDecor.card(),
                  child: const Text(
                    'No hay entregas ni liquidaciones registradas. Toca «Registrar entrega» para llevar el control de tus cobros.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13.5,
                      color: LactoColors.grisNeutro,
                    ),
                  ),
                )
              else
                for (final liq in liquidaciones) _buildLiqCard(context, liq),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLiqCard(BuildContext context, LiquidacionEntregaModel liq) {
    final colorEstado = switch (liq.estado) {
      EstadoLiquidacion.pagado => LactoColors.verdeProductivo,
      EstadoLiquidacion.pagadoParcialmente => LactoColors.cobalto,
      EstadoLiquidacion.observado => LactoColors.error,
      _ => LactoColors.terracota,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  liq.compradorNombre,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: colorEstado.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  liq.estado.etiqueta,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colorEstado,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${DateFormat('dd/MM/yyyy').format(liq.fechaEntregaUtc.toLocal())} (hace ${liq.diasDesdeEntrega} días) · ${liq.comprobanteLocal}',
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              color: LactoColors.grisNeutro,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(
                '${liq.litros.toStringAsFixed(1)} L × Bs ${liq.precioPactadoBs.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFeatures: AppTheme.cifras,
                ),
              ),
              Text(
                'Esperado: Bs ${liq.totalEsperadoBs.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: LactoColors.verdeOscuro,
                  fontFeatures: AppTheme.cifras,
                ),
              ),
            ],
          ),
          if (liq.movimientos.isNotEmpty) ...[
            const Divider(height: 16),
            for (final m in liq.movimientos)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'Abono Bs ${m.montoBs.toStringAsFixed(2)} · ${m.metodoPago} · Recibo ${m.referenciaComprobante}',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    color: LactoColors.verdeProductivo,
                    fontFeatures: AppTheme.cifras,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  liq.saldoPendienteBs > 0
                      ? 'Por cobrar: Bs ${liq.saldoPendienteBs.toStringAsFixed(2)}'
                      : 'Cancelado totalmente',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: liq.saldoPendienteBs > 0
                        ? LactoColors.terracota
                        : LactoColors.verdeProductivo,
                    fontFeatures: AppTheme.cifras,
                  ),
                ),
              ),
              if (liq.saldoPendienteBs > 0)
                OutlinedButton.icon(
                  onPressed: () => _abrirRegistrarPago(context, liq),
                  icon: const Icon(Icons.payments_outlined, size: 17),
                  label: const Text('Anotar pago'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
