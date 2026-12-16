import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 1 (Tab 2): Registro diario de ordeño (Mañana / Tarde, destino y vacas).
class ProductorOrdenoScreen extends StatelessWidget {
  const ProductorOrdenoScreen({super.key});

  Future<void> _abrirFormularioOrdeno(
    BuildContext context,
    String productorId,
  ) async {
    final litrosCtrl = TextEditingController();
    final vacasCtrl = TextEditingController(text: '10');
    final obsCtrl = TextEditingController();
    var turno = TurnoOrdeno.manana;
    var destino = DestinoOrdeno.entregaPlanta;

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
                const Text(
                  'Registrar ordeño diario',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<TurnoOrdeno>(
                  segments: const [
                    ButtonSegment(
                      value: TurnoOrdeno.manana,
                      label: Text('Mañana'),
                      icon: Icon(Icons.wb_sunny_outlined, size: 16),
                    ),
                    ButtonSegment(
                      value: TurnoOrdeno.tarde,
                      label: Text('Tarde'),
                      icon: Icon(Icons.nights_stay_outlined, size: 16),
                    ),
                  ],
                  selected: {turno},
                  onSelectionChanged: (s) => setModalState(() => turno = s.first),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('ordeno_litros_field'),
                        controller: litrosCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Litros obtenidos *',
                          hintText: 'Ej. 78.5',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        key: const Key('ordeno_vacas_field'),
                        controller: vacasCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Vacas ordeñadas',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<DestinoOrdeno>(
                  isExpanded: true,
                  initialValue: destino,
                  decoration: const InputDecoration(
                    labelText: '¿A dónde va esta leche?',
                  ),
                  items: DestinoOrdeno.values
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text(d.etiqueta, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => destino = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: obsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Observaciones (opcional)',
                    hintText: 'Ej. Vaca nueva en lactancia, clima frío',
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('btn_guardar_ordeno'),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Guardar ordeño offline'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true && context.mounted) {
      final litros =
          double.tryParse(litrosCtrl.text.replaceAll(',', '.')) ?? 0;
      final vacas = int.tryParse(vacasCtrl.text) ?? 0;
      context.read<GestionGanaderaBloc>().add(
            RegistrarOrdenoEvent(
              productorId: productorId,
              fechaUtc: DateTime.now().toUtc(),
              turno: turno,
              litros: litros,
              vacasEnOrdeno: vacas,
              destino: destino,
              observaciones: obsCtrl.text,
            ),
          );
    }

    litrosCtrl.dispose();
    vacasCtrl.dispose();
    obsCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
      builder: (context, state) {
        final acopioState = context.watch<AcopioBloc>().state;
        final productorId = state.productorActivoId ??
            (acopioState.productores.isNotEmpty
                ? acopioState.productores.first.id
                : '');
        final ordenos = state.ordenosProductorActivo;
        final res = state.resumenProductor;

        return Scaffold(
          backgroundColor: LactoColors.fondo,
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
              const Text(
                'Producción diaria (Ordeño)',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: LactoColors.textoPrincipal,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Lleva el control de mañana y tarde, incluso sin señal de internet.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: LactoColors.grisNeutro,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: LactoDecor.card(),
                child: Row(
                  children: [
                    Expanded(
                      child: _kpi('Hoy', '${res.litrosProducidosHoy.toStringAsFixed(1)} L'),
                    ),
                    Expanded(
                      child: _kpi('Entregada hoy', '${res.litrosEntregadosHoy.toStringAsFixed(1)} L'),
                    ),
                    Expanded(
                      child: _kpi('Mes actual', '${res.litrosProducidosMes.toStringAsFixed(1)} L'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (ordenos.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: LactoDecor.card(),
                  child: const Text(
                    'Todavía no registraste ordeños. Toca «Anotar ordeño» para comenzar tu registro real.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13.5,
                      color: LactoColors.grisNeutro,
                    ),
                  ),
                )
              else
                for (final o in ordenos)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: LactoDecor.card(),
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
                                      ? LactoColors.verdeSuave
                                      : LactoColors.terracotaSuave,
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
                                        ? LactoColors.verdeOscuro
                                        : LactoColors.terracota,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${o.litros.toStringAsFixed(1)} L',
                              style: const TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: LactoColors.textoPrincipal,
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
                            _etiqueta(o.destino.etiqueta),
                            _etiqueta('${o.vacasEnOrdeno} vacas'),
                            if (o.vacasEnOrdeno > 0)
                              _etiqueta(
                                '${(o.litros / o.vacasEnOrdeno).toStringAsFixed(1)} L/vaca',
                              ),
                          ],
                        ),
                        if (o.observaciones.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            o.observaciones,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12,
                              color: LactoColors.grisNeutro,
                            ),
                          ),
                        ],
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => context
                                .read<GestionGanaderaBloc>()
                                .add(EliminarOrdenoEvent(o.id)),
                            style: TextButton.styleFrom(
                              foregroundColor: LactoColors.grisNeutro,
                              minimumSize: const Size(0, 38),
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
            fontSize: 11,
            color: LactoColors.grisNeutro,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: LactoColors.verdeOscuro,
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }

  Widget _etiqueta(String txt) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: LactoColors.fondo,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LactoColors.borde),
      ),
      child: Text(
        txt,
        style: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 11.5,
          color: LactoColors.textoPrincipal,
        ),
      ),
    );
  }
}
