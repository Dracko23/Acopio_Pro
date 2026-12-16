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

    final compradores = gState.compradores;
    var comprador = compradores.isNotEmpty ? compradores.first : null;
    final litrosCtrl = TextEditingController();
    final tempCtrl = TextEditingController(text: '4.5');
    final motivoCtrl = TextEditingController();
    final transporteCtrl = TextEditingController(text: 'Cisterna / Ruta mañana');
    var alcoholOk = true;
    var estado = EstadoOperativoEntrega.aceptada;
    final criteriosCumplidos = <String>{
      if (comprador != null) ...comprador.criteriosCalidad.take(2),
    };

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
                  'Registrar entrega · ${productor.nombreCompleto}',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                Text(
                  '${productor.comunidad} · ${productor.rutaNombre}',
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
                        controller: litrosCtrl,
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
                        controller: tempCtrl,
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
                if (compradores.isNotEmpty)
                  DropdownButtonFormField<CatalogoCompradorModel>(
                    isExpanded: true,
                    initialValue: comprador,
                    decoration: const InputDecoration(
                      labelText: 'Destino / Comprador',
                    ),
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
                          criteriosCumplidos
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
                  value: alcoholOk,
                  onChanged: (v) => setModalState(() {
                    alcoholOk = v;
                    if (!v) estado = EstadoOperativoEntrega.rechazada;
                  }),
                ),
                if (comprador != null && comprador!.criteriosCalidad.isNotEmpty) ...[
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
                      for (final crit in comprador!.criteriosCalidad)
                        FilterChip(
                          label: Text(crit, style: const TextStyle(fontSize: 11.5)),
                          selected: criteriosCumplidos.contains(crit),
                          onSelected: (sel) => setModalState(() {
                            if (sel) {
                              criteriosCumplidos.add(crit);
                            } else {
                              criteriosCumplidos.remove(crit);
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
                  selected: {estado},
                  onSelectionChanged: (s) =>
                      setModalState(() => estado = s.first),
                ),
                if (estado == EstadoOperativoEntrega.rechazada) ...[
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('acopio_rapido_motivo_rechazo'),
                    controller: motivoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Motivo específico del rechazo *',
                      hintText: 'Ej. Coagulación en alcohol / olor ácido / envase sucio',
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: transporteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Transporte / unidad',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('btn_confirmar_acopio_rapido'),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    icon: const Icon(Icons.receipt_outlined),
                    label: const Text('Guardar entrega y emitir comprobante'),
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
      final temp = double.tryParse(tempCtrl.text.replaceAll(',', '.')) ?? 5.0;
      if (litros <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ingresa litros recibidos mayores a 0.'),
            backgroundColor: LactoColors.error,
          ),
        );
      } else if (estado == EstadoOperativoEntrega.rechazada &&
          motivoCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Para rechazar una entrega debes indicar el motivo específico.'),
            backgroundColor: LactoColors.error,
          ),
        );
      } else {
        final lote =
            'LR-TJ-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}';
        final compNombre = comprador?.nombre ?? 'Planta / Comprador';
        final obs =
            'Destino: $compNombre · Transporte: ${transporteCtrl.text.trim()} · Criterios verificados: ${criteriosCumplidos.length}/${comprador?.criteriosCalidad.length ?? 0}';

        // 1) Registrar entrega en SQLite (UUID v4, SyncStatus.pendingInsert) vía AcopioBloc
        context.read<AcopioBloc>().add(
              CrearEntregaEvent(
                jornadaId: acopioState.jornadas.first.id,
                productorId: productor.id,
                recolectorId: acopioState.recolectores.first.id,
                codigoLoteTrazabilidad: lote,
                cantidadLitros: litros,
                tipoEnvase: 'Acero inoxidable',
                estadoOperativo: estado,
                observaciones: obs,
                temperaturaCelsius: temp,
                pruebaAlcoholAprobada: alcoholOk,
                densidad: 1.030,
                motivoRechazo: estado == EstadoOperativoEntrega.rechazada
                    ? motivoCtrl.text.trim()
                    : null,
              ),
            );

        // 2) Si no fue rechazada, genera liquidación pendiente auditable con comprobante local
        if (estado != EstadoOperativoEntrega.rechazada && comprador != null) {
          context.read<GestionGanaderaBloc>().add(
                CrearLiquidacionEntregaEvent(
                  entregaId: const Uuid().v4(),
                  productorId: productor.id,
                  compradorId: comprador!.id,
                  fechaEntregaUtc: DateTime.now().toUtc(),
                  litros: litros,
                  precioPactadoBs: comprador!.tarifaReferenciaBs,
                  observaciones: 'Lote $lote · ${transporteCtrl.text.trim()}',
                ),
              );
        }

        // 3) Mostrar comprobante digital local inmediato
        await _mostrarComprobanteLocal(
          context,
          lote: lote,
          productor: productor.nombreCompleto,
          comprador: compNombre,
          litros: litros,
          temp: temp,
          estado: estado,
          motivo: motivoCtrl.text.trim(),
        );
      }
    }

    litrosCtrl.dispose();
    tempCtrl.dispose();
    motivoCtrl.dispose();
    transporteCtrl.dispose();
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
            Text('Lote: $lote', style: const TextStyle(fontWeight: FontWeight.w700)),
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
            ? LactoColors.verdeProductivo.withValues(alpha: 0.45)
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                      color: LactoColors.verdeProductivo,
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
