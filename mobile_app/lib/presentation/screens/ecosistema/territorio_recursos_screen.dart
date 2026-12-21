import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ecosistema_rural_models.dart';
import '../../bloc/ecosistema/ecosistema_rural_bloc.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Módulo V4: Territorio, Clima, Agua, Forraje y Combustible.
///
/// Diferencia estrictamente el origen de cada dato:
/// - Información oficial (declaratorias municipales / SENAMHI)
/// - Reporte comunitario (productores de la zona)
/// - Estimación algorítmica (proyecciones internas)
class TerritorioRecursosScreen extends StatelessWidget {
  const TerritorioRecursosScreen({super.key});

  void _abrirModalRecursos(
    BuildContext context,
    String productorId,
    RegistroRecursoPredioModel? actual,
  ) {
    final bloc = context.read<EcosistemaRuralBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RecursosPredioSheet(
        productorId: productorId,
        actual: actual,
        onGuardar: (ev) => bloc.add(ev),
      ),
    );
  }

  void _abrirModalIncidencia(BuildContext context, String productorId) {
    final bloc = context.read<EcosistemaRuralBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NuevaIncidenciaSheet(
        productorId: productorId,
        onGuardar: (ev) => bloc.add(ev),
      ),
    );
  }

  (Color bg, Color fg) _coloresAgua(EstadoRecursoHidrico e) => switch (e) {
        EstadoRecursoHidrico.suficiente => (
            LactoColors.verdeSuave,
            LactoColors.verdeFuncional,
          ),
        EstadoRecursoHidrico.ajustado => (
            LactoColors.maizSuave,
            LactoColors.maizTexto,
          ),
        EstadoRecursoHidrico.criticoSequia => (
            LactoColors.rojoSuave,
            LactoColors.rojoAlerta,
          ),
      };

  (Color bg, Color fg) _coloresOrigen(OrigenInformacionTerritorial o) =>
      switch (o) {
        OrigenInformacionTerritorial.informacionOficial => (
            LactoColors.azulTintaSuave,
            LactoColors.azulTinta,
          ),
        OrigenInformacionTerritorial.reporteComunitario => (
            LactoColors.terracotaSuave,
            LactoColors.terracota,
          ),
        OrigenInformacionTerritorial.estimacionAlgoritmica => (
            LactoColors.maizSuave,
            LactoColors.maizTexto,
          ),
      };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EcosistemaRuralBloc, EcosistemaRuralState>(
      builder: (context, ecoState) {
        return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
          builder: (context, gState) {
            final prodId = gState.productorActivoId ?? '';
            final recurso = ecoState.recursoActual;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
              children: [
                // Encabezado territorial
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: LactoDecor.heroValle(),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Territorio, Agua y Forraje',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Controla reservas de forraje, disponibilidad de agua, sequía e impacto del diésel en tu predio. Cada alerta distingue si es oficial, comunitaria o estimada.',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12,
                          height: 1.35,
                          color: LactoColors.textoSobreOscuroSuave,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Tarjeta de recursos del predio
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: LactoDecor.card(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Estado actual del predio',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: context.tono(LactoColors.textoPrincipal),
                              ),
                            ),
                          ),
                          if (recurso != null)
                            Builder(
                              builder: (_) {
                                final (bg, fg) =
                                    _coloresAgua(recurso.estadoAgua);
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius:
                                        BorderRadius.circular(LactoRadius.pill),
                                  ),
                                  child: Text(
                                    recurso.estadoAgua.etiqueta,
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: fg,
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (recurso == null)
                        Text(
                          'Todavía no registraste la situación de agua, forraje y combustible de tu finca.',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 13,
                            color: context.tono(LactoColors.grisNeutro),
                          ),
                        )
                      else ...[
                        Text(
                          '${recurso.municipio} · ${recurso.comunidad} · ${recurso.areaProductivaHa.toStringAsFixed(1)} ha',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: context.tono(LactoColors.azulTinta),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _metricaBox(
                                'Reserva forraje',
                                '${recurso.diasReservaForraje} días',
                                recurso.diasReservaForraje <= 15
                                    ? context.tono(LactoColors.rojoAlerta)
                                    : context.tono(LactoColors.azulTinta),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _metricaBox(
                                'Alimento/Silo',
                                '${recurso.reservasAlimentoKg.toStringAsFixed(0)} kg',
                                context.tono(LactoColors.azulTinta),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _metricaBox(
                                'Diésel/Flete',
                                'Bs ${recurso.costoDieselTransporteBsMes.toStringAsFixed(0)}',
                                context.tono(LactoColors.terracota),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Agua: ${recurso.fuenteAgua}',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12.5,
                            color: context.tono(LactoColors.textoPrincipal),
                          ),
                        ),
                        if (recurso.cultivosForraje.isNotEmpty)
                          Text(
                            'Cultivos / Forraje: ${recurso.cultivosForraje}',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12.5,
                              color: context.tono(LactoColors.textoPrincipal),
                            ),
                          ),
                        if (recurso.notas.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            recurso.notas,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              color: context.tono(LactoColors.grisNeutro),
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              key: const Key('btn_actualizar_recursos_predio'),
                              onPressed: prodId.isEmpty
                                  ? null
                                  : () => _abrirModalRecursos(
                                        context,
                                        prodId,
                                        recurso,
                                      ),
                              icon: const Icon(Icons.water_outlined, size: 18),
                              label: const Text('Actualizar finca'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('btn_registrar_incidencia_clima'),
                              onPressed: prodId.isEmpty
                                  ? null
                                  : () => _abrirModalIncidencia(
                                        context,
                                        prodId,
                                      ),
                              icon: const Icon(
                                Icons.warning_amber_rounded,
                                size: 18,
                              ),
                              label: const Text('Anotar sequía'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Resumen de pérdidas productivas declaradas
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: LactoDecor.banner(
                    fondo: context.tono(LactoColors.terracotaSuave),
                    acento: context.tono(LactoColors.terracota),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.trending_down_rounded,
                        color: context.tono(LactoColors.terracota),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pérdidas productivas declaradas por clima/insumos',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 12,
                                color: context.tono(LactoColors.grisNeutro),
                              ),
                            ),
                            Text(
                              'Bs ${ecoState.totalPerdidasClimaticasBs.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: context.tono(LactoColors.terracota),
                                fontFeatures: AppTheme.cifras,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                Text(
                  'Alertas e incidencias climáticas (${ecoState.incidencias.length})',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: context.tono(LactoColors.azulTinta),
                  ),
                ),
                const SizedBox(height: 8),

                if (ecoState.incidencias.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: LactoDecor.card(context),
                    child: Text(
                      'No hay incidencias climáticas registradas.',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13,
                        color: context.tono(LactoColors.grisNeutro),
                      ),
                    ),
                  )
                else
                  for (final inc in ecoState.incidencias) ...[
                    Builder(
                      builder: (_) {
                        final (bg, fg) = _coloresOrigen(inc.origen);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: LactoDecor.card(context),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(
                                        LactoRadius.pill,
                                      ),
                                    ),
                                    child: Text(
                                      inc.origen.etiqueta,
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: fg,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.tono(LactoColors.fondo),
                                      borderRadius: BorderRadius.circular(
                                        LactoRadius.pill,
                                      ),
                                    ),
                                    child: Text(
                                      inc.municipio,
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            context.tono(LactoColors.azulTinta),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                inc.tipo,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      context.tono(LactoColors.textoPrincipal),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                inc.descripcion,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12.5,
                                  height: 1.38,
                                  color:
                                      context.tono(LactoColors.textoPrincipal),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${DateFormat('dd/MM/yyyy').format(inc.fechaEventoUtc.toLocal())}${inc.perdidaEstimadaBs > 0 ? ' · Pérdida declarada: Bs ${inc.perdidaEstimadaBs.toStringAsFixed(0)}' : ''}',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 11.5,
                                  color: context.tono(LactoColors.piedra),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
              ],
            );
          },
        );
      },
    );
  }

  Widget _metricaBox(String label, String valor, Color colorValor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
      decoration: BoxDecoration(
        color: LactoColors.fondo,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LactoColors.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 10.5,
              color: LactoColors.grisNeutro,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            valor,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colorValor,
              fontFeatures: AppTheme.cifras,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecursosPredioSheet extends StatefulWidget {
  const _RecursosPredioSheet({
    required this.productorId,
    required this.actual,
    required this.onGuardar,
  });

  final String productorId;
  final RegistroRecursoPredioModel? actual;
  final ValueChanged<GuardarRecursoPredioEvent> onGuardar;

  @override
  State<_RecursosPredioSheet> createState() => _RecursosPredioSheetState();
}

class _RecursosPredioSheetState extends State<_RecursosPredioSheet> {
  late final TextEditingController _comunidadCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _aguaCtrl;
  late final TextEditingController _diasForrajeCtrl;
  late final TextEditingController _cultivosCtrl;
  late final TextEditingController _reservasKgCtrl;
  late final TextEditingController _dieselCtrl;
  late final TextEditingController _notasCtrl;

  String _municipio = 'San Lorenzo';
  EstadoRecursoHidrico _estadoAgua = EstadoRecursoHidrico.ajustado;

  @override
  void initState() {
    super.initState();
    final a = widget.actual;
    _municipio = a?.municipio ?? 'San Lorenzo';
    _estadoAgua = a?.estadoAgua ?? EstadoRecursoHidrico.ajustado;
    _comunidadCtrl =
        TextEditingController(text: a?.comunidad ?? 'Rancho Norte');
    _areaCtrl = TextEditingController(
      text: (a?.areaProductivaHa ?? 4.5).toStringAsFixed(1),
    );
    _aguaCtrl = TextEditingController(
      text: a?.fuenteAgua ?? 'Atajado comunitario + turno de riego',
    );
    _diasForrajeCtrl = TextEditingController(
      text: '${a?.diasReservaForraje ?? 14}',
    );
    _cultivosCtrl = TextEditingController(
      text: a?.cultivosForraje ?? 'Alfalfa, Maíz forrajero',
    );
    _reservasKgCtrl = TextEditingController(
      text: (a?.reservasAlimentoKg ?? 900).toStringAsFixed(0),
    );
    _dieselCtrl = TextEditingController(
      text: (a?.costoDieselTransporteBsMes ?? 420).toStringAsFixed(0),
    );
    _notasCtrl = TextEditingController(text: a?.notas ?? '');
  }

  @override
  void dispose() {
    _comunidadCtrl.dispose();
    _areaCtrl.dispose();
    _aguaCtrl.dispose();
    _diasForrajeCtrl.dispose();
    _cultivosCtrl.dispose();
    _reservasKgCtrl.dispose();
    _dieselCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        16,
        18,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Actualizar agua, forraje y combustible',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: const [
                      'San Lorenzo',
                      'Cercado',
                      'Padcaya',
                      'Uriondo',
                      'El Puente',
                    ].contains(_municipio)
                        ? _municipio
                        : 'San Lorenzo',
                    decoration: const InputDecoration(labelText: 'Municipio'),
                    items: const [
                      'San Lorenzo',
                      'Cercado',
                      'Padcaya',
                      'Uriondo',
                      'El Puente',
                    ]
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _municipio = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _comunidadCtrl,
                    decoration: const InputDecoration(labelText: 'Comunidad'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<EstadoRecursoHidrico>(
              isExpanded: true,
              initialValue: _estadoAgua,
              decoration:
                  const InputDecoration(labelText: 'Disponibilidad de agua'),
              items: EstadoRecursoHidrico.values
                  .map(
                    (e) => DropdownMenuItem(value: e, child: Text(e.etiqueta)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _estadoAgua = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _aguaCtrl,
              decoration: const InputDecoration(labelText: 'Fuente de agua'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _areaCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Área (ha)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _diasForrajeCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Días forraje'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _reservasKgCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Reserva alimento (kg)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _dieselCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Diésel/flete (Bs/mes)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _cultivosCtrl,
              decoration:
                  const InputDecoration(labelText: 'Cultivos / forraje'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notasCtrl,
              decoration: const InputDecoration(labelText: 'Notas del predio'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      widget.onGuardar(
                        GuardarRecursoPredioEvent(
                          productorId: widget.productorId,
                          municipio: _municipio,
                          comunidad: _comunidadCtrl.text,
                          areaProductivaHa:
                              double.tryParse(_areaCtrl.text.trim()) ?? 1.0,
                          fuenteAgua: _aguaCtrl.text,
                          estadoAgua: _estadoAgua,
                          diasReservaForraje:
                              int.tryParse(_diasForrajeCtrl.text.trim()) ?? 0,
                          cultivosForraje: _cultivosCtrl.text,
                          reservasAlimentoKg:
                              double.tryParse(_reservasKgCtrl.text.trim()) ?? 0,
                          costoDieselTransporteBsMes:
                              double.tryParse(_dieselCtrl.text.trim()) ?? 0,
                          notas: _notasCtrl.text,
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                    child: const Text('Guardar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NuevaIncidenciaSheet extends StatefulWidget {
  const _NuevaIncidenciaSheet({
    required this.productorId,
    required this.onGuardar,
  });

  final String productorId;
  final ValueChanged<RegistrarIncidenciaClimaticaEvent> onGuardar;

  @override
  State<_NuevaIncidenciaSheet> createState() => _NuevaIncidenciaSheetState();
}

class _NuevaIncidenciaSheetState extends State<_NuevaIncidenciaSheet> {
  final _descCtrl = TextEditingController();
  final _perdidaCtrl = TextEditingController(text: '0');
  String _municipio = 'San Lorenzo';
  String _tipo = 'Sequía / Estiaje';
  OrigenInformacionTerritorial _origen =
      OrigenInformacionTerritorial.reporteComunitario;

  @override
  void dispose() {
    _descCtrl.dispose();
    _perdidaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        16,
        18,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Registrar incidencia climática o pérdida',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<OrigenInformacionTerritorial>(
              isExpanded: true,
              initialValue: _origen,
              decoration:
                  const InputDecoration(labelText: 'Origen de la información'),
              items: OrigenInformacionTerritorial.values
                  .map(
                    (o) => DropdownMenuItem(value: o, child: Text(o.etiqueta)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _origen = v);
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _municipio,
                    decoration: const InputDecoration(labelText: 'Municipio'),
                    items: const [
                      'San Lorenzo',
                      'Cercado',
                      'Padcaya',
                      'Uriondo',
                      'El Puente',
                    ]
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _municipio = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _tipo,
                    decoration: const InputDecoration(labelText: 'Tipo'),
                    items: const [
                      'Sequía / Estiaje',
                      'Helada',
                      'Granizada',
                      'Escasez de diésel',
                      'Pérdida de forraje',
                    ]
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _tipo = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción de la afectación *',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _perdidaCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Pérdida productiva estimada (Bs)',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      widget.onGuardar(
                        RegistrarIncidenciaClimaticaEvent(
                          productorId: widget.productorId,
                          municipio: _municipio,
                          tipo: _tipo,
                          origen: _origen,
                          descripcion: _descCtrl.text,
                          perdidaEstimadaBs:
                              double.tryParse(_perdidaCtrl.text.trim()) ?? 0,
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                    child: const Text('Registrar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
