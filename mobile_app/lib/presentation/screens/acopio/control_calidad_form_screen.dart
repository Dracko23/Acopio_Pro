import 'package:flutter/material.dart';
import '../../widgets/borrador_campo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../../domain/models/estado_operativo.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../widgets/active_quality_check_dialog.dart';

/// Pantalla 8 (RF09): Registro de un nuevo control de calidad asociado a una
/// entrega existente, actualizando su historial y clasificación operativa.
class ControlCalidadFormScreen extends StatefulWidget {
  const ControlCalidadFormScreen({
    super.key,
    required this.entrega,
  });

  final EntregaConCalidad entrega;

  @override
  State<ControlCalidadFormScreen> createState() =>
      _ControlCalidadFormScreenState();
}

class _ControlCalidadFormScreenState extends State<ControlCalidadFormScreen>
    with BorradorCampo<ControlCalidadFormScreen> {
  @override
  void initState() {
    super.initState();
    recuperar('calidad:${widget.entrega.id}', {
      'temperatura': _tempCtrl,
      'densidad': _densidadCtrl,
      'motivo': _motivoCtrl,
      'observacion': _obsCtrl
    });
  }

  bool _verificado = false;
  final _formKey = GlobalKey<FormState>();
  final _tempCtrl = TextEditingController();
  final _densidadCtrl = TextEditingController();
  final _motivoCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  bool _alcoholAprobado = true;
  EstadoOperativoEntrega _estado = EstadoOperativoEntrega.aceptada;
  bool _esperando = false;

  @override
  void dispose() {
    _tempCtrl.dispose();
    _densidadCtrl.dispose();
    _motivoCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  double? _parseNumber(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  void _actualizarSugerencia() {
    final t = _parseNumber(_tempCtrl.text);
    final d = _parseNumber(_densidadCtrl.text);
    if (t == null || d == null || !_verificado) return;
    _estado = LactoValidators.clasificarEstadoOperativo(
      temperaturaC: t,
      pruebaAlcoholAprobada: _alcoholAprobado,
      densidad: d,
    );
  }

  Future<void> _guardar() async {
    if (_esperando || !_formKey.currentState!.validate() || !_verificado) {
      return;
    }
    final temp = _parseNumber(_tempCtrl.text)!;
    final dens = _parseNumber(_densidadCtrl.text)!;

    if (LactoValidators.requiereConfirmacionActiva(
      temperaturaC: temp,
      pruebaAlcoholAprobada: _alcoholAprobado,
    )) {
      final ok = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ActiveQualityCheckDialog(
          temperaturaCelsius: temp,
          pruebaAlcoholAprobada: _alcoholAprobado,
        ),
      );
      if (ok != true || !mounted) return;
    }

    setState(() => _esperando = true);
    context.read<AcopioBloc>().add(
          RegistrarControlCalidadEvent(
            entregaId: widget.entrega.id,
            temperaturaCelsius: temp,
            pruebaAlcoholAprobada: _alcoholAprobado,
            densidad: dens,
            nuevoEstadoOperativo: _estado,
            motivoRechazo: _motivoCtrl.text.trim().isEmpty
                ? null
                : _motivoCtrl.text.trim(),
            observaciones: _obsCtrl.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AcopioBloc, AcopioState>(
      listener: (context, state) {
        if (_esperando && state.status == AcopioStatus.cargado) {
          _esperando = false;
          if (mounted) Navigator.of(context).pop(true);
        } else if (_esperando && state.status == AcopioStatus.error) {
          setState(() => _esperando = false);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Registrar control de calidad'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              aviso,
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.tono(LactoColors.azulSuave),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.entrega.codigoLoteTrazabilidad,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.tono(LactoColors.azulInformativo),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.entrega.productorNombre} · ${widget.entrega.cantidadLitros.toStringAsFixed(1)} L',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.tono(LactoColors.textoPrincipal),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final apilar = constraints.maxWidth < 390 ||
                      MediaQuery.textScalerOf(context).scale(1) > 1.15;
                  final campoTemp = TextFormField(
                    key: const Key('ctl_temp_field'),
                    controller: _tempCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(_actualizarSugerencia),
                    decoration: const InputDecoration(
                      labelText: 'Temperatura (°C)',
                      suffixText: '°C',
                      errorMaxLines: 4,
                    ),
                    validator: (v) => LactoValidators.validateTemperatura(
                      _parseNumber(v ?? ''),
                    ),
                  );
                  final campoDensidad = TextFormField(
                    key: const Key('ctl_dens_field'),
                    controller: _densidadCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(_actualizarSugerencia),
                    decoration: const InputDecoration(
                      labelText: 'Densidad (g/mL)',
                      suffixText: 'g/mL',
                      errorMaxLines: 4,
                    ),
                    validator: (v) => LactoValidators.validateDensidad(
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
              const SizedBox(height: 10),
              DropdownButtonFormField<bool>(
                  key: const Key('ctl_alcohol_switch'),
                  isExpanded: true,
                  decoration: const InputDecoration(
                      labelText: 'Resultado de la prueba de alcohol',
                      helperText: 'Selecciona el resultado observado.'),
                  items: const [
                    DropdownMenuItem(value: true, child: Text('Aprobada')),
                    DropdownMenuItem(value: false, child: Text('No aprobada'))
                  ],
                  validator: (v) =>
                      v == null ? 'Falta indicar el resultado.' : null,
                  onChanged: (v) => setState(() {
                        _verificado = v != null;
                        _alcoholAprobado = v ?? false;
                        _actualizarSugerencia();
                      })),
              const SizedBox(height: 8),
              DropdownButtonFormField<EstadoOperativoEntrega>(
                key: ValueKey(_estado),
                isExpanded: true,
                initialValue: _estado,
                decoration: const InputDecoration(
                  labelText: 'Calidad operativa *',
                  errorMaxLines: 3,
                ),
                items: EstadoOperativoEntrega.values
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e.etiqueta)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _estado = v);
                },
              ),
              if (_estado == EstadoOperativoEntrega.rechazada ||
                  !_alcoholAprobado) ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('ctl_motivo_field'),
                  controller: _motivoCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Motivo del rechazo *',
                  ),
                  validator: (v) => LactoValidators.validateMotivoRechazo(
                    temperaturaC: _parseNumber(_tempCtrl.text) ?? 0,
                    pruebaAlcoholAprobada: _alcoholAprobado,
                    motivo: v,
                    estadoOperativo: _estado,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('ctl_obs_field'),
                controller: _obsCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Observaciones del control',
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                key: const Key('ctl_guardar_btn'),
                onPressed: _esperando ? null : _guardar,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Guardar control de calidad'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
