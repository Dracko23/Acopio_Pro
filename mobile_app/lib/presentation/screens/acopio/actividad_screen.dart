import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/declaracion_entrega_model.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';
import '../../widgets/captura_campo.dart';
import 'entrega_detail_screen.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../productor/productor_ordeno_screen.dart';
import '../productor/declarar_entrega_screen.dart';

enum _TipoActividad { produccion, entrega, gasto, cobro }

class ActividadScreen extends StatefulWidget {
  const ActividadScreen({
    super.key,
    required this.productorId,
    required this.onRegistrarOrdeno,
    required this.onDeclararEntrega,
    this.initialQuery = '',
  });

  final String? productorId;
  final VoidCallback onRegistrarOrdeno;
  final VoidCallback onDeclararEntrega;
  final String initialQuery;

  @override
  State<ActividadScreen> createState() => _ActividadScreenState();
}

class _ActividadScreenState extends State<ActividadScreen> {
  final _busqueda = TextEditingController();
  String _filtro = 'Todo';
  String _periodo = 'Todo';

  @override
  void initState() {
    super.initState();
    _busqueda.text = widget.initialQuery;
  }

  @override
  void didUpdateWidget(covariant ActividadScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery != widget.initialQuery &&
        _busqueda.text != widget.initialQuery) {
      _busqueda.text = widget.initialQuery;
    }
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  List<_Actividad> _crearActividades(
    AcopioState acopio,
    GestionGanaderaState ganaderia,
  ) {
    final productorId = widget.productorId;
    if (productorId == null) return const [];
    final rows = <_Actividad>[];
    for (final ordeno in ganaderia.ordenos
        .where((row) => row.productorId == productorId && !row.esDemo)) {
      rows.add(_Actividad(
        id: ordeno.id,
        fecha: ordeno.fechaUtc,
        tipo: _TipoActividad.produccion,
        titulo: 'Ordeño · ${ordeno.turno.etiqueta}',
        detalle:
            '${ordeno.litros.toStringAsFixed(1)} L · ${ordeno.destino.etiqueta}',
        icono: Icons.water_drop_outlined,
        payload: ordeno,
      ));
    }
    for (final declaracion in ganaderia.declaracionesEntrega
        .where((row) => row.productorId == productorId)) {
      rows.add(_Actividad(
        id: declaracion.id,
        fecha: declaracion.fechaHoraUtc,
        tipo: _TipoActividad.entrega,
        titulo: declaracion.recepcionId != null
            ? 'Entrega recibida'
            : declaracion.estaVigente
                ? 'Entrega declarada'
                : 'Declaración anulada',
        detalle: _detalleDeclaracion(declaracion),
        icono: Icons.local_shipping_outlined,
        payload: declaracion,
      ));
    }
    for (final entrega
        in acopio.entregas.where((row) => row.productorId == productorId)) {
      rows.add(_Actividad(
        id: entrega.id,
        fecha: entrega.fechaHoraEntrega,
        tipo: _TipoActividad.entrega,
        titulo: 'Recepción del centro · ${entrega.estadoOperativo.etiqueta}',
        detalle:
            '${entrega.litrosAceptados} L aceptados · ${entrega.rechazoTotal} L rechazados · ${entrega.codigoLoteTrazabilidad}',
        icono: Icons.fact_check_outlined,
        payload: entrega,
      ));
    }
    for (final gasto in ganaderia.gastos
        .where((row) => row.productorId == productorId && !row.esDemo)) {
      rows.add(_Actividad(
        id: gasto.id,
        fecha: gasto.fechaUtc,
        tipo: _TipoActividad.gasto,
        titulo: gasto.categoria.etiqueta,
        detalle:
            '${gasto.descripcion} · Bs ${gasto.montoBs.toStringAsFixed(2)}',
        icono: Icons.receipt_long_outlined,
        payload: gasto,
      ));
    }
    for (final liquidacion in ganaderia.liquidaciones
        .where((row) => row.productorId == productorId && !row.esDemo)) {
      for (final pago in liquidacion.movimientos.where((row) => !row.esDemo)) {
        rows.add(_Actividad(
          id: pago.id,
          fecha: pago.fechaPagoUtc,
          tipo: _TipoActividad.cobro,
          titulo: 'Pago recibido · ${liquidacion.compradorNombre}',
          detalle:
              'Bs ${pago.montoBs.toStringAsFixed(2)} · ${pago.metodoPago} · ${pago.referenciaComprobante}',
          icono: Icons.payments_outlined,
          payload: pago,
        ));
      }
    }
    rows.sort((a, b) => b.fecha.compareTo(a.fecha));
    return rows;
  }

  String _detalleDeclaracion(DeclaracionEntregaModel declaracion) {
    final parts = <String>['${declaracion.litros.toStringAsFixed(1)} L'];
    if (declaracion.compradorNombre?.isNotEmpty == true) {
      parts.add(declaracion.compradorNombre!);
    }
    if (declaracion.pendiente) parts.add('espera confirmación');
    return parts.join(' · ');
  }

  Future<void> _abrirActividad(_Actividad actividad) async {
    final payload = actividad.payload;
    if (payload is EntregaConCalidad) {
      await Navigator.of(context).push<void>(MaterialPageRoute<void>(
        builder: (_) => EntregaDetailScreen(entregaId: payload.id),
      ));
      return;
    }
    if (payload is DeclaracionEntregaModel) {
      await _mostrarDeclaracion(payload);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(actividad.titulo,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(actividad.detalle),
                const SizedBox(height: 6),
                Text(DateFormat('dd/MM/yyyy · HH:mm')
                    .format(actividad.fecha.toLocal())),
                if (payload is RegistroOrdenoModel) ...[
                  const SizedBox(height: 16),
                  if (payload.libres == payload.litros)
                    FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          corregirLitros(context, payload);
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar litros'))
                  else
                    const Text('Este ordeño ya tiene leche asignada.')
                ],
              ]),
        ),
      ),
    );
  }

  Future<void> _mostrarDeclaracion(DeclaracionEntregaModel declaracion) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    declaracion.recepcionId != null
                        ? 'Entrega recibida'
                        : declaracion.estaVigente
                            ? 'Entrega declarada'
                            : 'Declaración anulada',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                    '${declaracion.litros.toStringAsFixed(1)} L · ${DateFormat('dd/MM/yyyy · HH:mm').format(declaracion.fechaHoraUtc.toLocal())}'),
                if (declaracion.compradorNombre?.isNotEmpty == true)
                  Text('Comprador: ${declaracion.compradorNombre}'),
                if (declaracion.precioPactadoBs != null)
                  Text(
                      'Precio anotado: Bs ${declaracion.precioPactadoBs!.toStringAsFixed(2)}/L · no es un cobro'),
                const SizedBox(height: 8),
                if (declaracion.pendiente)
                  const Text(
                      'Es un registro del productor y no confirma recepción del centro.'),
                FotoLocal('declaracion:${declaracion.id}', 'Entrega'),
                if (declaracion.pendiente) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('editar_declaracion_button'),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _editarDeclaracion(declaracion);
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar declaración'),
                  ),
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    key: const Key('anular_declaracion_button'),
                    onPressed: () async {
                      final confirmar = await showDialog<bool>(
                        context: sheetContext,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('¿Anular esta declaración?'),
                          content: const Text(
                              'Se conservará en Actividad como anulada y dejará de reservar litros del ordeño asociado.'),
                          actions: [
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Volver')),
                            FilledButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Anular')),
                          ],
                        ),
                      );
                      if (confirmar != true || !sheetContext.mounted) return;
                      sheetContext.read<GestionGanaderaBloc>().add(
                            AnularDeclaracionEntregaEvent(
                              declaracionId: declaracion.id,
                              productorId: declaracion.productorId,
                            ),
                          );
                      Navigator.pop(sheetContext);
                    },
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Anular declaración'),
                  ),
                ],
              ]),
        ),
      ),
    );
  }

  Future<void> _editarDeclaracion(DeclaracionEntregaModel declaracion) async {
    final id = await Navigator.of(context).push<String?>(
      MaterialPageRoute<String?>(
        builder: (_) => DeclararEntregaScreen(
          productorId: declaracion.productorId,
          declaracionInicial: declaracion,
        ),
      ),
    );
    if (!mounted || id == null) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<AcopioBloc, AcopioState>(
        builder: (context, acopio) =>
            BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
          builder: (context, ganaderia) {
            final rows = _crearActividades(acopio, ganaderia);
            final query = _busqueda.text.trim().toLowerCase();
            final matches = rows.where((row) {
              final matchFilter = switch (_filtro) {
                'Producción' => row.tipo == _TipoActividad.produccion,
                'Entregas' => row.tipo == _TipoActividad.entrega,
                'Gastos y cobros' => row.tipo == _TipoActividad.gasto ||
                    row.tipo == _TipoActividad.cobro,
                _ => true,
              };
              final matchQuery = query.isEmpty ||
                  '${row.titulo} ${row.detalle}'.toLowerCase().contains(query);
              final local = row.fecha.toLocal();
              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);
              final rowDay = DateTime(local.year, local.month, local.day);
              final matchPeriod = switch (_periodo) {
                'Hoy' => rowDay == today,
                '7 días' =>
                  !rowDay.isBefore(today.subtract(const Duration(days: 6))),
                _ => true,
              };
              return matchFilter && matchQuery && matchPeriod;
            }).toList();

            return ListView(
              key: const Key('activity_timeline'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Text(
                    widget.productorId == null
                        ? 'Configura la finca para ver tus registros.'
                        : 'Producción, entregas y movimientos guardados en esta finca.',
                    style: TextStyle(
                        color: context.tono(LactoColors.textoSecundario))),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('activity_search_field'),
                  controller: _busqueda,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Buscar productor, comprador o recibo',
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final filtro in const [
                      'Todo',
                      'Producción',
                      'Entregas',
                      'Gastos y cobros'
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: ChoiceChip(
                          label: Text(filtro),
                          selected: _filtro == filtro,
                          onSelected: (_) => setState(() => _filtro = filtro),
                        ),
                      ),
                  ]),
                ),
                const SizedBox(height: 4),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final periodo in const ['Hoy', '7 días', 'Todo'])
                      Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: ChoiceChip(
                          label: Text(periodo),
                          selected: _periodo == periodo,
                          onSelected: (_) => setState(() => _periodo = periodo),
                        ),
                      ),
                  ]),
                ),
                const SizedBox(height: 8),
                if (ganaderia.cargando && rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (matches.isEmpty)
                  _ActividadVacia(
                    texto: widget.productorId == null
                        ? 'Aún falta identificar esta finca.'
                        : query.isNotEmpty ||
                                _filtro != 'Todo' ||
                                _periodo != 'Todo'
                            ? 'No hay actividades que coincidan con tu búsqueda.'
                            : 'Aún no registraste leche hoy.',
                    onRegistrar: widget.productorId == null
                        ? null
                        : widget.onRegistrarOrdeno,
                    onDeclarar: widget.productorId == null
                        ? null
                        : widget.onDeclararEntrega,
                  )
                else
                  for (final actividad in matches)
                    _ActividadTile(
                      actividad: actividad,
                      onTap: () => _abrirActividad(actividad),
                    ),
              ],
            );
          },
        ),
      );
}

class _Actividad {
  const _Actividad({
    required this.id,
    required this.fecha,
    required this.tipo,
    required this.titulo,
    required this.detalle,
    required this.icono,
    required this.payload,
  });

  final String id;
  final DateTime fecha;
  final _TipoActividad tipo;
  final String titulo;
  final String detalle;
  final IconData icono;
  final Object payload;
}

class _ActividadTile extends StatelessWidget {
  const _ActividadTile({required this.actividad, required this.onTap});

  final _Actividad actividad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          key: ValueKey(actividad.id),
          minLeadingWidth: 48,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.tono(LactoColors.azulTintaSuave),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(actividad.icono,
                color: context.tono(LactoColors.verdeProfundo)),
          ),
          title: Text(actividad.titulo,
              maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(actividad.detalle,
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text(DateFormat('dd/MM · HH:mm').format(actividad.fecha.toLocal()),
                style: const TextStyle(fontSize: 11)),
          ]),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}

class _ActividadVacia extends StatelessWidget {
  const _ActividadVacia({
    required this.texto,
    required this.onRegistrar,
    required this.onDeclarar,
  });

  final String texto;
  final VoidCallback? onRegistrar;
  final VoidCallback? onDeclarar;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: LactoDecor.card(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.event_note_outlined,
              size: 26, color: context.tono(LactoColors.verdeProfundo)),
          const SizedBox(height: 8),
          Text(texto, style: const TextStyle(fontWeight: FontWeight.w700)),
          if (onRegistrar != null) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              OutlinedButton.icon(
                onPressed: onRegistrar,
                icon: const Icon(Icons.water_drop_outlined),
                label: const Text('Anotar ordeño'),
              ),
              OutlinedButton.icon(
                onPressed: onDeclarar,
                icon: const Icon(Icons.local_shipping_outlined),
                label: const Text('Declarar entrega'),
              ),
            ]),
          ],
        ]),
      );
}
