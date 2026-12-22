import '../../widgets/captura_campo.dart';
import 'package:flutter/material.dart';
import '../../widgets/borrador_campo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../../domain/models/declaracion_entrega_model.dart';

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
  ) async {
    final g = context.read<GestionGanaderaBloc>();
    final pendientes = context
        .read<AcopioBloc>()
        .state
        .entregas
        .where((e) =>
            e.productorId == productorId &&
            e.litrosAceptados > 0 &&
            !g.state.liquidaciones.any((l) => l.entregaId == e.id))
        .toList();
    if (pendientes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Sin recepciones aceptadas por liquidar.')));
      return;
    }
    final event = await showModalBottomSheet<CrearLiquidacionEntregaEvent>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => _Liquidar(pendientes, g.state.declaracionesEntrega));
    if (event != null && context.mounted) g.add(event);
  }

  static Future<void> abrirPago(
    BuildContext context,
    LiquidacionEntregaModel liq, {
    double? inicial,
    bool Function()? autorizado,
  }) async {
    final res = await showModalBottomSheet<_PagoFormResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RegistrarPagoModal(liq: liq, inicial: inicial),
    );

    if (res != null && context.mounted) {
      if (autorizado?.call() == false) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('La cuenta cambió. No se registró el pago.')));
        return;
      }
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
        final productorId = state.productorActivoId ?? '';
        final liquidaciones = state.liquidacionesProductorActivo;
        final res = state.resumenProductor;

        return Scaffold(
          backgroundColor: context.tono(LactoColors.fondo),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('fab_nueva_liquidacion'),
            heroTag: 'fab_pagos',
            onPressed: productorId.isEmpty
                ? null
                : () => _abrirNuevaLiquidacion(
                      context,
                      productorId,
                    ),
            icon: const Icon(Icons.add),
            label: const Text('Liquidar recepción'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Text(
                'Entregas y cuentas por cobrar',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.textoPrincipal),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '¿Cuánto me deben y desde cuándo? Nunca mezclamos dinero estimado con dinero pagado.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: context.tono(LactoColors.grisNeutro),
                ),
              ),
              const SizedBox(height: 12),
              Builder(
                builder: (_) {
                  final confirmadas =
                      liquidaciones.where((l) => l.esConfirmada).toList();
                  final pendientesLiq = liquidaciones
                      .where((l) =>
                          l.estado == EstadoLiquidacion.pendienteLiquidacion)
                      .toList();
                  final totalLiquidado = confirmadas.fold<int>(
                        0,
                        (sum, l) => sum + l.totalEsperadoCentavos,
                      ) /
                      100.0;
                  final totalCobrado = confirmadas.fold<int>(
                        0,
                        (sum, l) => sum + l.totalPagadoCentavos,
                      ) /
                      100.0;
                  final fechas = confirmadas
                      .map((l) => l.fechaEntregaUtc.toLocal())
                      .toList()
                    ..sort();
                  final periodo = fechas.isEmpty
                      ? 'Sin liquidaciones confirmadas aún'
                      : 'Período: ${DateFormat('dd/MM/yyyy').format(fechas.first)} al ${DateFormat('dd/MM/yyyy').format(fechas.last)}';
                  final totalPorConfirmar = pendientesLiq.fold<int>(
                        0,
                        (sum, l) => sum + l.totalEsperadoCentavos,
                      ) /
                      100.0;
                  final notaPend = pendientesLiq.isEmpty
                      ? ''
                      : '\nPor confirmar: Bs ${totalPorConfirmar.toStringAsFixed(2)} (${pendientesLiq.length} entrega(s) pendiente(s) de liquidación, aún no es deuda confirmada).';
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: LactoDecor.card(
                      context,
                      color: res.dineroPendienteCobroBs > 0
                          ? context.tono(LactoColors.maizSuave)
                          : context.tono(LactoColors.verdeSuave),
                      borderColor: res.dineroPendienteCobroBs > 0
                          ? LactoColors.maiz
                          : context
                              .tono(LactoColors.verdeFuncional)
                              .withValues(alpha: 0.4),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total pendiente de cobro',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.tono(LactoColors.textoPrincipal),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Bs ${res.dineroPendienteCobroBs.toStringAsFixed(2)}',
                          key: const Key('pagos_total_por_cobrar'),
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: res.dineroPendienteCobroBs > 0
                                ? context.tono(LactoColors.terracota)
                                : context.tono(LactoColors.verdeFuncional),
                            fontFeatures: AppTheme.cifras,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          res.dineroPendienteCobroBs > 0
                              ? 'Antigüedad máxima sin cancelar: ${res.diasMayorAntiguedadDeuda} días'
                              : 'Todas las entregas liquidadas están al día.',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12,
                            color: context.tono(LactoColors.grisNeutro),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        Text(
                          '$periodo\nOrigen: ${confirmadas.length} liquidación(es) confirmada(s) — excluye declaraciones pendientes.$notaPend',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 11.5,
                            height: 1.35,
                            color: context.tono(LactoColors.textoSecundario),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Text(
                              'Liquidado: Bs ${totalLiquidado.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: context.tono(LactoColors.textoPrincipal),
                                fontFeatures: AppTheme.cifras,
                              ),
                            ),
                            Text(
                              'Cobrado: Bs ${totalCobrado.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: context.tono(LactoColors.verdeFuncional),
                                fontFeatures: AppTheme.cifras,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              if (liquidaciones.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: LactoDecor.card(context),
                  child: Text(
                    'Usa «Liquidar recepción» para calcular el importe de la leche aceptada.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13.5,
                      color: context.tono(LactoColors.grisNeutro),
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
    final estadoVisible = liq.estadoEfectivo;
    final colorEstado = switch (estadoVisible) {
      EstadoLiquidacion.pagado => context.tono(LactoColors.verdeFuncional),
      EstadoLiquidacion.pagadoParcialmente => context.tono(LactoColors.cobalto),
      EstadoLiquidacion.observado => context.tono(LactoColors.rojoAlerta),
      EstadoLiquidacion.pendienteLiquidacion ||
      EstadoLiquidacion.anulada =>
        context.tono(LactoColors.grisNeutro),
      EstadoLiquidacion.liquidado => context.tono(LactoColors.terracota),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                liq.compradorNombre,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.textoPrincipal),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: colorEstado.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  estadoVisible.etiqueta,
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
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              color: context.tono(LactoColors.grisNeutro),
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
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.azulTinta),
                  fontFeatures: AppTheme.cifras,
                ),
              ),
            ],
          ),
          if (liq.movimientos.isNotEmpty) ...[
            const Divider(height: 16),
            for (final m in liq.movimientos) ...[
              FotoLocal('pago:${m.id}', 'Foto del recibo'),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'Cobrado: Bs ${m.montoBs.toStringAsFixed(2)} · ${m.metodoPago} · Recibo ${m.referenciaComprobante}',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    color: context.tono(LactoColors.verdeFuncional),
                    fontFeatures: AppTheme.cifras,
                  ),
                ),
              ),
            ],
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  estadoVisible == EstadoLiquidacion.anulada
                      ? 'Liquidación anulada'
                      : estadoVisible == EstadoLiquidacion.pendienteLiquidacion
                          ? 'Estimación pendiente de confirmar'
                          : liq.saldoPendienteCentavos > 0
                              ? 'Por cobrar: Bs ${liq.saldoPendienteBs.toStringAsFixed(2)}'
                              : 'Cancelado totalmente',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: liq.esConfirmada && liq.saldoPendienteCentavos > 0
                        ? context.tono(LactoColors.terracota)
                        : context.tono(LactoColors.verdeFuncional),
                    fontFeatures: AppTheme.cifras,
                  ),
                ),
              ),
              if (liq.esConfirmada && liq.saldoPendienteCentavos > 0)
                OutlinedButton.icon(
                  onPressed: () => abrirPago(context, liq),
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

class _Liquidar extends StatefulWidget {
  const _Liquidar(this.entregas, this.declaraciones);
  final List<EntregaConCalidad> entregas;
  final List<DeclaracionEntregaModel> declaraciones;
  @override
  State<_Liquidar> createState() => _LiquidarState();
}

class _LiquidarState extends State<_Liquidar> {
  late EntregaConCalidad entrega;
  final comprador = TextEditingController(),
      precio = TextEditingController(),
      descuento = TextEditingController();
  void seleccionar(EntregaConCalidad e) {
    entrega = e;
    final d =
        widget.declaraciones.where((d) => d.id == e.declaracionId).firstOrNull;
    comprador.text = d?.compradorNombre ?? '';
    precio.text = d?.precioPactadoBs?.toString() ?? '';
    descuento.clear();
  }

  @override
  void initState() {
    super.initState();
    seleccionar(widget.entregas.first);
  }

  @override
  void dispose() {
    comprador.dispose();
    precio.dispose();
    descuento.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = double.tryParse(precio.text.replaceAll(',', '.')) ?? 0;
    final d = descuento.text.trim().isEmpty
        ? 0.0
        : double.tryParse(descuento.text.replaceAll(',', '.')) ?? double.nan;
    final total = entrega.litrosAceptados * p - d;
    final valido = total.isFinite &&
        total >= 0.005 &&
        d >= 0 &&
        comprador.text.trim().isNotEmpty;
    return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 4, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Liquidar recepción',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          DropdownButtonFormField<EntregaConCalidad>(
              initialValue: entrega,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Lote recibido'),
              items: [
                for (final e in widget.entregas)
                  DropdownMenuItem(
                      value: e,
                      child: Text(
                          '${DateFormat('dd/MM').format(e.fechaHoraEntrega.toLocal())} · ${e.codigoLoteTrazabilidad}'))
              ],
              onChanged: (e) {
                if (e != null) setState(() => seleccionar(e));
              }),
          const SizedBox(height: 12),
          Text(
              '${entrega.litrosAceptados} L aceptados · ${entrega.rechazoTotal} L rechazados'),
          for (final (c, label) in [
            (comprador, 'Comprador'),
            (precio, 'Precio acordado (Bs/L)'),
            (descuento, 'Descuento (Bs, opcional)')
          ]) ...[
            const SizedBox(height: 12),
            TextField(
                controller: c,
                onChanged: (_) => setState(() {}),
                keyboardType: c == comprador
                    ? TextInputType.text
                    : const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: label))
          ],
          const SizedBox(height: 16),
          FilledButton(
              onPressed: !valido
                  ? null
                  : () => Navigator.pop(
                      context,
                      CrearLiquidacionEntregaEvent(
                          entregaId: entrega.id,
                          productorId: entrega.productorId,
                          compradorId: '',
                          nombreComprador: comprador.text.trim(),
                          fechaEntregaUtc: entrega.fechaHoraEntrega.toUtc(),
                          litros: entrega.litrosAceptados,
                          precioPactadoBs: p,
                          descuentosBs: d,
                          observaciones: '')),
              child: Text(valido
                  ? 'Confirmar Bs ${total.toStringAsFixed(2)}'
                  : 'Completa comprador y precio'))
        ]));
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
  const _RegistrarPagoModal({required this.liq, this.inicial});
  final double? inicial;

  final LiquidacionEntregaModel liq;

  @override
  State<_RegistrarPagoModal> createState() => _RegistrarPagoModalState();
}

class _RegistrarPagoModalState extends State<_RegistrarPagoModal>
    with BorradorCampo<_RegistrarPagoModal> {
  String? error;
  @override
  Map<String, String> extras() => {'metodo': _metodo};
  @override
  void aplicarExtras(Map<String, String> datos) {
    if (['Transferencia bancaria', 'Efectivo con recibo', 'QR / Depósito']
        .contains(datos['metodo'])) {
      _metodo = datos['metodo']!;
    }
  }

  late final TextEditingController _montoCtrl;
  final _refCtrl = TextEditingController();
  String _metodo = 'Transferencia bancaria';

  @override
  void initState() {
    super.initState();
    _montoCtrl = TextEditingController(
      text: (widget.inicial ?? widget.liq.saldoPendienteBs).toStringAsFixed(2),
    );
    recuperar(
        'pago:${widget.liq.id}', {'monto': _montoCtrl, 'referencia': _refCtrl});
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
            aviso,
            Text(
              'Registrar cobro · ${widget.liq.compradorNombre}',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Saldo pendiente actual: Bs ${widget.liq.saldoPendienteBs.toStringAsFixed(2)} (permite abono parcial o total).',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12.5,
                color: context.tono(LactoColors.grisNeutro),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(children: [
              TextButton.icon(
                  onPressed: () => leerCodigo(context, _refCtrl,
                      monto: _montoCtrl, ocr: true),
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: const Text('Leer recibo')),
              TextButton.icon(
                  onPressed: () => leerCodigo(context, _refCtrl),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Leer QR'))
            ]),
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
              key: ValueKey(_metodo),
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
                if (v != null) {
                  setState(() => _metodo = v);
                  anotar();
                }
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
            if (error != null)
              Semantics(
                  liveRegion: true,
                  child: Text(error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error))),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('btn_confirmar_pago'),
                onPressed: () {
                  final monto =
                      double.tryParse(_montoCtrl.text.replaceAll(',', '.'));
                  if (monto == null ||
                      !monto.isFinite ||
                      monto <= 0 ||
                      monto > widget.liq.saldoPendienteBs + .000001) {
                    setState(() => error =
                        'El monto debe ser mayor a cero y no superar el saldo.');
                    return;
                  }
                  if (_refCtrl.text.trim().isEmpty ||
                      widget.liq.movimientos.any((p) =>
                          p.referenciaComprobante.trim().toLowerCase() ==
                          _refCtrl.text.trim().toLowerCase())) {
                    setState(() =>
                        error = 'Escribe un número de comprobante nuevo.');
                    return;
                  }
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
