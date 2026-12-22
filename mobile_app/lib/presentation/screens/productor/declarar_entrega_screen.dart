import '../../widgets/borrador_campo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/declaracion_entrega_model.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

class DeclararEntregaScreen extends StatefulWidget {
  const DeclararEntregaScreen({
    super.key,
    required this.productorId,
    this.ordenoIdInicial,
    this.litrosIniciales,
    this.autorizado,
    this.declaracionInicial,
  });

  final String productorId;
  final String? ordenoIdInicial;
  final double? litrosIniciales;
  final bool Function()? autorizado;
  final DeclaracionEntregaModel? declaracionInicial;

  @override
  State<DeclararEntregaScreen> createState() => _DeclararEntregaScreenState();
}

class _DeclararEntregaScreenState extends State<DeclararEntregaScreen>
    with BorradorCampo<DeclararEntregaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _litros = TextEditingController();
  final _comprador = TextEditingController();
  final _precio = TextEditingController();
  final _observaciones = TextEditingController();
  DateTime _fechaLocal = DateTime.now();
  String? _ordenoId;
  String? _error;
  Set<String> _idsAntesDeGuardar = {};
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<GestionGanaderaBloc>().state;
    final existing = widget.declaracionInicial;
    _ordenoId = existing?.origenOrdenoId ?? widget.ordenoIdInicial;
    if (existing != null) {
      _litros.text = existing.litros.toStringAsFixed(1);
      _comprador.text = existing.compradorNombre ?? '';
      _precio.text = existing.precioPactadoBs?.toStringAsFixed(2) ?? '';
      _observaciones.text = existing.observaciones;
      _fechaLocal = existing.fechaHoraUtc.toLocal();
    } else if (widget.litrosIniciales != null) {
      final orden = state.ordenos.where((o) => o.id == _ordenoId).firstOrNull;
      _litros.text = (orden?.libres ?? widget.litrosIniciales!).toString();
    }
    if (existing == null) {
      final previo = state.declaracionesEntrega
          .where((declaracion) =>
              declaracion.productorId == widget.productorId &&
              declaracion.estaVigente &&
              declaracion.compradorNombre?.trim().isNotEmpty == true)
          .firstOrNull;
      if (previo != null) _comprador.text = previo.compradorNombre!;
      if (widget.ordenoIdInicial == null && widget.litrosIniciales == null) {
        recuperar('declaracion/${widget.productorId}', {
          'litros': _litros,
          'precio': _precio,
          'comprador': _comprador,
          'nota': _observaciones
        });
      }
    }
  }

  @override
  Map<String, String> extras() =>
      {'fecha': _fechaLocal.toIso8601String(), 'origen': _ordenoId ?? ''};
  @override
  void aplicarExtras(Map<String, String> d) {
    _fechaLocal = DateTime.tryParse(d['fecha'] ?? '') ?? _fechaLocal;
    if (context.read<GestionGanaderaBloc>().state.ordenos.any(
        (o) => o.id == d['origen'] && o.productorId == widget.productorId)) {
      _ordenoId = d['origen'];
    }
  }

  @override
  void dispose() {
    _litros.dispose();
    _comprador.dispose();
    _precio.dispose();
    _observaciones.dispose();
    super.dispose();
  }

  double _numero(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.')) ?? double.nan;

  double _litrosDisponibles(
    GestionGanaderaState state,
    RegistroOrdenoModel ordeno,
  ) {
    return ordeno.libres +
        (widget.declaracionInicial?.origenOrdenoId == ordeno.id
            ? widget.declaracionInicial!.litros
            : 0);
  }

  Future<void> _elegirFechaHora() async {
    final ahora = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaLocal,
      firstDate: DateTime(2000),
      lastDate: DateTime(ahora.year + 2),
      helpText: 'Fecha de entrega',
    );
    if (fecha == null || !mounted) return;
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_fechaLocal),
      helpText: 'Hora de entrega',
    );
    if (hora == null || !mounted) return;
    setState(() {
      _fechaLocal = DateTime(
        fecha.year,
        fecha.month,
        fecha.day,
        hora.hour,
        hora.minute,
      );
    });
    anotar();
  }

  void _guardar(GestionGanaderaState state) {
    if (widget.autorizado?.call() == false) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reabre la finca antes de confirmar.')));
      return;
    }
    if (_guardando || !_formKey.currentState!.validate()) return;
    _idsAntesDeGuardar =
        state.declaracionesEntrega.map((declaracion) => declaracion.id).toSet();
    setState(() {
      _guardando = true;
      _error = null;
    });
    final existing = widget.declaracionInicial;
    if (existing != null) {
      context.read<GestionGanaderaBloc>().add(
            ActualizarDeclaracionEntregaEvent(
              declaracionId: existing.id,
              productorId: widget.productorId,
              fechaHoraUtc: _fechaLocal.toUtc(),
              litros: _numero(_litros.text),
              compradorNombre: _comprador.text.trim(),
              origenOrdenoId: _ordenoId,
              precioPactadoBs:
                  _precio.text.trim().isEmpty ? null : _numero(_precio.text),
              observaciones: _observaciones.text,
            ),
          );
      return;
    }
    context.read<GestionGanaderaBloc>().add(RegistrarDeclaracionEntregaEvent(
          productorId: widget.productorId,
          fechaHoraUtc: _fechaLocal.toUtc(),
          litros: _numero(_litros.text),
          compradorNombre: _comprador.text.trim(),
          origenOrdenoId: _ordenoId,
          precioPactadoBs:
              _precio.text.trim().isEmpty ? null : _numero(_precio.text),
          observaciones: _observaciones.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GestionGanaderaBloc, GestionGanaderaState>(
      listener: (context, state) {
        if (!_guardando) return;
        final existing = widget.declaracionInicial;
        if (existing != null &&
            state.mensajeExito?.startsWith('Declaración actualizada') == true) {
          Navigator.of(context).pop(existing.id);
          return;
        }
        final creada = state.declaracionesEntrega.where((declaracion) =>
            !_idsAntesDeGuardar.contains(declaracion.id) &&
            declaracion.productorId == widget.productorId);
        if (creada.isNotEmpty) {
          Navigator.of(context).pop(creada.first.id);
          return;
        }
        if (state.mensajeError != null) {
          setState(() {
            _error = state.mensajeError;
            _guardando = false;
          });
        }
      },
      builder: (context, state) {
        final ordenos = state.ordenosProductorActivo
            .where((ordeno) => ordeno.productorId == widget.productorId)
            .toList();
        final ordenoSeleccionado = _ordenoId == null
            ? null
            : ordenos.where((ordeno) => ordeno.id == _ordenoId).firstOrNull;
        final disponibles = ordenoSeleccionado == null
            ? null
            : _litrosDisponibles(state, ordenoSeleccionado);

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.declaracionInicial == null
                ? 'Declarar entrega propia'
                : 'Editar entrega declarada'),
          ),
          body: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.tono(LactoColors.verdeSuave),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: context.tono(LactoColors.borde)),
                          ),
                          child: const Text(
                            'El centro confirmará los litros recibidos. Esta declaración aún no genera un cobro.',
                            style: TextStyle(height: 1.4, fontSize: 13),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('declaracion_litros_field'),
                          controller: _litros,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Litros entregados *',
                            suffixText: 'L',
                          ),
                          validator: (value) {
                            final number = _numero(value ?? '');
                            if (!number.isFinite || number <= 0) {
                              return 'Ingresa litros mayores a cero.';
                            }
                            if (disponibles != null &&
                                number > disponibles + 0.000001) {
                              return 'Quedan ${disponibles.toStringAsFixed(1)} L de ese ordeño.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        aviso,
                        TextFormField(
                          key: const Key('declaracion_comprador_field'),
                          controller: _comprador,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            suffixIcon: IconButton(
                                tooltip: 'Buscar comprador reciente',
                                icon: const Icon(Icons.manage_search),
                                onPressed: () async {
                                  final opciones = <String, String>{
                                    for (final d in state.declaracionesEntrega)
                                      if (d.productorId == widget.productorId &&
                                          d.compradorNombre
                                                  ?.trim()
                                                  .isNotEmpty ==
                                              true)
                                        d.compradorNombre!: d.compradorNombre!
                                  };
                                  if (opciones.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'Escribe el nombre de tu primer comprador.')));
                                    return;
                                  }
                                  final elegido = await buscarEnLista(context,
                                      'Compradores recientes', opciones);
                                  if (mounted && elegido != null) {
                                    _comprador.text = elegido;
                                  }
                                }),
                            labelText: 'Comprador (opcional)',
                            hintText: 'Nombre de la persona o centro',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('declaracion_precio_field'),
                          controller: _precio,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Precio pactado (opcional)',
                            prefixText: 'Bs ',
                            suffixText: '/L',
                            helperText: 'Vacío si todavía no lo conoces.',
                          ),
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) return null;
                            final number = _numero(value!);
                            if (!number.isFinite || number <= 0) {
                              return 'Ingresa un precio mayor a Bs 0 o déjalo vacío.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const Key('declaracion_fecha_button'),
                          onPressed: _guardando ? null : _elegirFechaHora,
                          icon: const Icon(Icons.schedule_outlined),
                          label: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              DateFormat('dd/MM/yyyy · HH:mm')
                                  .format(_fechaLocal),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String?>(
                          key: const Key('declaracion_ordeno_dropdown'),
                          initialValue: _ordenoId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Vincular con un ordeño (opcional)',
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('No asociar'),
                            ),
                            for (final ordeno in ordenos)
                              DropdownMenuItem<String?>(
                                value: ordeno.id,
                                child: Text(
                                  '${ordeno.turno.etiqueta} · ${DateFormat('d/M').format(ordeno.fechaUtc.toLocal())} · ${_litrosDisponibles(state, ordeno).toStringAsFixed(1)} L disponibles',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: _guardando
                              ? null
                              : (value) {
                                  setState(() => _ordenoId = value);
                                  anotar();
                                },
                        ),
                        if (disponibles != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Disponibles de este ordeño: ${disponibles.toStringAsFixed(1)} L',
                            style: TextStyle(
                                fontSize: 12,
                                color:
                                    context.tono(LactoColors.textoSecundario)),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('declaracion_observaciones_field'),
                          controller: _observaciones,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Nota (opcional)',
                            hintText: 'Condición o referencia para recordar',
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          Text(_error!,
                              style: TextStyle(
                                  color: context.tono(LactoColors.rojoAlerta))),
                        ],
                        const SizedBox(height: 100),
                      ],
                    ),
                  ))),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              height: 52,
              child: FilledButton.icon(
                key: const Key('guardar_declaracion_button'),
                onPressed: _guardando ? null : () => _guardar(state),
                icon: _guardando
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _guardando
                      ? 'Guardando…'
                      : widget.declaracionInicial == null
                          ? 'Guardar declaración'
                          : 'Guardar cambios',
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
