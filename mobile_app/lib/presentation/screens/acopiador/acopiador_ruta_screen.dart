import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../../domain/models/estado_operativo.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 2 (Tab 1): Operación rápida en ruta con una mano para el Acopiador.
class AcopiadorRutaScreen extends StatelessWidget {
  const AcopiadorRutaScreen({super.key});

  Future<void> _abrirRecepcionRapida(
    BuildContext context,
    ProductorModel productor,
    AcopioState acopioState,
    GestionGanaderaState gState,
  ) async {
    if (acopioState.jornadas.isEmpty || acopioState.recolectores.isEmpty) return;

    final res = await showModalBottomSheet<_RecepcionRapidaResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RecepcionRapidaModal(
        productor: productor,
        compradores: gState.compradores,
      ),
    );

    if (res == null || !context.mounted) return;

    if (res.litros <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa litros recibidos mayores a 0.'),
          backgroundColor: LactoColors.rojoAlerta,
        ),
      );
      return;
    }
    if (res.estado == EstadoOperativoEntrega.rechazada &&
        res.motivoRechazo.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Para rechazar una entrega debes indicar el motivo específico.'),
          backgroundColor: LactoColors.rojoAlerta,
        ),
      );
      return;
    }

    final lote = 'LR-TJ-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}';
    final compNombre = res.comprador?.nombre ?? 'Planta / Comprador';
    final obs =
        'Destino: $compNombre · Transporte: ${res.transporte.trim()} · Criterios verificados: ${res.criteriosVerificados}/${res.comprador?.criteriosCalidad.length ?? 0}';

    context.read<AcopioBloc>().add(
          CrearEntregaEvent(
            jornadaId: acopioState.jornadas.first.id,
            productorId: productor.id,
            recolectorId: acopioState.recolectores.first.id,
            codigoLoteTrazabilidad: lote,
            cantidadLitros: res.litros,
            tipoEnvase: 'Acero inoxidable',
            estadoOperativo: res.estado,
            observaciones: obs,
            temperaturaCelsius: res.temperatura,
            pruebaAlcoholAprobada: res.alcoholOk,
            densidad: 1.030,
            motivoRechazo: res.estado == EstadoOperativoEntrega.rechazada
                ? res.motivoRechazo.trim()
                : null,
          ),
        );

    if (res.estado != EstadoOperativoEntrega.rechazada &&
        res.comprador != null) {
      context.read<GestionGanaderaBloc>().add(
            CrearLiquidacionEntregaEvent(
              entregaId: const Uuid().v4(),
              productorId: productor.id,
              compradorId: res.comprador!.id,
              fechaEntregaUtc: DateTime.now().toUtc(),
              litros: res.litros,
              precioPactadoBs: res.comprador!.tarifaReferenciaBs,
              observaciones: 'Lote $lote · ${res.transporte.trim()}',
            ),
          );
    }

    await _mostrarComprobanteLocal(
      context,
      lote: lote,
      productor: productor.nombreCompleto,
      comprador: compNombre,
      litros: res.litros,
      temp: res.temperatura,
      estado: res.estado,
      motivo: res.motivoRechazo.trim(),
    );
  }

  Future<void> _mostrarComprobanteLocal(
    BuildContext context, {
    required String lote,
    required String productor,
    required String comprador,
    required double litros,
    required double temp,
    required EstadoOperativoEntrega estado,
    required String motivo,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Comprobante digital local'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lote: $lote',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            Text('Productor: $productor'),
            Text('Destino: $comprador'),
            Text('Cantidad: ${litros.toStringAsFixed(1)} L'),
            Text('Temperatura medida: ${temp.toStringAsFixed(1)} °C'),
            Text('Resultado: ${estado.etiqueta}'),
            if (motivo.isNotEmpty) Text('Motivo rechazo: $motivo'),
            const SizedBox(height: 8),
            const Text(
              'Guardado en SQLite (Pendiente de enviar a la planta central).',
              style: TextStyle(fontSize: 12, color: LactoColors.grisNeutro),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AcopioBloc, AcopioState>(
      builder: (context, aState) {
        return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
          builder: (context, gState) {
            final productores = aState.productores;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                const Text(
                  'Ruta de recolección de hoy',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${gState.visitasRutaHoy.length} de ${productores.length} puntos visitados hoy · Uso rápido en campo',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12.5,
                    color: LactoColors.grisNeutro,
                  ),
                ),
                const SizedBox(height: 12),
                for (final prod in productores) ...[
                  _buildParadaCard(context, prod, aState, gState),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildParadaCard(
    BuildContext context,
    ProductorModel prod,
    AcopioState aState,
    GestionGanaderaState gState,
  ) {
    final visitado = gState.yaVisitoProductorHoy(prod.id);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(
        borderColor: visitado
            ? LactoColors.verdeFuncional.withValues(alpha: 0.45)
            : LactoColors.borde,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prod.nombreCompleto,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: LactoColors.textoPrincipal,
                      ),
                    ),
                    Text(
                      '${prod.comunidad} · ${prod.rutaNombre}',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        color: LactoColors.grisNeutro,
                      ),
                    ),
                  ],
                ),
              ),
              if (visitado)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: LactoColors.verdeSuave,
                    borderRadius: BorderRadius.circular(LactoRadius.pill),
                  ),
                  child: const Text(
                    'Visitado',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: LactoColors.verdeFuncional,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: visitado
                      ? null
                      : () => context.read<GestionGanaderaBloc>().add(
                            RegistrarLlegadaRutaEvent(
                              productorId: prod.id,
                              notas: 'Llegada a punto ${prod.comunidad}',
                            ),
                          ),
                  icon: Icon(
                    visitado ? Icons.check_circle_outline : Icons.place_outlined,
                    size: 18,
                  ),
                  label: Text(visitado ? 'Llegada anotada' : 'Marcar llegada'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  key: Key('btn_recibir_leche_${prod.codigoProductor}'),
                  onPressed: () =>
                      _abrirRecepcionRapida(context, prod, aState, gState),
                  icon: const Icon(Icons.local_shipping_outlined, size: 18),
                  label: const Text('Recibir leche'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecepcionRapidaResult {
  const _RecepcionRapidaResult({
    required this.litros,
    required this.temperatura,
    required this.alcoholOk,
    required this.estado,
    required this.motivoRechazo,
    required this.transporte,
    required this.criteriosVerificados,
    this.comprador,
  });

  final double litros;
  final double temperatura;
  final bool alcoholOk;
  final EstadoOperativoEntrega estado;
  final String motivoRechazo;
  final String transporte;
  final int criteriosVerificados;
  final CatalogoCompradorModel? comprador;
}

class _RecepcionRapidaModal extends StatefulWidget {
  const _RecepcionRapidaModal({
    required this.productor,
    required this.compradores,
  });

  final ProductorModel productor;
  final List<CatalogoCompradorModel> compradores;

  @override
  State<_RecepcionRapidaModal> createState() => _RecepcionRapidaModalState();
}

class _RecepcionRapidaModalState extends State<_RecepcionRapidaModal> {
  final _litrosCtrl = TextEditingController();
  final _tempCtrl = TextEditingController(text: '4.5');
  final _motivoCtrl = TextEditingController();
  final _transporteCtrl = TextEditingController(text: 'Cisterna / Ruta mañana');
  CatalogoCompradorModel? _comprador;
  bool _alcoholOk = true;
  EstadoOperativoEntrega _estado = EstadoOperativoEntrega.aceptada;
  final Set<String> _criteriosCumplidos = {};

  @override
  void initState() {
    super.initState();
    if (widget.compradores.isNotEmpty) {
      _comprador = widget.compradores.first;
      _criteriosCumplidos.addAll(_comprador!.criteriosCalidad.take(2));
    }
  }

  @override
  void dispose() {
    _litrosCtrl.dispose();
    _tempCtrl.dispose();
    _motivoCtrl.dispose();
    _transporteCtrl.dispose();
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
              'Registrar entrega · ${widget.productor.nombreCompleto}',
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: LactoColors.textoPrincipal,
              ),
            ),
            Text(
              '${widget.productor.comunidad} · ${widget.productor.rutaNombre}',
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                color: LactoColors.grisNeutro,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('acopio_rapido_litros'),
                    controller: _litrosCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Litros recibidos *',
                      hintText: 'Ej. 65.0',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('acopio_rapido_temp'),
                    controller: _tempCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Temperatura (°C)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (widget.compradores.isNotEmpty)
              DropdownButtonFormField<CatalogoCompradorModel>(
                isExpanded: true,
                initialValue: _comprador,
                decoration:
                    const InputDecoration(labelText: 'Destino / Comprador'),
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
                      _criteriosCumplidos
                        ..clear()
                        ..addAll(v.criteriosCalidad.take(2));
                    });
                  }
                },
              ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Prueba de alcohol 72° negativa (no coagula)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'La temperatura por sí sola no garantiza aptitud sanitaria completa.',
                style: TextStyle(fontSize: 11.5, color: LactoColors.grisNeutro),
              ),
              value: _alcoholOk,
              onChanged: (v) => setState(() {
                _alcoholOk = v;
                if (!v) _estado = EstadoOperativoEntrega.rechazada;
              }),
            ),
            if (_comprador != null &&
                _comprador!.criteriosCalidad.isNotEmpty) ...[
              const Text(
                'Criterios configurables del comprador:',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: LactoColors.textoPrincipal,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final crit in _comprador!.criteriosCalidad)
                    FilterChip(
                      label: Text(crit, style: const TextStyle(fontSize: 11.5)),
                      selected: _criteriosCumplidos.contains(crit),
                      onSelected: (sel) => setState(() {
                        if (sel) {
                          _criteriosCumplidos.add(crit);
                        } else {
                          _criteriosCumplidos.remove(crit);
                        }
                      }),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            SegmentedButton<EstadoOperativoEntrega>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: EstadoOperativoEntrega.aceptada,
                  label: Text('Aceptado'),
                ),
                ButtonSegment(
                  value: EstadoOperativoEntrega.observada,
                  label: Text('Observado'),
                ),
                ButtonSegment(
                  value: EstadoOperativoEntrega.rechazada,
                  label: Text('Rechazado'),
                ),
              ],
              selected: {_estado},
              onSelectionChanged: (s) => setState(() => _estado = s.first),
            ),
            if (_estado == EstadoOperativoEntrega.rechazada) ...[
              const SizedBox(height: 10),
              TextField(
                key: const Key('acopio_rapido_motivo_rechazo'),
                controller: _motivoCtrl,
                decoration: const InputDecoration(
                  labelText: 'Motivo específico del rechazo *',
                  hintText:
                      'Ej. Coagulación en alcohol / olor ácido / envase sucio',
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _transporteCtrl,
              decoration:
                  const InputDecoration(labelText: 'Transporte / unidad'),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('btn_confirmar_acopio_rapido'),
                onPressed: () {
                  Navigator.of(context).pop(
                    _RecepcionRapidaResult(
                      litros: double.tryParse(
                              _litrosCtrl.text.replaceAll(',', '.')) ??
                          0,
                      temperatura: double.tryParse(
                              _tempCtrl.text.replaceAll(',', '.')) ??
                          5.0,
                      alcoholOk: _alcoholOk,
                      estado: _estado,
                      motivoRechazo: _motivoCtrl.text,
                      transporte: _transporteCtrl.text,
                      criteriosVerificados: _criteriosCumplidos.length,
                      comprador: _comprador,
                    ),
                  );
                },
                icon: const Icon(Icons.receipt_outlined),
                label: const Text('Guardar entrega y emitir comprobante'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
