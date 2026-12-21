import '../../widgets/captura_campo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';
import '../acopio/entrega_form_screen.dart';
import '../acopio/entrega_detail_screen.dart';

/// Perfil 2 (Tab 1): Operación rápida en ruta con una mano para el Acopiador.
class AcopiadorRutaScreen extends StatelessWidget {
  const AcopiadorRutaScreen({super.key, this.productorIdRestringido});

  /// Si está definido (rol Productor), solo muestra la parada de esa finca.
  final String? productorIdRestringido;

  Future<void> _abrirJornada(BuildContext context, AcopioState state) async {
    if (state.rutas.isEmpty || state.recolectores.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Falta configurar una ruta y una persona responsable.'),
      ));
      return;
    }
    final resultado = await showDialog<_JornadaFormResult>(
      context: context,
      builder: (_) => _JornadaFormDialog(state: state),
    );
    if (resultado == null || !context.mounted) return;
    context.read<AcopioBloc>().add(CrearJornadaEvent(
          rutaAcopioId: resultado.rutaId,
          recolectorId: resultado.recolectorId,
          fechaJornada: DateTime.now(),
          turno: resultado.turno,
        ));
  }

  bool _esHoy(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  Future<void> _abrirRecepcionRapida(
    BuildContext context,
    ProductorModel productor,
  ) async {
    final entregaId = await Navigator.of(context).push<String?>(
      MaterialPageRoute<String?>(
        builder: (_) => EntregaFormScreen(productorInicialId: productor.id),
      ),
    );
    if (!context.mounted || entregaId == null) return;
    context.read<GestionGanaderaBloc>().add(const CargarGestionGanaderaEvent());
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EntregaDetailScreen(entregaId: entregaId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AcopioBloc, AcopioState>(
      builder: (context, aState) {
        return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
          builder: (context, gState) {
            final productores = productorIdRestringido == null
                ? aState.productores
                : aState.productores
                    .where((p) => p.id == productorIdRestringido)
                    .toList();
            final visitados =
                productores.where((p) => gState.yaVisitoProductorHoy(p.id));
            final hoy = aState.entregas.where((e) =>
                _esHoy(e.fechaHoraEntrega) &&
                (productorIdRestringido == null ||
                    e.productorId == productorIdRestringido));
            final jornadasHoy = aState.jornadas
                .where((j) =>
                    j.estadoJornada == 'ABIERTA' && _esHoy(j.fechaJornada))
                .toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                        color: LactoColors.azulTinta,
                        borderRadius: BorderRadius.circular(18)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(children: [
                            Icon(Icons.route_rounded, color: LactoColors.maiz),
                            SizedBox(width: 8),
                            Expanded(
                                child: Text('Ruta de hoy',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        fontSize: 18)))
                          ]),
                          const SizedBox(height: 12),
                          Text(
                              'Paradas completadas · ${visitados.length} de ${productores.length}',
                              style: const TextStyle(color: Colors.white)),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                              value: productores.isEmpty
                                  ? 0
                                  : visitados.length / productores.length,
                              color: LactoColors.verdeFuncional,
                              backgroundColor: Colors.white24,
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(6)),
                          const SizedBox(height: 16),
                          Wrap(spacing: 16, runSpacing: 6, children: [
                            for (final (nombre, valor) in [
                              (
                                'Recibidos',
                                hoy.fold<double>(
                                    0, (s, e) => s + e.cantidadLitros)
                              ),
                              (
                                'Aceptados',
                                hoy.fold<double>(
                                    0, (s, e) => s + e.litrosAceptados)
                              ),
                              (
                                'Rechazados',
                                hoy.fold<double>(
                                    0, (s, e) => s + e.rechazoTotal)
                              )
                            ])
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(nombre,
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13)),
                                    Text('${valor.toStringAsFixed(1)} L',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 17,
                                            color: Colors.white))
                                  ])
                          ])
                        ])),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: LactoDecor.card(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Expanded(
                            child: Text('Jornadas de hoy',
                                style: TextStyle(fontWeight: FontWeight.w800))),
                        TextButton.icon(
                          key: const Key('crear_jornada_button'),
                          onPressed: aState.rutas.isEmpty ||
                                  aState.recolectores.isEmpty
                              ? null
                              : () => _abrirJornada(context, aState),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Nueva jornada'),
                        ),
                      ]),
                      if (jornadasHoy.isEmpty)
                        Text(
                            'No hay una jornada abierta para hoy. Crea una para recibir entregas.',
                            style: TextStyle(
                                fontSize: 12,
                                color: context.tono(LactoColors.grisNeutro)))
                      else
                        for (final jornada in jornadasHoy)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(children: [
                              Icon(Icons.route_outlined,
                                  size: 17,
                                  color: context.tono(LactoColors.azulTinta)),
                              const SizedBox(width: 7),
                              Expanded(
                                  child: Text(
                                      '${jornada.rutaNombre} · ${jornada.turno} · ${jornada.recolectorNombre}',
                                      style: const TextStyle(fontSize: 12))),
                              Icon(Icons.circle,
                                  size: 8,
                                  color:
                                      context.tono(LactoColors.verdeFuncional)),
                              const SizedBox(width: 5),
                              Text('Abierta',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: context
                                          .tono(LactoColors.verdeFuncional))),
                            ]),
                          ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final prod in productores) ...[
                  _buildParadaCard(context, prod, gState),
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
    GestionGanaderaState gState,
  ) {
    final visitado = gState.yaVisitoProductorHoy(prod.id);
    final pendientes = gState.declaracionesEntrega
        .where((d) => d.productorId == prod.id && d.pendiente);
    final llegada = gState.visitasRutaHoy
        .where((v) => v.productorId == prod.id)
        .firstOrNull;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(
        context,
        borderColor: visitado
            ? context.tono(LactoColors.verdeFuncional).withValues(alpha: 0.45)
            : context.tono(LactoColors.borde),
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
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.tono(LactoColors.textoPrincipal),
                      ),
                    ),
                    Text(
                      '${prod.comunidad} · ${prod.rutaNombre}',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        color: context.tono(LactoColors.grisNeutro),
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
                    color: context.tono(LactoColors.verdeSuave),
                    borderRadius: BorderRadius.circular(LactoRadius.pill),
                  ),
                  child: Text(
                    'Visitado',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.tono(LactoColors.verdeFuncional),
                    ),
                  ),
                ),
            ],
          ),
          if (pendientes.isNotEmpty)
            Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: context.tono(LactoColors.maizSuave),
                    borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  Icon(Icons.pending_actions_outlined,
                      color: context.tono(LactoColors.maizTexto)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(
                          '${pendientes.fold<double>(0, (n, d) => n + d.litros).toStringAsFixed(1)} L declarados por confirmar',
                          style: TextStyle(
                              color: context.tono(LactoColors.maizTexto),
                              fontWeight: FontWeight.w700)))
                ])),
          if (llegada != null) Text(llegada.notas),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: visitado
                      ? null
                      : () async {
                          final gps = await capturar<String>(context, 'gps');
                          if (gps == null || !context.mounted) return;
                          context.read<GestionGanaderaBloc>().add(
                              RegistrarLlegadaRutaEvent(
                                  productorId: prod.id,
                                  notas: 'Llegada a ${prod.comunidad} $gps'));
                        },
                  icon: Icon(
                    visitado
                        ? Icons.check_circle_outline
                        : Icons.place_outlined,
                    size: 18,
                  ),
                  label: Text(visitado ? 'Llegada anotada' : 'Marcar llegada'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  key: Key('btn_recibir_leche_${prod.codigoProductor}'),
                  onPressed: () => _abrirRecepcionRapida(context, prod),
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

class _JornadaFormResult {
  const _JornadaFormResult({
    required this.rutaId,
    required this.recolectorId,
    required this.turno,
  });

  final String rutaId;
  final String recolectorId;
  final String turno;
}

class _JornadaFormDialog extends StatefulWidget {
  const _JornadaFormDialog({required this.state});

  final AcopioState state;

  @override
  State<_JornadaFormDialog> createState() => _JornadaFormDialogState();
}

class _JornadaFormDialogState extends State<_JornadaFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _rutaId;
  String? _recolectorId;
  String _turno = DateTime.now().hour < 12 ? 'Mañana' : 'Tarde';

  @override
  void initState() {
    super.initState();
    if (widget.state.rutas.length == 1) _rutaId = widget.state.rutas.single.id;
    if (widget.state.recolectores.length == 1) {
      _recolectorId = widget.state.recolectores.single.id;
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Abrir jornada de hoy'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Fecha: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}'),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('jornada_route_dropdown'),
                initialValue: _rutaId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Ruta *'),
                items: widget.state.rutas
                    .map((r) => DropdownMenuItem(
                        value: r.id, child: Text(r.nombreRuta)))
                    .toList(),
                onChanged: (value) => setState(() => _rutaId = value),
                validator: (value) =>
                    value == null ? 'Selecciona una ruta.' : null,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                key: const Key('jornada_collector_dropdown'),
                initialValue: _recolectorId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Responsable *'),
                items: widget.state.recolectores
                    .map((r) => DropdownMenuItem(
                        value: r.id, child: Text(r.nombreCompleto)))
                    .toList(),
                onChanged: (value) => setState(() => _recolectorId = value),
                validator: (value) =>
                    value == null ? 'Selecciona una persona.' : null,
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'Mañana', label: Text('Mañana')),
                  ButtonSegment(value: 'Tarde', label: Text('Tarde')),
                ],
                selected: {_turno},
                onSelectionChanged: (value) =>
                    setState(() => _turno = value.first),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          FilledButton(
            key: const Key('confirmar_jornada_button'),
            onPressed: () {
              if (!_formKey.currentState!.validate()) return;
              Navigator.pop(
                  context,
                  _JornadaFormResult(
                    rutaId: _rutaId!,
                    recolectorId: _recolectorId!,
                    turno: _turno,
                  ));
            },
            child: const Text('Abrir jornada'),
          ),
        ],
      );
}
