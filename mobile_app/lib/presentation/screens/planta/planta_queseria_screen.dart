import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 3 (Tab 2): Taller de Quesería Artesanal (Queso criollo, Queso fresco,
/// Yogurt y Dulce de leche) con insumos reales, mermas, inventario y costo unitario.
class PlantaQueseriaScreen extends StatelessWidget {
  const PlantaQueseriaScreen({super.key});

  Future<void> _abrirNuevaElaboracion(BuildContext context) async {
    var producto = TipoDerivadoLacteo.quesoCriollo;
    final litrosCtrl = TextEditingController(text: '90');
    final rendCtrl = TextEditingController(
      text: producto.rendimientoRefLitrosPorUnidad.toStringAsFixed(1),
    );
    final obtenidaCtrl = TextEditingController(text: '10.0');
    final mermasCtrl = TextEditingController(text: '0.3');
    final costoLecheCtrl = TextEditingController(text: '342');
    final cuajoCtrl = TextEditingController(text: '15');
    final salCtrl = TextEditingController(text: '12');
    final envasesCtrl = TextEditingController(text: '14');
    final manoObraCtrl = TextEditingController(text: '45');
    final energiaCtrl = TextEditingController(text: '20');
    final precioVentaCtrl = TextEditingController(text: '44');
    final notasCtrl = TextEditingController();

    void recalcularEstimado() {
      final litros = double.tryParse(litrosCtrl.text.replaceAll(',', '.')) ?? 0;
      final rend = double.tryParse(rendCtrl.text.replaceAll(',', '.')) ?? 1;
      if (litros > 0 && rend > 0) {
        obtenidaCtrl.text = (litros / rend).toStringAsFixed(2);
      }
    }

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
                  'Registrar lote de quesería artesanal',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Los rendimientos (L/unidad) son configurables según tu medición real de taller.',
                  style: TextStyle(fontSize: 12, color: LactoColors.grisNeutro),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<TipoDerivadoLacteo>(
                  isExpanded: true,
                  initialValue: producto,
                  decoration: const InputDecoration(labelText: 'Derivado lácteo'),
                  items: TipoDerivadoLacteo.values
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(p.etiqueta),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setModalState(() {
                        producto = v;
                        rendCtrl.text =
                            v.rendimientoRefLitrosPorUnidad.toStringAsFixed(1);
                        recalcularEstimado();
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('ques_litros_field'),
                        controller: litrosCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setModalState(recalcularEstimado),
                        decoration:
                            const InputDecoration(labelText: 'Leche usada (L) *'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: rendCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setModalState(recalcularEstimado),
                        decoration: InputDecoration(
                          labelText: 'Rend. ref. (L/${producto.unidad})',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('ques_obtenida_field'),
                        controller: obtenidaCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Obtenido (${producto.unidad}) *',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        key: const Key('ques_merma_field'),
                        controller: mermasCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Mermas (${producto.unidad})',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: costoLecheCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration:
                            const InputDecoration(labelText: 'Costo leche (Bs)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: cuajoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Cuajo/cultivos (Bs)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: salCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Sal/ingred. (Bs)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: envasesCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration:
                            const InputDecoration(labelText: 'Envases (Bs)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: manoObraCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration:
                            const InputDecoration(labelText: 'Mano obra (Bs)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: energiaCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration:
                            const InputDecoration(labelText: 'Gas/energía (Bs)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('ques_precio_venta_field'),
                  controller: precioVentaCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Precio de venta (Bs/${producto.unidad}) *',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notasCtrl,
                  decoration: const InputDecoration(labelText: 'Notas del lote'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('btn_guardar_elaboracion'),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Guardar lote e inventario'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true && context.mounted) {
      double p(TextEditingController c) =>
          double.tryParse(c.text.replaceAll(',', '.')) ?? 0;
      context.read<GestionGanaderaBloc>().add(
            RegistrarElaboracionQueseriaEvent(
              producto: producto,
              litrosLecheUsados: p(litrosCtrl),
              cantidadObtenida: p(obtenidaCtrl),
              costoLecheBs: p(costoLecheCtrl),
              costoCuajoCultivosBs: p(cuajoCtrl),
              costoSalIngredientesBs: p(salCtrl),
              costoEnvasesBs: p(envasesCtrl),
              costoManoObraBs: p(manoObraCtrl),
              costoEnergiaGasBs: p(energiaCtrl),
              mermasCantidad: p(mermasCtrl),
              precioVentaUnitarioBs: p(precioVentaCtrl),
              rendimientoConfigurado: p(rendCtrl),
              notas: notasCtrl.text,
            ),
          );
    }

    litrosCtrl.dispose();
    rendCtrl.dispose();
    obtenidaCtrl.dispose();
    mermasCtrl.dispose();
    costoLecheCtrl.dispose();
    cuajoCtrl.dispose();
    salCtrl.dispose();
    envasesCtrl.dispose();
    manoObraCtrl.dispose();
    energiaCtrl.dispose();
    precioVentaCtrl.dispose();
    notasCtrl.dispose();
  }

  Future<void> _registrarSalidaInventario(
    BuildContext context,
    ElaboracionQueseriaModel elab,
  ) async {
    final cantCtrl = TextEditingController(text: '1.0');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Venta / salida · ${elab.producto.etiqueta}'),
        content: TextField(
          controller: cantCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText:
                'Cantidad vendida (${elab.unidad}, disp. ${elab.inventarioDisponible.toStringAsFixed(1)})',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Descontar stock'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final cant = double.tryParse(cantCtrl.text.replaceAll(',', '.')) ?? 0;
      context.read<GestionGanaderaBloc>().add(
            DescontarInventarioQueseriaEvent(
              elaboracionId: elab.id,
              cantidadVendida: cant,
            ),
          );
    }
    cantCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
      builder: (context, state) {
        final lotes = state.elaboraciones;

        return Scaffold(
          backgroundColor: LactoColors.fondo,
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('fab_nueva_elaboracion'),
            heroTag: 'fab_queseria',
            onPressed: () => _abrirNuevaElaboracion(context),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo lote'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              const Text(
                'Quesería artesanal y derivados',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: LactoColors.textoPrincipal,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Queso criollo, queso fresco, yogurt y dulce de leche: costos reales, mermas e inventario.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: LactoColors.grisNeutro,
                ),
              ),
              const SizedBox(height: 12),
              if (lotes.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: LactoDecor.card(),
                  child: const Text(
                    'Aún no hay lotes de quesería registrados. Toca «Nuevo lote» para calcular costo unitario y margen real.',
                    style: TextStyle(fontSize: 13.5, color: LactoColors.grisNeutro),
                  ),
                )
              else
                for (final e in lotes) _buildLoteCard(context, e),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoteCard(BuildContext context, ElaboracionQueseriaModel e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  e.producto.etiqueta,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: LactoColors.terracotaSuave,
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  'Stock: ${e.inventarioDisponible.toStringAsFixed(1)} ${e.unidad}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.terracota,
                    fontFeatures: AppTheme.cifras,
                  ),
                ),
              ),
            ],
          ),
          Text(
            '${DateFormat('dd/MM/yyyy').format(e.fechaUtc.toLocal())} · ${e.litrosLecheUsados.toStringAsFixed(1)} L -> ${e.cantidadObtenida.toStringAsFixed(2)} ${e.unidad} (merma ${e.mermasCantidad.toStringAsFixed(1)} ${e.unidad})',
            style: const TextStyle(
              fontSize: 12,
              color: LactoColors.grisNeutro,
              fontFeatures: AppTheme.cifras,
            ),
          ),
          const Divider(height: 16),
          Row(
            children: [
              Expanded(
                child: _dato(
                  'Rendimiento real',
                  '${e.rendimientoRealLitrosPorUnidad.toStringAsFixed(2)} L/${e.unidad}',
                ),
              ),
              Expanded(
                child: _dato(
                  'Costo unitario',
                  'Bs ${e.costoUnitarioBs.toStringAsFixed(2)}/${e.unidad}',
                ),
              ),
              Expanded(
                child: _dato(
                  'Margen est.',
                  'Bs ${e.margenEstimadoBs.toStringAsFixed(2)}',
                  color: e.margenEstimadoBs >= 0
                      ? LactoColors.verdeProductivo
                      : LactoColors.error,
                ),
              ),
            ],
          ),
          if (e.inventarioDisponible > 0) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _registrarSalidaInventario(context, e),
                icon: const Icon(Icons.inventory_2_outlined, size: 17),
                label: const Text('Registrar venta / salida de inventario'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _dato(String label, String val, {Color color = LactoColors.textoPrincipal}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: LactoColors.grisNeutro),
        ),
        Text(
          val,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }
}
