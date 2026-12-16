import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 1 (Tab 4): Gastos reales del ganado por 10 categorías y costo real Bs/L.
class ProductorGastosScreen extends StatelessWidget {
  const ProductorGastosScreen({super.key});

  Future<void> _abrirNuevoGasto(
    BuildContext context,
    String productorId,
  ) async {
    final descCtrl = TextEditingController();
    final montoCtrl = TextEditingController();
    var categoria = CategoriaGastoGanadero.alimentoBalanceado;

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
                  'Registrar gasto de la finca',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<CategoriaGastoGanadero>(
                  isExpanded: true,
                  initialValue: categoria,
                  decoration: const InputDecoration(labelText: 'Categoría *'),
                  items: CategoriaGastoGanadero.values
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c.etiqueta, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => categoria = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('gasto_descripcion_field'),
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: '¿En qué se gastó? *',
                    hintText: 'Ej. 3 sacos de alimento balanceado',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('gasto_monto_field'),
                  controller: montoCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Monto en Bolivianos (Bs) *',
                    hintText: 'Ej. 480.00',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('btn_guardar_gasto'),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Guardar gasto'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true && context.mounted) {
      final monto = double.tryParse(montoCtrl.text.replaceAll(',', '.')) ?? 0;
      context.read<GestionGanaderaBloc>().add(
            RegistrarGastoEvent(
              productorId: productorId,
              fechaUtc: DateTime.now().toUtc(),
              categoria: categoria,
              descripcion: descCtrl.text,
              montoBs: monto,
            ),
          );
    }

    descCtrl.dispose();
    montoCtrl.dispose();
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
        final gastos = state.gastosProductorActivo;
        final res = state.resumenProductor;

        return Scaffold(
          backgroundColor: LactoColors.fondo,
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('fab_nuevo_gasto'),
            heroTag: 'fab_gasto',
            onPressed: productorId.isEmpty
                ? null
                : () => _abrirNuevoGasto(context, productorId),
            icon: const Icon(Icons.add),
            label: const Text('Anotar gasto'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              const Text(
                'Gastos del ganado y costo por litro',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: LactoColors.textoPrincipal,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Diferencia tus gastos reales registrados del resultado estimado del mes.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: LactoColors.grisNeutro,
                ),
              ),
              const SizedBox(height: 12),

              // Tarjeta de transparencia financiera (Registrado vs Estimado)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: LactoDecor.card(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _cifra(
                            'Gasto registrado (mes)',
                            'Bs ${res.gastosRegistradosBs.toStringAsFixed(2)}',
                            LactoColors.terracota,
                          ),
                        ),
                        Expanded(
                          child: _cifra(
                            'Costo real registrado / L',
                            res.tieneCostoRegistrado
                                ? 'Bs ${res.costoRealPorLitroRegistradoBs!.toStringAsFixed(2)}'
                                : 'Requiere ordeños',
                            LactoColors.verdeOscuro,
                            key: const Key('gastos_costo_real_litro'),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _cifra(
                            'Ganancia bruta estimada',
                            'Bs ${res.gananciaBrutaEstimadaBs.toStringAsFixed(2)}',
                            LactoColors.textoPrincipal,
                          ),
                        ),
                        Expanded(
                          child: _cifra(
                            'Resultado neto estimado',
                            'Bs ${res.resultadoNetoEstimadoBs.toStringAsFixed(2)}',
                            res.resultadoNetoEstimadoBs >= 0
                                ? LactoColors.verdeProductivo
                                : LactoColors.error,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (gastos.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: LactoDecor.card(),
                  child: const Text(
                    'No hay gastos registrados todavía. Anota alimento balanceado, forraje, sanidad o transporte para conocer tu costo real por litro.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13.5,
                      color: LactoColors.grisNeutro,
                    ),
                  ),
                )
              else
                for (final g in gastos)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: LactoDecor.card(),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                g.categoria.etiqueta,
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: LactoColors.terracota,
                                ),
                              ),
                              Text(
                                g.descripcion,
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: LactoColors.textoPrincipal,
                                ),
                              ),
                              Text(
                                DateFormat('dd/MM/yyyy')
                                    .format(g.fechaUtc.toLocal()),
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 11.5,
                                  color: LactoColors.grisNeutro,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Bs ${g.montoBs.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: LactoColors.textoPrincipal,
                                fontFeatures: AppTheme.cifras,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Eliminar gasto',
                              onPressed: () => context
                                  .read<GestionGanaderaBloc>()
                                  .add(EliminarGastoEvent(g.id)),
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: LactoColors.grisNeutro,
                              ),
                            ),
                          ],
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

  Widget _cifra(String label, String valor, Color color, {Key? key}) {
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
        const SizedBox(height: 2),
        Text(
          valor,
          key: key,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }
}
