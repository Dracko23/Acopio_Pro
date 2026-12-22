import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/borrador_campo.dart';
import '../../../data/services/captura_campo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/lote_generator.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../../domain/models/estado_operativo.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';

/// Pantallas 4 y 6 (RF03 y RF07): Formulario declarativo para crear o editar una
/// entrega de leche y su control de calidad inicial.
class EntregaFormScreen extends StatefulWidget {
  const EntregaFormScreen({
    super.key,
    this.entregaEditar,
    this.productorInicialId,
    this.litrosIniciales,
    this.origenOrdenoId,
  });

  final EntregaConCalidad? entregaEditar;
  final String? productorInicialId;
  final double? litrosIniciales;
  final String? origenOrdenoId;

  bool get esEdicion => entregaEditar != null;

  @override
  State<EntregaFormScreen> createState() => _EntregaFormScreenState();
}

class _EntregaFormScreenState extends State<EntregaFormScreen>
    with BorradorCampo<EntregaFormScreen> {
  void recuperarRecepcion() {
    if (widget.esEdicion ||
        _productorId == null ||
        _jornadaId == null ||
        _origenOrdenoId != null ||
        _declaracionId != null) {
      return;
    }
    recuperar('recepcion:$_jornadaId:$_productorId', {
      if (widget.litrosIniciales == null) 'litros': _litrosCtrl,
      'temperatura': _tempCtrl,
      'densidad': _densidadCtrl,
      'motivo': _motivoCtrl,
      'notas': _obsCtrl
    });
  }

  void limpiarRecepcion() {
    separarBorrador();
    for (final c in [
      _litrosCtrl,
      _tempCtrl,
      _densidadCtrl,
      _motivoCtrl,
      _obsCtrl
    ]) {
      c.clear();
    }
    _declaracionId = null;
    _origenOrdenoId = null;
    _rechazo = 0;
    _estadoOperativo = EstadoOperativoEntrega.pendienteRevision;
    _alcoholAprobado = null;
  }

  final _formKey = GlobalKey<FormState>();
  final _loteCtrl = TextEditingController();
  final _litrosCtrl = TextEditingController();
  final _tempCtrl = TextEditingController();
  final _densidadCtrl = TextEditingController();
  final _motivoCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  String? _jornadaId;
  String? _productorId;
  String? _recolectorId;
  String? _origenOrdenoId;
  String? _declaracionId;
  double _rechazo = 0;
  void _cambiarProductor(String? id) {
    if (_productorId == id) return;
    setState(() {
      limpiarRecepcion();
      _productorId = id;
      recuperarRecepcion();
    });
  }

  String _tipoEnvase = LactoValidators.envasesPermitidos.first;
  EstadoOperativoEntrega _estadoOperativo =
      EstadoOperativoEntrega.pendienteRevision;
  bool? _alcoholAprobado;
  bool _esperandoGuardado = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AcopioBloc>().state;
    final editar = widget.entregaEditar;

    if (editar != null) {
      _jornadaId = editar.jornadaId;
      _productorId = editar.productorId;
      _recolectorId = editar.recolectorId;
      _origenOrdenoId = editar.origenOrdenoId;
      _loteCtrl.text = editar.codigoLoteTrazabilidad;
      _litrosCtrl.text = editar.cantidadLitros.toStringAsFixed(1);
      _tipoEnvase =
          LactoValidators.envasesPermitidos.contains(editar.tipoEnvase)
              ? editar.tipoEnvase
              : LactoValidators.envasesPermitidos.first;
      _estadoOperativo = editar.estadoOperativo;
      _alcoholAprobado = editar.controlCalidad.pruebaAlcoholAprobada;
      _tempCtrl.text =
          editar.controlCalidad.temperaturaCelsius.toStringAsFixed(1);
      _densidadCtrl.text = editar.controlCalidad.densidad.toStringAsFixed(3);
      _motivoCtrl.text = editar.controlCalidad.motivoRechazo ?? '';
      _obsCtrl.text = editar.observaciones;
    } else {
      _origenOrdenoId = widget.origenOrdenoId;
      _jornadaId = state.jornadaActiva?.id;
      _recolectorId = state.jornadaActiva?.recolectorId;
      if (widget.productorInicialId != null &&
          state.productores.any((p) => p.id == widget.productorInicialId)) {
        _productorId = widget.productorInicialId;
      } else if (state.productores.length == 1) {
        _productorId = state.productores.first.id;
      }
      if (state.recolectores.length == 1) {
        _recolectorId = state.recolectores.first.id;
      }
      _loteCtrl.text = _calcularSiguienteLote(state.entregas);
      if (widget.litrosIniciales != null) {
        _litrosCtrl.text = widget.litrosIniciales!.toStringAsFixed(1);
      }
      recuperarRecepcion();
    }
  }

  @override
  void dispose() {
    _loteCtrl.dispose();
    _litrosCtrl.dispose();
    _tempCtrl.dispose();
    _densidadCtrl.dispose();
    _motivoCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  String _calcularSiguienteLote(List<EntregaConCalidad> entregas) {
    final hoy = DateTime.now();
    final prefijo =
        'LR-TJ-${hoy.year.toString().padLeft(4, '0')}${hoy.month.toString().padLeft(2, '0')}${hoy.day.toString().padLeft(2, '0')}-';
    var maxCorr = 0;
    for (final e in entregas) {
      if (e.codigoLoteTrazabilidad.startsWith(prefijo)) {
        final sufijo = int.tryParse(
              e.codigoLoteTrazabilidad.substring(prefijo.length),
            ) ??
            0;
        if (sufijo > maxCorr) maxCorr = sufijo;
      }
    }
    return LoteGenerator.generarCodigoLote(
      fecha: hoy,
      correlativo: maxCorr + 1,
    );
  }

  double? _parseNumber(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  Future<void> _abrirNuevoProductorModal(AcopioState state) async {
    if (state.rutas.isEmpty) return;

    final nombreCtrl = TextEditingController();
    final comunidadCtrl = TextEditingController();
    final ciCtrl = TextEditingController();
    var rutaId = state.rutas.first.id;
    String? errorLocal;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setModalState) => AlertDialog(
          title: const Text('Nuevo productor'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo *',
                    hintText: 'Ej. Rosaura Gutiérrez',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: comunidadCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Comunidad *',
                    hintText: 'Ej. Erquis, Tolomosa...',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: rutaId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Ruta'),
                  items: state.rutas
                      .map(
                        (r) => DropdownMenuItem(
                          value: r.id,
                          child: Text(
                            r.nombreRuta,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => rutaId = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ciCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Documento (opcional)',
                  ),
                ),
                if (errorLocal != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorLocal!,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      color: context.tono(LactoColors.error),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nombreCtrl.text.trim().length < 3 ||
                    comunidadCtrl.text.trim().isEmpty) {
                  setModalState(() {
                    errorLocal = 'Completa el nombre y la comunidad.';
                  });
                  return;
                }
                Navigator.of(dialogCtx).pop(true);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (confirmado == true && mounted) {
      context.read<AcopioBloc>().add(
            CrearProductorRapidoEvent(
              rutaAcopioId: rutaId,
              nombreCompleto: nombreCtrl.text.trim(),
              comunidad: comunidadCtrl.text.trim(),
              documentoIdentidad: ciCtrl.text.trim(),
            ),
          );
    }

    nombreCtrl.dispose();
    comunidadCtrl.dispose();
    ciCtrl.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_jornadaId == null || _productorId == null || _recolectorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Elige la jornada, el productor y el recolector.'),
        backgroundColor: context.tono(LactoColors.error),
      ));
      return;
    }
    final litros = _parseNumber(_litrosCtrl.text)!;
    final temp = _parseNumber(_tempCtrl.text)!;
    final densidad = _parseNumber(_densidadCtrl.text)!;
    final alcoholAprobado = _alcoholAprobado;
    if (alcoholAprobado == null) return;

    final jornadas = context
        .read<AcopioBloc>()
        .state
        .jornadas
        .where((j) => j.id == _jornadaId)
        .toList();
    final jornada = jornadas.isEmpty ? null : jornadas.first;
    final resumen = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Revisar entrega'),
        content: Text(
          '${_litrosCtrl.text} L · ${_loteCtrl.text}\n'
          '${jornada?.rutaNombre ?? 'Jornada seleccionada'} · '
          '${jornada == null ? '' : DateFormat('dd/MM/yyyy').format(jornada.fechaJornada.toLocal())}\n'
          'Temperatura: ${temp.toStringAsFixed(1)} °C · Densidad: ${densidad.toStringAsFixed(3)} g/mL\n'
          'Prueba de alcohol: ${alcoholAprobado ? 'aprobada' : 'no aprobada'}\n'
          '${_estadoOperativo.etiqueta}${_rechazo > 0 ? " · ${litros - _rechazo} L aceptados, $_rechazo L rechazados" : ""}',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Volver a revisar')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Guardar entrega')),
        ],
      ),
    );
    if (resumen != true || !mounted) return;
    if (_esperandoGuardado) return;

    setState(() => _esperandoGuardado = true);
    final bloc = context.read<AcopioBloc>();
    final editar = widget.entregaEditar;
    if (editar != null) {
      bloc.add(ActualizarEntregaEvent(
        entregaId: editar.id,
        controlId: editar.controlCalidad.id,
        jornadaId: _jornadaId!,
        productorId: _productorId!,
        recolectorId: _recolectorId!,
        codigoLoteTrazabilidad: _loteCtrl.text.trim(),
        cantidadLitros: litros,
        tipoEnvase: _tipoEnvase,
        estadoOperativo: _estadoOperativo,
        observaciones: _obsCtrl.text.trim(),
        temperaturaCelsius: temp,
        pruebaAlcoholAprobada: alcoholAprobado,
        densidad: densidad,
        motivoRechazo:
            _motivoCtrl.text.trim().isEmpty ? null : _motivoCtrl.text.trim(),
      ));
    } else {
      bloc.add(CrearEntregaEvent(
        jornadaId: _jornadaId!,
        productorId: _productorId!,
        recolectorId: _recolectorId!,
        codigoLoteTrazabilidad: _loteCtrl.text.trim(),
        origenOrdenoId: _origenOrdenoId,
        declaracionId: _declaracionId,
        litrosRechazados: _rechazo,
        cantidadLitros: litros,
        tipoEnvase: _tipoEnvase,
        estadoOperativo: _estadoOperativo,
        observaciones: _obsCtrl.text.trim(),
        temperaturaCelsius: temp,
        pruebaAlcoholAprobada: alcoholAprobado,
        densidad: densidad,
        motivoRechazo:
            _motivoCtrl.text.trim().isEmpty ? null : _motivoCtrl.text.trim(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AcopioBloc, AcopioState>(
      listener: (context, state) {
        if (state.ultimoProductorCreadoId != null &&
            state.productores
                .any((p) => p.id == state.ultimoProductorCreadoId)) {
          _cambiarProductor(state.ultimoProductorCreadoId);
        }
        if (_esperandoGuardado && state.status == AcopioStatus.cargado) {
          _esperandoGuardado = false;
          if (mounted) {
            final matching = widget.entregaEditar != null
                ? state.entregas.where((e) => e.id == widget.entregaEditar!.id)
                : state.entregas.where(
                    (e) => e.codigoLoteTrazabilidad == _loteCtrl.text.trim());
            Navigator.of(context)
                .pop(matching.isEmpty ? null : matching.first.id);
          }
        } else if (_esperandoGuardado && state.status == AcopioStatus.error) {
          setState(() => _esperandoGuardado = false);
        }
      },
      builder: (context, state) {
        final jornadas = state.jornadas
            .where((j) =>
                j.id == _jornadaId ||
                (j.estadoJornada == 'ABIERTA' &&
                    DateUtils.isSameDay(
                        j.fechaJornada.toLocal(), DateTime.now())))
            .toList();
        final pendientes = context
            .watch<GestionGanaderaBloc>()
            .state
            .declaracionesEntrega
            .where((d) => d.pendiente && d.productorId == _productorId)
            .toList();
        final requiereMotivo = _rechazo > 0 ||
            _estadoOperativo == EstadoOperativoEntrega.rechazada;
        final guardando =
            state.status == AcopioStatus.guardando || _esperandoGuardado;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.esEdicion ? 'Editar entrega' : 'Nueva entrega de leche',
            ),
          ),
          body: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          aviso,
                          if (recuperado)
                            const Text(
                                'Vuelve a confirmar el resultado de calidad antes de recibir.'),
                          if (state.errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: LactoDecor.banner(
                                fondo: context.tono(LactoColors.errorSuave),
                                acento: context.tono(LactoColors.error),
                              ),
                              child: Text(state.errorMessage!,
                                  style: TextStyle(
                                      color: context.tono(LactoColors.error))),
                            ),
                            const SizedBox(height: 12),
                          ],
                          _FormSectionCard(
                            titulo: '1. Jornada, productor y lote',
                            icono: Icons.route_outlined,
                            child: Column(
                              children: [
                                DropdownButtonFormField<String>(
                                  key: const Key('form_jornada_dropdown'),
                                  initialValue: state.jornadas
                                          .any((j) => j.id == _jornadaId)
                                      ? _jornadaId
                                      : null,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Jornada y ruta de recolección',
                                  ),
                                  items: jornadas
                                      .map(
                                        (j) => DropdownMenuItem(
                                          value: j.id,
                                          child: Text(
                                            '${DateFormat('dd/MM').format(j.fechaJornada.toLocal())} · ${j.rutaNombre} (${j.turno})',
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) => setState(() {
                                    if (_jornadaId != v && !widget.esEdicion) {
                                      limpiarRecepcion();
                                      _jornadaId = v;
                                      recuperarRecepcion();
                                    } else {
                                      _jornadaId = v;
                                    }
                                    _recolectorId = jornadas
                                        .where((j) => j.id == v)
                                        .firstOrNull
                                        ?.recolectorId;
                                  }),
                                  validator: (v) => v == null
                                      ? 'Abre o elige la jornada de hoy'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                if (state.productores.length > 1)
                                  TextButton.icon(
                                      onPressed: () async {
                                        final id = await buscarEnLista(
                                            context, 'Nombre o comunidad', {
                                          for (final p in state.productores)
                                            p.id:
                                                '${p.nombreCompleto} · ${p.comunidad}'
                                        });
                                        if (mounted && id != null) {
                                          _cambiarProductor(id);
                                        }
                                      },
                                      icon: const Icon(Icons.person_search),
                                      label: const Text('Buscar productor')),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        key: const Key(
                                            'form_productor_dropdown'),
                                        initialValue: state.productores.any(
                                                (p) => p.id == _productorId)
                                            ? _productorId
                                            : null,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Productor',
                                        ),
                                        items: state.productores
                                            .map(
                                              (p) => DropdownMenuItem(
                                                value: p.id,
                                                child: Text(
                                                  '${p.nombreCompleto} (${p.comunidad})',
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (v) => _cambiarProductor(v),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      height: 50,
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            _abrirNuevoProductorModal(state),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.person_add_alt_1_outlined,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                if (state.recolectores.length > 1)
                                  DropdownButtonFormField<String>(
                                    key:
                                        ValueKey('form_recolector_$_jornadaId'),
                                    initialValue: state.recolectores
                                            .any((r) => r.id == _recolectorId)
                                        ? _recolectorId
                                        : null,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Recolector responsable',
                                    ),
                                    items: state.recolectores
                                        .map(
                                          (r) => DropdownMenuItem(
                                            value: r.id,
                                            child: Text(
                                              '${r.nombreCompleto} (${r.codigoVehiculoRuta})',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) =>
                                        setState(() => _recolectorId = v),
                                  ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  key: const Key('form_lote_field'),
                                  controller: _loteCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Código de lote',
                                    hintText: 'LR-TJ-20261209-005',
                                  ),
                                  validator: LactoValidators.validateCodigoLote,
                                ),
                                if (_origenOrdenoId != null) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: LactoDecor.banner(
                                      fondo: context
                                          .tono(LactoColors.azulTintaSuave),
                                      acento:
                                          context.tono(LactoColors.azulTinta),
                                    ),
                                    child: const Text(
                                      'Volumen sugerido desde un ordeño de esta finca. Confirma lo que recibiste; puedes corregir los litros.',
                                      style:
                                          TextStyle(fontSize: 12, height: 1.35),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          _FormSectionCard(
                            titulo: '2. Volumen y envase',
                            icono: Icons.local_drink_outlined,
                            child: Column(
                              key: ValueKey((_productorId, _jornadaId)),
                              children: [
                                if (widget.entregaEditar == null &&
                                    pendientes.isNotEmpty) ...[
                                  Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                          color: context
                                              .tono(LactoColors.maizSuave),
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      child: Row(children: [
                                        Icon(Icons.link_rounded,
                                            color: context
                                                .tono(LactoColors.maizTexto)),
                                        const SizedBox(width: 8),
                                        Expanded(
                                            child: Text(
                                                'Hay leche declarada. Elige la entrega que estás recibiendo.',
                                                style: TextStyle(
                                                    color: context.tono(
                                                        LactoColors
                                                            .maizTexto))))
                                      ])),
                                  const SizedBox(height: 12),
                                  DropdownButtonFormField<String>(
                                      key: ValueKey(_productorId),
                                      initialValue: pendientes.any(
                                              (d) => d.id == _declaracionId)
                                          ? _declaracionId
                                          : '',
                                      isExpanded: true,
                                      decoration: const InputDecoration(
                                          labelText: 'Entrega del productor'),
                                      items: [
                                        const DropdownMenuItem(
                                            value: '',
                                            child:
                                                Text('Sin declaración previa')),
                                        for (final d in pendientes)
                                          DropdownMenuItem(
                                              value: d.id,
                                              child: Text(
                                                  '${d.litros} L · ${DateFormat('dd/MM HH:mm').format(d.fechaHoraUtc.toLocal())} · ${d.compradorNombre ?? ''}',
                                                  overflow:
                                                      TextOverflow.ellipsis))
                                      ],
                                      onChanged: (id) => setState(() {
                                            final d = pendientes
                                                .where((e) => e.id == id)
                                                .firstOrNull;
                                            limpiarRecepcion();
                                            _declaracionId = d?.id;
                                            _origenOrdenoId = d?.origenOrdenoId;
                                            _litrosCtrl.text =
                                                d?.litros.toString() ?? '';
                                            if (d == null) recuperarRecepcion();
                                          })),
                                  const SizedBox(height: 12)
                                ],
                                TextFormField(
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  key: const Key('form_litros_field'),
                                  controller: _litrosCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Cantidad entregada (litros)',
                                    errorMaxLines: 5,
                                    hintText: 'Ej. 65.5',
                                    suffixText: 'L',
                                  ),
                                  validator: (v) {
                                    final medido = _parseNumber(v ?? '');
                                    final error =
                                        LactoValidators.validateLitros(medido);
                                    if (error != null) return error;
                                    final declarado = pendientes
                                        .where((d) => d.id == _declaracionId)
                                        .firstOrNull
                                        ?.litros;
                                    if (declarado != null &&
                                        medido != null &&
                                        (declarado - medido).abs() > 0.000001) {
                                      return 'Diferencia de ${(declarado - medido).abs().toStringAsFixed(2)} L. Revisa la declaración de $declarado L en Actividad.';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  key: const Key('form_envase_dropdown'),
                                  initialValue: _tipoEnvase,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Tipo de envase',
                                  ),
                                  items: LactoValidators.envasesPermitidos
                                      .map(
                                        (env) => DropdownMenuItem(
                                          value: env,
                                          child: Text(
                                            env,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _tipoEnvase = v);
                                    }
                                  },
                                  validator: LactoValidators.validateTipoEnvase,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          _FormSectionCard(
                            titulo: '3. Control de calidad y clasificación',
                            icono: Icons.science_outlined,
                            child: Column(
                              key: ValueKey(
                                  (_productorId, _jornadaId, _declaracionId)),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final apilar = constraints.maxWidth < 390 ||
                                        MediaQuery.textScalerOf(context)
                                                .scale(1) >
                                            1.15;
                                    final campoTemp = TextFormField(
                                      key: const Key('form_temp_field'),
                                      controller: _tempCtrl,
                                      keyboardType: const TextInputType
                                          .numberWithOptions(
                                        decimal: true,
                                      ),
                                      onChanged: (_) => setState(() {}),
                                      decoration: const InputDecoration(
                                        labelText: 'Temperatura (°C)',
                                        suffixText: '°C',
                                        errorMaxLines: 4,
                                      ),
                                      validator: (v) =>
                                          LactoValidators.validateTemperatura(
                                        _parseNumber(v ?? ''),
                                      ),
                                    );
                                    final campoDensidad = TextFormField(
                                      key: const Key('form_densidad_field'),
                                      controller: _densidadCtrl,
                                      keyboardType: const TextInputType
                                          .numberWithOptions(
                                        decimal: true,
                                      ),
                                      onChanged: (_) => setState(() {}),
                                      decoration: const InputDecoration(
                                        labelText: 'Densidad (g/mL)',
                                        suffixText: 'g/mL',
                                        errorMaxLines: 4,
                                      ),
                                      validator: (v) =>
                                          LactoValidators.validateDensidad(
                                        _parseNumber(v ?? ''),
                                      ),
                                    );
                                    if (apilar) {
                                      return Column(
                                        children: [
                                          campoTemp,
                                          const SizedBox(height: 12),
                                          campoDensidad,
                                        ],
                                      );
                                    }
                                    return Row(
                                      children: [
                                        Expanded(child: campoTemp),
                                        const SizedBox(width: 12),
                                        Expanded(child: campoDensidad),
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<bool>(
                                  key: const Key('form_alcohol_result'),
                                  initialValue: _alcoholAprobado,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Prueba de alcohol *',
                                    helperMaxLines: 3,
                                    errorMaxLines: 3,
                                    helperText:
                                        'Registra el resultado observado en la muestra.',
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                        value: true, child: Text('Aprobada')),
                                    DropdownMenuItem(
                                        value: false,
                                        child: Text('No aprobada')),
                                  ],
                                  onChanged: (value) =>
                                      setState(() => _alcoholAprobado = value),
                                  validator: (value) => value == null
                                      ? 'Registra el resultado de la prueba.'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<EstadoOperativoEntrega>(
                                  key: const Key(
                                      'form_estado_operativo_dropdown'),
                                  initialValue: _estadoOperativo,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: 'Calidad operativa *',
                                    helperMaxLines: 3,
                                    errorMaxLines: 3,
                                    helperText: _declaracionId == null
                                        ? 'Indica el resultado del control.'
                                        : 'Confirma si se acepta o se rechaza la entrega.',
                                  ),
                                  validator: (v) => _declaracionId != null &&
                                          v !=
                                              EstadoOperativoEntrega.aceptada &&
                                          v != EstadoOperativoEntrega.rechazada
                                      ? 'Elige Aceptada o Rechazada'
                                      : null,
                                  itemHeight: null,
                                  items: EstadoOperativoEntrega.values
                                      .map(
                                        (est) => DropdownMenuItem(
                                          value: est,
                                          child: Text(
                                            est.etiqueta,
                                            softWrap: true,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() {
                                        _estadoOperativo = v;
                                        _rechazo = 0;
                                      });
                                    }
                                  },
                                ),
                                if (widget.entregaEditar == null &&
                                    _estadoOperativo ==
                                        EstadoOperativoEntrega.aceptada) ...[
                                  const SizedBox(height: 12),
                                  TextFormField(
                                      key: const Key('rechazo_parcial'),
                                      decoration: const InputDecoration(
                                          labelText:
                                              'Litros rechazados (opcional)',
                                          suffixText: 'L',
                                          helperMaxLines: 3,
                                          errorMaxLines: 3,
                                          helperText:
                                              'Deja vacío si se acepta todo'),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      onChanged: (v) => setState(() =>
                                          _rechazo = v.trim().isEmpty
                                              ? 0
                                              : _parseNumber(v) ?? double.nan),
                                      validator: (_) => !_rechazo.isFinite ||
                                              _rechazo < 0 ||
                                              (_rechazo > 0 &&
                                                  _rechazo >=
                                                      (_parseNumber(_litrosCtrl
                                                              .text) ??
                                                          0))
                                          ? 'Indica un rechazo menor al total'
                                          : null),
                                ],
                                if (requiereMotivo) ...[
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    key: const Key('form_motivo_field'),
                                    controller: _motivoCtrl,
                                    maxLines: 2,
                                    decoration: const InputDecoration(
                                      labelText: 'Motivo del rechazo *',
                                      hintText:
                                          'Describe la causa verificada en campo...',
                                    ),
                                    validator: (value) => value == null ||
                                            value.trim().length < 5
                                        ? 'Describe la causa verificada (mínimo 5 caracteres).'
                                        : null,
                                  ),
                                ],
                                const SizedBox(height: 12),
                                TextFormField(
                                  key: const Key('form_obs_field'),
                                  controller: _obsCtrl,
                                  maxLines: 2,
                                  decoration: InputDecoration(
                                    suffixIcon: IconButton(
                                        tooltip: 'Dictar observación por voz',
                                        icon:
                                            const Icon(Icons.mic_none_rounded),
                                        onPressed: () async {
                                          try {
                                            final texto = await CapturaCampo
                                                .canal
                                                .invokeMethod<String>('dictar');
                                            if (mounted && texto != null) {
                                              _obsCtrl.text =
                                                  '${_obsCtrl.text} $texto'
                                                      .trim();
                                            }
                                          } on PlatformException catch (e) {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(SnackBar(
                                                      content: Text(e.message ??
                                                          'Dictado no disponible. En Android 10 requiere voz de Google / internet, o puedes escribir.'),
                                                      action: e.code ==
                                                              'permiso_bloqueado'
                                                          ? const SnackBarAction(
                                                              label:
                                                                  'Abrir ajustes',
                                                              onPressed:
                                                                  CapturaCampo
                                                                      .abrirAjustes)
                                                          : null));
                                            }
                                          } catch (_) {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(const SnackBar(
                                                      content: Text(
                                                          'Dictado no disponible. Puedes escribir la observación.')));
                                            }
                                          }
                                        }),
                                    labelText: 'Observaciones',
                                    hintText:
                                        'Opcional: notas sobre la entrega...',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              key: const Key('form_guardar_btn'),
                              onPressed: guardando ? null : _guardar,
                              icon: guardando
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.check_rounded),
                              label: Text(
                                widget.esEdicion
                                    ? 'Guardar cambios'
                                    : 'Revisar y guardar',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ))),
        );
      },
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.titulo,
    required this.icono,
    required this.child,
  });

  final String titulo;
  final IconData icono;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.tono(LactoColors.superficie),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.tono(LactoColors.borde)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono,
                    size: 19, color: context.tono(LactoColors.verdeProfundo)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    titulo,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: context.tono(LactoColors.textoPrincipal),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}
