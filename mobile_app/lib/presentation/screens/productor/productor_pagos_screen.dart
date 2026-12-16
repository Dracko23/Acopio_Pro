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
    final res = await showModalBottomSheet<_LiquidacionFormResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NuevaLiquidacionModal(compradores: compradores),
    );

    if (res != null && context.mounted) {
      context.read<GestionGanaderaBloc>().add(
            CrearLiquidacionEntregaEvent(
              entregaId: const Uuid().v4(),
              productorId: productorId,
              compradorId: res.compradorId,
              fechaEntregaUtc: DateTime.now().toUtc(),
              litros: res.litros,
              precioPactadoBs: res.precio,
              descuentosBs: res.descuentos,
              observaciones: res.observaciones,
            ),
          );
    }
  }

  Future<void> _abrirRegistrarPago(
    BuildContext context,
    LiquidacionEntregaModel liq,
  ) async {
    final res = await showModalBottomSheet<_PagoFormResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RegistrarPagoModal(liq: liq),
    );

    if (res != null && context.mounted) {
      context.read<GestionGanaderaBloc>().add(
            RegistrarMovimientoPagoEvent(
              liquidacionId: liq.id,
              montoBs: res.montoBs,
              metodoPago: res.metodo,
              referenciaComprobante: res.referencia,
            ),
          );
    }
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
                '¿Cuánto me deben y desde cuándo? Nunca mezclamos dinero estimado con dinero pagado.',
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
                      ? LactoColors.maizSuave
                      : LactoColors.verdeSuave,
                  borderColor: res.dineroPendienteCobroBs > 0
                      ? LactoColors.maiz
                      : LactoColors.verdeFuncional.withValues(alpha: 0.4),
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
                            : LactoColors.verdeFuncional,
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
      EstadoLiquidacion.pagado => LactoColors.verdeFuncional,
      EstadoLiquidacion.pagadoParcialmente => LactoColors.cobalto,
      EstadoLiquidacion.observado => LactoColors.rojoAlerta,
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
                  color: LactoColors.azulTinta,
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
                  'Pagado efectivo: Bs ${m.montoBs.toStringAsFixed(2)} · ${m.metodoPago} · Recibo ${m.referenciaComprobante}',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    color: LactoColors.verdeFuncional,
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
                        : LactoColors.verdeFuncional,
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

class _LiquidacionFormResult {
  const _LiquidacionFormResult({
    required this.compradorId,
    required this.litros,
    required this.precio,
    required this.descuentos,
    required this.observaciones,
  });

  final String compradorId;
  final double litros;
  final double precio;
  final double descuentos;
  final String observaciones;
}

class _NuevaLiquidacionModal extends StatefulWidget {
  const _NuevaLiquidacionModal({required this.compradores});

  final List<CatalogoCompradorModel> compradores;

  @override
  State<_NuevaLiquidacionModal> createState() => _NuevaLiquidacionModalState();
}

class _NuevaLiquidacionModalState extends State<_NuevaLiquidacionModal> {
  late CatalogoCompradorModel _comprador;
  final _litrosCtrl = TextEditingController();
  late final TextEditingController _precioCtrl;
  final _descCtrl = TextEditingController(text: '0');
  final _obsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _comprador = widget.compradores.first;
    _precioCtrl = TextEditingController(
      text: _comprador.tarifaReferenciaBs.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _litrosCtrl.dispose();
    _precioCtrl.dispose();
    _descCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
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
              initialValue: _comprador,
              decoration: const InputDecoration(labelText: 'Comprador *'),
              items: widget.compradores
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
                  setState(() {
                    _comprador = v;
                    _precioCtrl.text = v.tarifaReferenciaBs.toStringAsFixed(2);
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
                    controller: _litrosCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Litros *'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('liq_precio_field'),
                    controller: _precioCtrl,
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
              controller: _descCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Descuentos (Bs, opcional)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _obsCtrl,
              decoration: const InputDecoration(
                labelText: 'Nota o quincena (opcional)',
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('btn_guardar_liquidacion'),
                onPressed: () {
                  Navigator.of(context).pop(
                    _LiquidacionFormResult(
                      compradorId: _comprador.id,
                      litros: double.tryParse(
                              _litrosCtrl.text.replaceAll(',', '.')) ??
                          0,
                      precio: double.tryParse(
                              _precioCtrl.text.replaceAll(',', '.')) ??
                          0,
                      descuentos: double.tryParse(
                              _descCtrl.text.replaceAll(',', '.')) ??
                          0,
                      observaciones: _obsCtrl.text,
                    ),
                  );
                },
                child: const Text('Guardar entrega pendiente de cobro'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PagoFormResult {
  const _PagoFormResult({
    required this.montoBs,
    required this.metodo,
    required this.referencia,
  });

  final double montoBs;
  final String metodo;
  final String referencia;
}

class _RegistrarPagoModal extends StatefulWidget {
  const _RegistrarPagoModal({required this.liq});

  final LiquidacionEntregaModel liq;

  @override
  State<_RegistrarPagoModal> createState() => _RegistrarPagoModalState();
}

class _RegistrarPagoModalState extends State<_RegistrarPagoModal> {
  late final TextEditingController _montoCtrl;
  final _refCtrl = TextEditingController();
  String _metodo = 'Transferencia bancaria';

  @override
  void initState() {
    super.initState();
    _montoCtrl = TextEditingController(
      text: widget.liq.saldoPendienteBs.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Registrar cobro · ${widget.liq.compradorNombre}',
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: LactoColors.textoPrincipal,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Saldo pendiente actual: Bs ${widget.liq.saldoPendienteBs.toStringAsFixed(2)} (permite abono parcial o total).',
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12.5,
                color: LactoColors.grisNeutro,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('pago_monto_field'),
              controller: _montoCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration:
                  const InputDecoration(labelText: 'Monto recibido (Bs) *'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _metodo,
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
                if (v != null) setState(() => _metodo = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('pago_comprobante_field'),
              controller: _refCtrl,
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
                onPressed: () {
                  Navigator.of(context).pop(
                    _PagoFormResult(
                      montoBs: double.tryParse(
                              _montoCtrl.text.replaceAll(',', '.')) ??
                          0,
                      metodo: _metodo,
                      referencia: _refCtrl.text,
                    ),
                  );
                },
                child: const Text('Confirmar movimiento de pago'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
