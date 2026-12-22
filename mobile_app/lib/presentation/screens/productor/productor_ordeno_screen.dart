import '../../widgets/borrador_campo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';
import '../../bloc/cuaderno_cubit.dart';

/// Perfil 1 (Tab 2): Registro diario de ordeño (Mañana / Tarde, destino y vacas).
class ProductorOrdenoScreen extends StatelessWidget {
  const ProductorOrdenoScreen({
    super.key,
    this.onCrearEntrega,
    this.onConfigurarFinca,
  });

  final ValueChanged<RegistroOrdenoModel>? onCrearEntrega;
  final VoidCallback? onConfigurarFinca;

  Future<void> _abrirFormularioOrdeno(
    BuildContext context,
    String productorId,
  ) async {
    await abrirFormularioOrdeno(context, productorId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
      builder: (context, state) {
        final productorId = state.productorActivoId ?? '';
        final ordenos = state.ordenosProductorActivo;
        final res = state.resumenProductor;

        return Scaffold(
          backgroundColor: context.tono(LactoColors.fondo),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('fab_nuevo_ordeno'),
            heroTag: 'fab_ordeno',
            onPressed: productorId.isEmpty
                ? null
                : () => _abrirFormularioOrdeno(context, productorId),
            icon: const Icon(Icons.add),
            label: const Text('Anotar ordeño'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Text(
                'Mi finca · Ordeños',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.textoPrincipal),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Lleva el control de mañana y tarde, incluso sin señal de internet.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: context.tono(LactoColors.grisNeutro),
                ),
              ),
              const SizedBox(height: 12),
              if (productorId.isEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: LactoDecor.banner(
                    fondo: context.tono(LactoColors.azulTintaSuave),
                    acento: context.tono(LactoColors.azulTinta),
                  ),
                  child: Row(children: [
                    const Expanded(
                        child: Text(
                      'Completa primero el nombre y la comunidad de la finca. No hace falta cargar animales para empezar.',
                      style: TextStyle(fontSize: 12.5, height: 1.35),
                    )),
                    TextButton(
                      onPressed: onConfigurarFinca,
                      child: const Text('Configurar'),
                    ),
                  ]),
                ),
              if (productorId.isEmpty) const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: LactoColors.azulTinta,
                    borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    Expanded(
                      child: _kpi('Hoy',
                          '${res.litrosProducidosHoy.toStringAsFixed(1)} L'),
                    ),
                    Expanded(
                      child: _kpi('Libre hoy',
                          '${ordenos.where((o) => DateUtils.isSameDay(o.fechaUtc.toLocal(), DateTime.now())).fold<double>(0, (n, o) => n + o.libres).toStringAsFixed(1)} L'),
                    ),
                    Expanded(
                      child: _kpi('Mes actual',
                          '${res.litrosProducidosMes.toStringAsFixed(1)} L'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (ordenos.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: LactoDecor.card(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Todavía no registraste ordeños.',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: context.tono(LactoColors.textoPrincipal),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        productorId.isEmpty
                            ? 'Registra los datos básicos de tu finca para empezar a anotar ordeños.'
                            : 'Anota la leche de mañana o tarde sin conexión.',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 13,
                          color: context.tono(LactoColors.grisNeutro),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        key: const Key('btn_ordeno_vacio_registrar'),
                        onPressed: productorId.isEmpty
                            ? onConfigurarFinca
                            : () =>
                                _abrirFormularioOrdeno(context, productorId),
                        icon: Icon(productorId.isEmpty
                            ? Icons.settings_outlined
                            : Icons.water_drop_outlined),
                        label: Text(productorId.isEmpty
                            ? 'Completar datos de la finca'
                            : 'Registrar ordeño'),
                      ),
                    ],
                  ),
                )
              else
                for (final o in ordenos)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: LactoDecor.card(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: o.turno == TurnoOrdeno.manana
                                      ? context.tono(LactoColors.maizSuave)
                                      : context
                                          .tono(LactoColors.terracotaSuave),
                                  borderRadius:
                                      BorderRadius.circular(LactoRadius.pill),
                                ),
                                child: Text(
                                  '${o.turno.etiqueta} · ${DateFormat('dd/MM/yyyy').format(o.fechaUtc.toLocal())}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: o.turno == TurnoOrdeno.manana
                                        ? context.tono(LactoColors.azulTinta)
                                        : context.tono(LactoColors.terracota),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${o.litros.toStringAsFixed(1)} L',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: context.tono(LactoColors.textoPrincipal),
                                fontFeatures: AppTheme.cifras,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (o.libres < o.litros)
                              _etiqueta(context,
                                  '${(o.litros - o.libres).toStringAsFixed(1)} L asignados')
                            else
                              _etiqueta(context, o.destino.etiqueta),
                            _etiqueta(context, '${o.vacasEnOrdeno} vacas'),
                            if (o.vacasEnOrdeno > 0)
                              _etiqueta(
                                context,
                                '${(o.litros / o.vacasEnOrdeno).toStringAsFixed(1)} L/vaca',
                              ),
                          ],
                        ),
                        for (final uso in context
                            .watch<CuadernoCubit>()
                            .state
                            .ventas
                            .where((v) => v.lote == o.id))
                          Text(
                              '${uso.producto} · ${uso.cantidad} L${uso.total > 0 ? ' · Bs ${(uso.total / 100).toStringAsFixed(2)}' : ''}'),
                        if (o.libres > 0)
                          TextButton.icon(
                              onPressed: () => destinarLeche(context, o),
                              icon: const Icon(Icons.call_split),
                              label: const Text('Venta, consumo o descarte')),
                        if (o.libres > 0 && onCrearEntrega != null) ...[
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              key: Key('preparar_entrega_${o.id}'),
                              onPressed: () => onCrearEntrega!(o),
                              icon: const Icon(Icons.local_shipping_outlined),
                              label: Text(
                                  'Declarar entrega · ${o.libres.toStringAsFixed(1)} L libres'),
                            ),
                          ),
                        ],
                        if (o.observaciones.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            o.observaciones,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              color: context.tono(LactoColors.grisNeutro),
                            ),
                          ),
                        ],
                        if (o.libres == o.litros)
                          OutlinedButton.icon(
                              onPressed: () => corregirLitros(context, o),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Editar litros')),
                        if (o.libres == o.litros)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () async {
                                final ok = await showDialog<bool>(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                            title: Text(
                                                '¿Quitar el ordeño de ${o.litros} L?'),
                                            actions: [
                                              TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(c, false),
                                                  child:
                                                      const Text('Cancelar')),
                                              FilledButton(
                                                  onPressed: () =>
                                                      Navigator.pop(c, true),
                                                  child: const Text('Quitar'))
                                            ]));
                                if (context.mounted && ok == true) {
                                  context
                                      .read<GestionGanaderaBloc>()
                                      .add(EliminarOrdenoEvent(o.id));
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor:
                                    context.tono(LactoColors.grisNeutro),
                                minimumSize: const Size(0, 48),
                              ),
                              icon: const Icon(Icons.delete_outline, size: 17),
                              label: const Text('Quitar'),
                            ),
                          ),
                      ],
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  Widget _kpi(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 13,
            color: Colors.white,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: LactoColors.maiz,
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }

  Widget _etiqueta(BuildContext context, String txt) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.tono(LactoColors.fondo),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.tono(LactoColors.borde)),
      ),
      child: Text(
        txt,
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 11.5,
          color: context.tono(LactoColors.textoPrincipal),
        ),
      ),
    );
  }
}

Future<void> abrirFormularioOrdeno(
  BuildContext context,
  String productorId, {
  double? inicial,
  String sugerenciaTurno = '',
  bool Function()? autorizado,
}) async {
  final resultado = await showModalBottomSheet<_OrdenoFormResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 600),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _OrdenoModalForm(productorId, inicial, sugerenciaTurno),
  );
  if (resultado == null || !context.mounted) return;
  if (autorizado != null && !autorizado()) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('La cuenta cambió. No se guardó la operación.')));
    return;
  }
  context.read<GestionGanaderaBloc>().add(
        RegistrarOrdenoEvent(
          productorId: productorId,
          fechaUtc: resultado.fechaHoraLocal.toUtc(),
          turno: resultado.turno,
          litros: resultado.litros,
          vacasEnOrdeno: resultado.vacas,
          destino: resultado.destino,
          observaciones: resultado.observaciones,
        ),
      );
}

class _OrdenoFormResult {
  const _OrdenoFormResult({
    required this.fechaHoraLocal,
    required this.turno,
    required this.litros,
    required this.vacas,
    required this.destino,
    required this.observaciones,
  });

  final DateTime fechaHoraLocal;
  final TurnoOrdeno turno;
  final double litros;
  final int vacas;
  final DestinoOrdeno destino;
  final String observaciones;
}

/// Modal StatefulWidget dueño de sus propios `TextEditingController`s:
/// se liberan en `dispose()` únicamente al desmontarse por completo del Overlay.
class _OrdenoModalForm extends StatefulWidget {
  const _OrdenoModalForm(
    this.finca,
    this.inicial,
    this.sugerenciaTurno,
  );
  final String sugerenciaTurno;
  final double? inicial;
  final String finca;

  @override
  State<_OrdenoModalForm> createState() => _OrdenoModalFormState();
}

class _OrdenoModalFormState extends State<_OrdenoModalForm>
    with BorradorCampo<_OrdenoModalForm> {
  final _litrosCtrl = TextEditingController();
  final _vacasCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  TurnoOrdeno _turno =
      DateTime.now().hour < 12 ? TurnoOrdeno.manana : TurnoOrdeno.tarde;
  DestinoOrdeno _destino = DestinoOrdeno.porAsignar;
  final _formKey = GlobalKey<FormState>();
  bool _guardando = false;
  DateTime _fechaHoraLocal = DateTime.now();
  @override
  void initState() {
    super.initState();
    if (widget.sugerenciaTurno == 'mañana') _turno = TurnoOrdeno.manana;
    if (widget.sugerenciaTurno == 'tarde') _turno = TurnoOrdeno.tarde;
    if (widget.inicial != null) _litrosCtrl.text = widget.inicial.toString();
    recuperar('ordeno/${widget.finca}',
        {'litros': _litrosCtrl, 'vacas': _vacasCtrl, 'nota': _obsCtrl});
  }

  @override
  Map<String, String> extras() => {
        'turno': _turno.name,
        'fecha': _fechaHoraLocal.toIso8601String(),
        'destino': _destino.name
      };
  @override
  void aplicarExtras(Map<String, String> d) {
    _fechaHoraLocal = DateTime.tryParse(d['fecha'] ?? '') ?? _fechaHoraLocal;
    _turno =
        TurnoOrdeno.values.where((v) => v.name == d['turno']).firstOrNull ??
            _turno;
    _destino =
        DestinoOrdeno.values.where((v) => v.name == d['destino']).firstOrNull ??
            _destino;
  }

  @override
  void dispose() {
    _litrosCtrl.dispose();
    _vacasCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _elegirFechaHora() async {
    final now = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaHoraLocal,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (fecha == null || !mounted) return;
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_fechaHoraLocal),
    );
    if (hora == null || !mounted) return;
    setState(() => _fechaHoraLocal = DateTime(
          fecha.year,
          fecha.month,
          fecha.day,
          hora.hour,
          hora.minute,
        ));
    anotar();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        top: false,
        child: Padding(
            padding: EdgeInsets.fromLTRB(
                16, 8, 16, MediaQuery.viewInsetsOf(context).bottom + 12),
            child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Flexible(
                          child: SingleChildScrollView(
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                            Row(children: [
                              const Icon(Icons.water_drop_outlined),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: Text('Anotar ordeño',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold)))
                            ]),
                            const SizedBox(height: 12),
                            TextFormField(
                                key: const Key('ordeno_litros_field'),
                                controller: _litrosCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                textInputAction: TextInputAction.next,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                                decoration: const InputDecoration(
                                    labelText: 'Litros obtenidos',
                                    hintText: 'Ej. 18,5',
                                    suffixText: 'L',
                                    errorMaxLines: 2),
                                validator: (v) {
                                  final n = double.tryParse(
                                      (v ?? '').trim().replaceAll(',', '.'));
                                  return n == null ||
                                          !n.isFinite ||
                                          n <= 0 ||
                                          n > 5000
                                      ? 'Ingresa más de 0 y hasta 5000 litros.'
                                      : null;
                                }),
                            const SizedBox(height: 12),
                            aviso,
                            _Cantidades(widget.finca, (valor) {
                              _litrosCtrl.value = TextEditingValue(
                                  text: valor,
                                  selection: TextSelection.collapsed(
                                      offset: valor.length));
                              anotar();
                            }),
                            Wrap(spacing: 8, runSpacing: 4, children: [
                              for (final turno in [
                                TurnoOrdeno.manana,
                                TurnoOrdeno.tarde
                              ])
                                ChoiceChip(
                                    avatar: Icon(
                                        turno == TurnoOrdeno.manana
                                            ? Icons.wb_sunny_outlined
                                            : Icons.nights_stay_outlined,
                                        size: 18),
                                    label: Text(turno.etiqueta),
                                    selected: _turno == turno,
                                    showCheckmark: false,
                                    onSelected: (_) {
                                      setState(() => _turno = turno);
                                      anotar();
                                    })
                            ]),
                            OutlinedButton.icon(
                                key: const Key('ordeno_fecha_button'),
                                onPressed: _guardando ? null : _elegirFechaHora,
                                icon: const Icon(Icons.schedule_outlined),
                                label: Text(DateFormat('dd/MM/yyyy · HH:mm')
                                    .format(_fechaHoraLocal))),
                            const SizedBox(height: 10),
                            TextFormField(
                                key: const Key('ordeno_vacas_field'),
                                controller: _vacasCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                    labelText: 'Vacas ordeñadas (opcional)',
                                    errorMaxLines: 2),
                                validator: (v) {
                                  if ((v ?? '').trim().isEmpty) return null;
                                  final n = int.tryParse(v!.trim());
                                  return n == null || n < 0 || n > 2000
                                      ? 'Revisa la cantidad de vacas.'
                                      : null;
                                }),
                            ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                title: const Text(
                                    'Agregar detalles · Destino y notas'),
                                childrenPadding:
                                    const EdgeInsets.only(bottom: 10),
                                children: [
                                  DropdownButtonFormField<DestinoOrdeno>(
                                    isExpanded: true,
                                    initialValue: _destino,
                                    decoration: const InputDecoration(
                                      labelText: '¿A dónde va esta leche?',
                                    ),
                                    items: DestinoOrdeno.values
                                        .map(
                                          (d) => DropdownMenuItem(
                                            value: d,
                                            child: Text(d.etiqueta,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() => _destino = v);
                                      }
                                      anotar();
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _obsCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'Observaciones (opcional)',
                                      hintText:
                                          'Ej. Vaca nueva en lactancia, clima frío',
                                    ),
                                  ),
                                ])
                          ]))),
                      const SizedBox(height: 6),
                      FilledButton(
                        key: const Key('btn_guardar_ordeno'),
                        onPressed: () {
                          if (_guardando ||
                              !_formKey.currentState!.validate()) {
                            return;
                          }
                          if (_fechaHoraLocal.isAfter(
                              DateTime.now().add(const Duration(minutes: 1)))) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'La fecha de ordeño no puede estar en el futuro.')));
                            return;
                          }
                          final litros = double.tryParse(
                                  _litrosCtrl.text.replaceAll(',', '.')) ??
                              0;
                          final vacas = int.tryParse(_vacasCtrl.text) ?? 0;
                          setState(() => _guardando = true);
                          Navigator.of(context).pop(
                            _OrdenoFormResult(
                              fechaHoraLocal: _fechaHoraLocal,
                              turno: _turno,
                              litros: litros,
                              vacas: vacas,
                              destino: _destino,
                              observaciones: _obsCtrl.text,
                            ),
                          );
                        },
                        child: const Text('Guardar ordeño'),
                      )
                    ]))));
  }
}

Future<void> destinarLeche(BuildContext context, RegistroOrdenoModel o) async {
  final cubit = context.read<CuadernoCubit>();
  final g = context.read<GestionGanaderaBloc>();
  String tipo = 'Venta directa', detalle = '', litros = '', bs = '', error = '';
  bool busy = false;
  await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (c) => StatefulBuilder(
          builder: (c, cambiar) => SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  18, 0, 18, 18 + MediaQuery.viewInsetsOf(c).bottom),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('${o.libres.toStringAsFixed(2)} L disponibles',
                        style: Theme.of(c).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                        initialValue: tipo,
                        items: [
                          for (final t in [
                            'Venta directa',
                            'Consumo familiar',
                            'Descarte'
                          ])
                            DropdownMenuItem(value: t, child: Text(t))
                        ],
                        onChanged: (v) => cambiar(() => tipo = v!)),
                    const SizedBox(height: 10),
                    TextField(
                        key: const Key('destino_litros'),
                        decoration: const InputDecoration(labelText: 'Litros'),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        onChanged: (s) => litros = s),
                    const SizedBox(height: 10),
                    TextField(
                        decoration: InputDecoration(
                            labelText: tipo == 'Venta directa'
                                ? 'Referencia única de venta'
                                : 'Motivo y referencia'),
                        onChanged: (s) => detalle = s),
                    if (tipo == 'Venta directa')
                      Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: TextField(
                              decoration: const InputDecoration(
                                  labelText: 'Total ya cobrado (Bs)'),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              onChanged: (s) => bs = s)),
                    if (error.isNotEmpty)
                      Text(error,
                          style:
                              TextStyle(color: Theme.of(c).colorScheme.error)),
                    const SizedBox(height: 12),
                    FilledButton(
                        onPressed: busy
                            ? null
                            : () async {
                                cambiar(() => busy = true);
                                try {
                                  await cubit.repo.destinar(
                                      o.productorId,
                                      o.id,
                                      tipo,
                                      double.tryParse(
                                              litros.replaceAll(',', '.')) ??
                                          0,
                                      detalle,
                                      importeCent: tipo == 'Venta directa'
                                          ? ((double.tryParse(bs.replaceAll(
                                                          ',', '.')) ??
                                                      0) *
                                                  100)
                                              .round()
                                          : 0);
                                  await cubit.cargar(o.productorId);
                                  if (!g.isClosed) {
                                    g.add(const CargarGestionGanaderaEvent());
                                  }
                                  if (c.mounted) Navigator.pop(c);
                                } catch (e) {
                                  if (c.mounted) {
                                    cambiar(() {
                                      busy = false;
                                      error = e is FormatException
                                          ? e.message
                                          : 'No se guardó. Comprueba si la referencia ya existe.';
                                    });
                                  }
                                }
                              },
                        child: Text(tipo == 'Venta directa'
                            ? 'Confirmar venta cobrada'
                            : 'Confirmar salida'))
                  ]))));
}

Future<void> corregirLitros(BuildContext context, RegistroOrdenoModel o) async {
  final key = GlobalKey<FormState>();
  double? valor;
  var enviado = false;
  final nuevo = await showDialog<double>(
      context: context,
      builder: (c) => AlertDialog(
              scrollable: true,
              title: const Text('Editar ordeño'),
              content: Form(
                  key: key,
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                            '${o.turno.etiqueta} · ${DateFormat('dd/MM/yyyy').format(o.fechaUtc.toLocal())}'),
                        Text('Antes · ${o.litros} L'),
                        const SizedBox(height: 16),
                        TextFormField(
                            key: const Key('editar_ordeno_litros'),
                            initialValue: o.litros.toString(),
                            autofocus: true,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                                labelText: 'Cantidad corregida',
                                suffixText: 'L',
                                errorMaxLines: 3),
                            validator: (v) {
                              valor = double.tryParse(
                                  (v ?? '').trim().replaceAll(',', '.'));
                              if (valor == null ||
                                  !valor!.isFinite ||
                                  valor! <= 0 ||
                                  valor! > 5000) {
                                return 'Ingresa más de 0 y hasta 5000 litros.';
                              }
                              return null;
                            }),
                      ])),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(c),
                    child: const Text('Cancelar')),
                FilledButton(
                    key: const Key('confirmar_edicion_ordeno'),
                    onPressed: () {
                      if (!enviado && key.currentState!.validate()) {
                        enviado = true;
                        Navigator.pop(c, valor);
                      }
                    },
                    child: const Text('Guardar cambios'))
              ]));
  if (nuevo != null && nuevo != o.litros && context.mounted) {
    context.read<GestionGanaderaBloc>().add(EditarOrdenoEvent(o, nuevo));
  }
}

class _Cantidades extends StatefulWidget {
  const _Cantidades(this.finca, this.elegir);
  final String finca;
  final ValueChanged<String> elegir;
  @override
  State<_Cantidades> createState() => _CantidadesState();
}

class _CantidadesState extends State<_Cantidades> {
  List<String> valores = ['10', '20', '30'];
  String get clave => 'litros.atajos.${widget.finca}';
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => valores = p.getStringList(clave) ?? valores);
    });
  }

  Future<void> editar() async {
    final cambios = [...valores];
    final form = GlobalKey<FormState>();
    final si = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('Cantidades frecuentes'),
                content: Form(
                    key: form,
                    child: SingleChildScrollView(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                      for (int i = 0; i < cambios.length; i++)
                        Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: TextFormField(
                                initialValue: cambios[i],
                                decoration: InputDecoration(
                                    labelText: 'Cantidad ${i + 1}',
                                    suffixText: 'L'),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                onChanged: (v) => cambios[i] = v.trim(),
                                validator: (v) {
                                  final n = double.tryParse(
                                      (v ?? '').replaceAll(',', '.'));
                                  return n == null ||
                                          !n.isFinite ||
                                          n <= 0 ||
                                          n > 5000
                                      ? 'Usa entre 0,01 y 5000 L'
                                      : null;
                                }))
                    ]))),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () {
                        if (form.currentState!.validate()) {
                          Navigator.pop(ctx, true);
                        }
                      },
                      child: const Text('Aplicar'))
                ]));
    if (si == true && mounted) {
      setState(() => valores = cambios);
      await (await SharedPreferences.getInstance())
          .setStringList(clave, cambios);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        for (final v in valores)
          Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ActionChip(
                  label: Text('$v L'), onPressed: () => widget.elegir(v))),
        IconButton(
            tooltip: 'Cambiar cantidades',
            onPressed: editar,
            icon: const Icon(Icons.tune_rounded))
      ]));
}
