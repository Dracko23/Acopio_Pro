import 'package:flutter/material.dart';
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
import '../../widgets/active_quality_check_dialog.dart';

/// Pantallas 4 y 6 (RF03 y RF07): Formulario declarativo para crear o editar una
/// entrega de leche y su control de calidad inicial.
class EntregaFormScreen extends StatefulWidget {
  const EntregaFormScreen({
    super.key,
    this.entregaEditar,
  });

  final EntregaConCalidad? entregaEditar;

  bool get esEdicion => entregaEditar != null;

  @override
  State<EntregaFormScreen> createState() => _EntregaFormScreenState();
}

class _EntregaFormScreenState extends State<EntregaFormScreen> {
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
  String _tipoEnvase = LactoValidators.envasesPermitidos.first;
  EstadoOperativoEntrega _estadoOperativo = EstadoOperativoEntrega.aceptada;
  bool _estadoEditadoManualmente = false;
  bool _alcoholAprobado = true;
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
      _loteCtrl.text = editar.codigoLoteTrazabilidad;
      _litrosCtrl.text = editar.cantidadLitros.toStringAsFixed(1);
      _tipoEnvase = LactoValidators.envasesPermitidos.contains(editar.tipoEnvase)
          ? editar.tipoEnvase
          : LactoValidators.envasesPermitidos.first;
      _estadoOperativo = editar.estadoOperativo;
      _estadoEditadoManualmente = true;
      _tempCtrl.text =
          editar.controlCalidad.temperaturaCelsius.toStringAsFixed(1);
      _alcoholAprobado = editar.controlCalidad.pruebaAlcoholAprobada;
      _densidadCtrl.text = editar.controlCalidad.densidad.toStringAsFixed(3);
      _motivoCtrl.text = editar.controlCalidad.motivoRechazo ?? '';
      _obsCtrl.text = editar.observaciones;
    } else {
      _jornadaId = state.jornadaActiva?.id;
      if (state.productores.isNotEmpty) {
        _productorId = state.productores.first.id;
      }
      if (state.recolectores.isNotEmpty) {
        _recolectorId = state.recolectores.first.id;
      }
      _loteCtrl.text = _calcularSiguienteLote(state.entregas);
      _tempCtrl.text = '4.2';
      _densidadCtrl.text = '1.031';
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

  void _recalcularEstadoSiAplica() {
    final temp = _parseNumber(_tempCtrl.text);
    final dens = _parseNumber(_densidadCtrl.text) ?? 1.030;
    if (temp == null) return;
    if (LactoValidators.requiereRechazoObligatorio(
      temperaturaC: temp,
      pruebaAlcoholAprobada: _alcoholAprobado,
    )) {
      _estadoOperativo = EstadoOperativoEntrega.rechazada;
    } else if (!_estadoEditadoManualmente) {
      _estadoOperativo = LactoValidators.clasificarEstadoOperativo(
        temperaturaC: temp,
        pruebaAlcoholAprobada: _alcoholAprobado,
        densidad: dens,
      );
    }
  }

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
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      color: LactoColors.error,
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona jornada, productor y recolector.'),
          backgroundColor: LactoColors.error,
        ),
      );
      return;
    }

    final litros = _parseNumber(_litrosCtrl.text)!;
    final temp = _parseNumber(_tempCtrl.text)!;
    final densidad = _parseNumber(_densidadCtrl.text)!;

    if (LactoValidators.requiereConfirmacionActiva(
      temperaturaC: temp,
      pruebaAlcoholAprobada: _alcoholAprobado,
    )) {
      final aprobado = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ActiveQualityCheckDialog(
          temperaturaCelsius: temp,
          pruebaAlcoholAprobada: _alcoholAprobado,
        ),
      );
      if (aprobado != true || !mounted) return;
    }

    setState(() => _esperandoGuardado = true);
    final bloc = context.read<AcopioBloc>();
    final editar = widget.entregaEditar;

    if (editar != null) {
      bloc.add(
        ActualizarEntregaEvent(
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
          pruebaAlcoholAprobada: _alcoholAprobado,
          densidad: densidad,
          motivoRechazo: _motivoCtrl.text.trim().isEmpty
              ? null
              : _motivoCtrl.text.trim(),
        ),
      );
    } else {
      bloc.add(
        CrearEntregaEvent(
          jornadaId: _jornadaId!,
          productorId: _productorId!,
          recolectorId: _recolectorId!,
          codigoLoteTrazabilidad: _loteCtrl.text.trim(),
          cantidadLitros: litros,
          tipoEnvase: _tipoEnvase,
          estadoOperativo: _estadoOperativo,
          observaciones: _obsCtrl.text.trim(),
          temperaturaCelsius: temp,
          pruebaAlcoholAprobada: _alcoholAprobado,
          densidad: densidad,
          motivoRechazo: _motivoCtrl.text.trim().isEmpty
              ? null
              : _motivoCtrl.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AcopioBloc, AcopioState>(
      listener: (context, state) {
        if (state.ultimoProductorCreadoId != null &&
            state.productores
                .any((p) => p.id == state.ultimoProductorCreadoId)) {
          setState(() => _productorId = state.ultimoProductorCreadoId);
        }
        if (_esperandoGuardado && state.status == AcopioStatus.cargado) {
          _esperandoGuardado = false;
          if (mounted) Navigator.of(context).pop(true);
        } else if (_esperandoGuardado && state.status == AcopioStatus.error) {
          setState(() => _esperandoGuardado = false);
        }
      },
      builder: (context, state) {
        final tempVal = _parseNumber(_tempCtrl.text);
        final nivelFrio = tempVal != null
            ? LactoValidators.evaluarCadenaFrio(tempVal)
            : null;
        final requiereRechazo = (tempVal != null &&
                LactoValidators.requiereRechazoObligatorio(
                  temperaturaC: tempVal,
                  pruebaAlcoholAprobada: _alcoholAprobado,
                )) ||
            _estadoOperativo == EstadoOperativoEntrega.rechazada;
        final guardando = state.status == AcopioStatus.guardando;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.esEdicion ? 'Editar entrega' : 'Nueva entrega de leche',
            ),
          ),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                          items: state.jornadas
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
                          onChanged: (v) => setState(() => _jornadaId = v),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                key: const Key('form_productor_dropdown'),
                                initialValue: state.productores
                                        .any((p) => p.id == _productorId)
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
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _productorId = v),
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
                        DropdownButtonFormField<String>(
                          key: const Key('form_recolector_dropdown'),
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
                          onChanged: (v) => setState(() => _recolectorId = v),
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _FormSectionCard(
                    titulo: '2. Volumen y envase',
                    icono: Icons.local_drink_outlined,
                    child: Column(
                      children: [
                        TextFormField(
                          key: const Key('form_litros_field'),
                          controller: _litrosCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Cantidad entregada (litros)',
                            hintText: 'Ej. 65.5',
                            suffixText: 'L',
                          ),
                          validator: (v) => LactoValidators.validateLitros(
                            _parseNumber(v ?? ''),
                          ),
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
                            if (v != null) setState(() => _tipoEnvase = v);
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                key: const Key('form_temp_field'),
                                controller: _tempCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                onChanged: (_) => setState(
                                  _recalcularEstadoSiAplica,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Temperatura',
                                  suffixText: '°C',
                                ),
                                validator: (v) =>
                                    LactoValidators.validateTemperatura(
                                  _parseNumber(v ?? ''),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                key: const Key('form_densidad_field'),
                                controller: _densidadCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                onChanged: (_) => setState(
                                  _recalcularEstadoSiAplica,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Densidad',
                                  suffixText: 'g/mL',
                                ),
                                validator: (v) =>
                                    LactoValidators.validateDensidad(
                                  _parseNumber(v ?? ''),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (nivelFrio != null) ...[
                          const SizedBox(height: 10),
                          _ColdChainBanner(nivel: nivelFrio),
                        ],
                        const SizedBox(height: 8),
                        SwitchListTile(
                          key: const Key('form_alcohol_switch'),
                          contentPadding: EdgeInsets.zero,
                          value: _alcoholAprobado,
                          activeThumbColor: LactoColors.verdePrincipal,
                          title: const Text(
                            'Prueba de alcohol aprobada',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: LactoColors.textoPrincipal,
                            ),
                          ),
                          subtitle: Text(
                            _alcoholAprobado
                                ? 'Sin coagulación'
                                : 'Coaguló: corresponde rechazar la entrega',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              color: _alcoholAprobado
                                  ? LactoColors.textoSecundario
                                  : LactoColors.error,
                            ),
                          ),
                          onChanged: (v) => setState(() {
                            _alcoholAprobado = v;
                            _recalcularEstadoSiAplica();
                          }),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<EstadoOperativoEntrega>(
                          key: const Key('form_estado_operativo_dropdown'),
                          initialValue: _estadoOperativo,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Clasificación operativa de la leche',
                            helperText:
                                'Independiente del estadoSync (siempre PENDIENTE en local)',
                          ),
                          items: EstadoOperativoEntrega.values
                              .map(
                                (est) => DropdownMenuItem(
                                  value: est,
                                  child: Text(est.etiqueta),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() {
                                _estadoOperativo = v;
                                _estadoEditadoManualmente = true;
                              });
                            }
                          },
                        ),
                        if (requiereRechazo) ...[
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
                            validator: (v) =>
                                LactoValidators.validateMotivoRechazo(
                              temperaturaC: tempVal ?? 0,
                              pruebaAlcoholAprobada: _alcoholAprobado,
                              motivo: v,
                              estadoOperativo: _estadoOperativo,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('form_obs_field'),
                          controller: _obsCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Observaciones (opcional)',
                            hintText: 'Notas sobre la entrega o recipiente...',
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
                            : 'Guardar entrega en SQLite',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
      color: LactoColors.superficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: LactoColors.borde),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, size: 19, color: LactoColors.verdeProfundo),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: LactoColors.textoPrincipal,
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

class _ColdChainBanner extends StatelessWidget {
  const _ColdChainBanner({required this.nivel});

  final NivelCadenaFrio nivel;

  @override
  Widget build(BuildContext context) {
    final (fondo, color, icono) = switch (nivel) {
      NivelCadenaFrio.optimo || NivelCadenaFrio.aceptable => (
          LactoColors.verdeSuave,
          LactoColors.verdeProfundo,
          Icons.check_circle_outline,
        ),
      NivelCadenaFrio.precaucion || NivelCadenaFrio.alerta => (
          LactoColors.advertenciaSuave,
          const Color(0xFF8C5A08),
          Icons.warning_amber_rounded,
        ),
      NivelCadenaFrio.rechazoCritico => (
          LactoColors.errorSuave,
          LactoColors.error,
          Icons.error_outline,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icono, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Referencia de frío (demo): ${LactoValidators.etiquetaCadenaFrio(nivel)}',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
