import '../../widgets/captura_campo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../../data/services/comprobante_pdf_service.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 3 (Tab 2): Taller de Quesería Artesanal (Queso criollo, Queso fresco,
/// Yogurt y Dulce de leche) con insumos reales, mermas, inventario y costo unitario.
class PlantaQueseriaScreen extends StatelessWidget {
  const PlantaQueseriaScreen({
    super.key,
    this.nombreFinca = 'Finca local',
    this.comprobanteService,
  });

  final String nombreFinca;
  final ComprobantePdfService? comprobanteService;

  Future<void> _abrirNuevaElaboracion(BuildContext context) async {
    final res = await showModalBottomSheet<_ElaboracionFormResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NuevaElaboracionModal(context
          .read<GestionGanaderaBloc>()
          .state
          .ordenosProductorActivo
          .where((o) => o.libres > 0)
          .toList()),
    );

    if (res != null && context.mounted) {
      context.read<GestionGanaderaBloc>().add(
            RegistrarElaboracionQueseriaEvent(
              producto: res.producto,
              origenOrdenoId: res.origen,
              litrosLecheUsados: res.litros,
              cantidadObtenida: res.obtenida,
              costoLecheBs: res.costoLeche,
              costoCuajoCultivosBs: res.cuajo,
              costoSalIngredientesBs: res.sal,
              costoEnvasesBs: res.envases,
              costoManoObraBs: res.manoObra,
              costoEnergiaGasBs: res.energia,
              mermasCantidad: res.mermas,
              precioVentaUnitarioBs: res.precioVenta,
              rendimientoConfigurado: res.rendimiento,
              notas: res.notas,
            ),
          );
    }
  }

  Future<void> _registrarSalidaInventario(
    BuildContext context,
    ElaboracionQueseriaModel elab,
  ) async {
    final cant = await showDialog<double>(
      context: context,
      builder: (_) => _SalidaInventarioDialog(elab: elab),
    );
    if (cant != null && context.mounted) {
      context.read<GestionGanaderaBloc>().add(
            DescontarInventarioQueseriaEvent(
              elaboracionId: elab.id,
              cantidadVendida: cant,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
      builder: (context, state) {
        final lotes = state.elaboraciones;

        return Scaffold(
          backgroundColor: context.tono(LactoColors.fondo),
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
              Text(
                'Quesería artesanal y derivados',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.textoPrincipal),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Queso criollo, queso fresco, yogurt y dulce de leche: costos reales, mermas e inventario.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: context.tono(LactoColors.grisNeutro),
                ),
              ),
              const SizedBox(height: 12),
              if (lotes.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: LactoDecor.card(context),
                  child: Text(
                    'Aún no hay lotes de quesería registrados. Toca «Nuevo lote» para calcular costo unitario y margen real.',
                    style: TextStyle(
                        fontSize: 13.5,
                        color: context.tono(LactoColors.grisNeutro)),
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
      decoration: LactoDecor.card(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FotoLocal('producto:${e.id}', 'Foto del producto'),
          Row(
            children: [
              Expanded(
                child: Text(
                  e.producto.etiqueta,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: context.tono(LactoColors.textoPrincipal),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: context.tono(LactoColors.terracotaSuave),
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  'Stock: ${e.inventarioDisponible.toStringAsFixed(1)} ${e.unidad}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: context.tono(LactoColors.terracota),
                    fontFeatures: AppTheme.cifras,
                  ),
                ),
              ),
            ],
          ),
          Text(
            '${DateFormat('dd/MM/yyyy').format(e.fechaUtc.toLocal())} · ${e.litrosLecheUsados.toStringAsFixed(1)} L -> ${e.cantidadObtenida.toStringAsFixed(2)} ${e.unidad} (merma ${e.mermasCantidad.toStringAsFixed(1)} ${e.unidad})',
            style: TextStyle(
              fontSize: 12,
              color: context.tono(LactoColors.grisNeutro),
              fontFeatures: AppTheme.cifras,
            ),
          ),
          const Divider(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: width,
                    child: _dato(
                      'Rendimiento real',
                      '${e.rendimientoRealLitrosPorUnidad.toStringAsFixed(2)} L/${e.unidad}',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _dato(
                      'Costo unitario',
                      'Bs ${e.costoUnitarioBs.toStringAsFixed(2)}/${e.unidad}',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _dato(
                      'Venta / unidad',
                      'Bs ${e.precioVentaUnitarioBs.toStringAsFixed(2)}/${e.unidad}',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 12, runSpacing: 10, children: [
            SizedBox(
              width: 142,
              child: _dato(
                'Margen por unidad',
                'Bs ${e.margenUnitarioBs.toStringAsFixed(2)}/${e.unidad}',
                color: e.margenUnitarioBs >= 0
                    ? context.tono(LactoColors.verdeFuncional)
                    : context.tono(LactoColors.rojoAlerta),
              ),
            ),
            SizedBox(
              width: 142,
              child: _dato(
                'Resultado del lote',
                'Bs ${e.resultadoLoteBs.toStringAsFixed(2)}',
                color: e.resultadoLoteBs >= 0
                    ? context.tono(LactoColors.verdeFuncional)
                    : context.tono(LactoColors.rojoAlerta),
              ),
            ),
          ]),
          if (comprobanteService != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _abrirBoleta(context, e),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('Generar Boleta PDF'),
              ),
            ),
          ],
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

  Future<void> _abrirBoleta(
    BuildContext context,
    ElaboracionQueseriaModel lote,
  ) async {
    final service = comprobanteService;
    if (service == null) return;
    final bytes = await service.generarBoletaQueseria(
      lote,
      nombreFinca: nombreFinca,
    );
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Boleta de lote lista',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await service.imprimir(bytes,
                        nombreArchivo: 'lote_${lote.id}.pdf');
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  icon: const Icon(Icons.print_outlined),
                  label: const Text('Imprimir'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    await service.guardarOCompartir(bytes,
                        nombreArchivo: 'lote_${lote.id}.pdf');
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  icon: const Icon(Icons.ios_share_rounded),
                  label: const Text('Guardar / compartir'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _dato(String label, String val, {Color? color}) {
    return Builder(builder: (context) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              color: context.tono(LactoColors.piedra),
            ),
          ),
          Text(
            val,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color ?? context.tono(LactoColors.textoPrincipal),
              fontFeatures: AppTheme.cifras,
            ),
          ),
        ],
      );
    });
  }
}

class _ElaboracionFormResult {
  const _ElaboracionFormResult({
    required this.producto,
    this.origen,
    required this.litros,
    required this.rendimiento,
    required this.obtenida,
    required this.mermas,
    required this.costoLeche,
    required this.cuajo,
    required this.sal,
    required this.envases,
    required this.manoObra,
    required this.energia,
    required this.precioVenta,
    required this.notas,
  });

  final TipoDerivadoLacteo producto;
  final String? origen;
  final double litros;
  final double rendimiento;
  final double obtenida;
  final double mermas;
  final double costoLeche;
  final double cuajo;
  final double sal;
  final double envases;
  final double manoObra;
  final double energia;
  final double precioVenta;
  final String notas;
}

class _NuevaElaboracionModal extends StatefulWidget {
  const _NuevaElaboracionModal(this.ordenos);
  final List<RegistroOrdenoModel> ordenos;

  @override
  State<_NuevaElaboracionModal> createState() => _NuevaElaboracionModalState();
}

class _NuevaElaboracionModalState extends State<_NuevaElaboracionModal> {
  TipoDerivadoLacteo _producto = TipoDerivadoLacteo.quesoCriollo;
  String? _origen;
  final _litrosCtrl = TextEditingController();
  late final TextEditingController _rendCtrl;
  final _obtenidaCtrl = TextEditingController();
  final _mermasCtrl = TextEditingController();
  final _costoLecheCtrl = TextEditingController();
  final _cuajoCtrl = TextEditingController();
  final _salCtrl = TextEditingController();
  final _envasesCtrl = TextEditingController();
  final _manoObraCtrl = TextEditingController();
  final _energiaCtrl = TextEditingController();
  final _precioVentaCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _rendCtrl = TextEditingController(
      text: _producto.rendimientoRefLitrosPorUnidad.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _litrosCtrl.dispose();
    _rendCtrl.dispose();
    _obtenidaCtrl.dispose();
    _mermasCtrl.dispose();
    _costoLecheCtrl.dispose();
    _cuajoCtrl.dispose();
    _salCtrl.dispose();
    _envasesCtrl.dispose();
    _manoObraCtrl.dispose();
    _energiaCtrl.dispose();
    _precioVentaCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  void _recalcular() {
    final litros = double.tryParse(_litrosCtrl.text.replaceAll(',', '.')) ?? 0;
    final rend = double.tryParse(_rendCtrl.text.replaceAll(',', '.')) ?? 1;
    if (litros > 0 && rend > 0) {
      _obtenidaCtrl.text = (litros / rend).toStringAsFixed(2);
    }
  }

  double _p(TextEditingController c) =>
      double.tryParse(c.text.replaceAll(',', '.')) ?? 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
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
            Text(
              'Los rendimientos (L/unidad) son configurables según tu medición real de taller.',
              style: TextStyle(
                  fontSize: 12, color: context.tono(LactoColors.grisNeutro)),
            ),
            const SizedBox(height: 12),
            const _FormSectionTitle('1', 'Leche y rendimiento'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: '',
                decoration:
                    const InputDecoration(labelText: 'Origen de la leche'),
                items: [
                  const DropdownMenuItem(
                      value: '', child: Text('Compra externa')),
                  for (final o in widget.ordenos)
                    DropdownMenuItem(
                        value: o.id,
                        child: Text(
                            '${DateFormat('dd/MM HH:mm').format(o.fechaUtc.toLocal())} · ${o.libres} L libres'))
                ],
                onChanged: (id) {
                  final o = widget.ordenos.where((o) => o.id == id).firstOrNull;
                  _origen = o?.id;
                  _litrosCtrl.text = o?.libres.toString() ?? '';
                }),
            const SizedBox(height: 12),
            DropdownButtonFormField<TipoDerivadoLacteo>(
              isExpanded: true,
              initialValue: _producto,
              decoration: const InputDecoration(labelText: 'Derivado lácteo'),
              items: TipoDerivadoLacteo.values
                  .map(
                    (p) => DropdownMenuItem(value: p, child: Text(p.etiqueta)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() {
                    _producto = v;
                    _rendCtrl.text =
                        v.rendimientoRefLitrosPorUnidad.toStringAsFixed(1);
                    _recalcular();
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
                    controller: _litrosCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(_recalcular),
                    decoration:
                        const InputDecoration(labelText: 'Leche usada (L) *'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _rendCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(_recalcular),
                    decoration: InputDecoration(
                      labelText: 'Rend. ref. (L/${_producto.unidad})',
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
                    controller: _obtenidaCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Obtenido (${_producto.unidad}) *',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const Key('ques_merma_field'),
                    controller: _mermasCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Mermas (${_producto.unidad})',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const _FormSectionTitle('2', 'Costos y precio de venta'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _costoLecheCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Costo leche (Bs)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _cuajoCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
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
                    controller: _salCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Sal/ingred. (Bs)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _envasesCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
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
                    controller: _manoObraCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Mano obra (Bs)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _energiaCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Gas/energía (Bs)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('ques_precio_venta_field'),
              controller: _precioVentaCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Precio de venta (Bs/${_producto.unidad}) *',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notasCtrl,
              decoration: const InputDecoration(labelText: 'Notas del lote'),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('btn_guardar_elaboracion'),
                onPressed: () {
                  Navigator.of(context).pop(
                    _ElaboracionFormResult(
                      producto: _producto,
                      origen: _origen,
                      litros: _p(_litrosCtrl),
                      rendimiento: _p(_rendCtrl),
                      obtenida: _p(_obtenidaCtrl),
                      mermas: _p(_mermasCtrl),
                      costoLeche: _p(_costoLecheCtrl),
                      cuajo: _p(_cuajoCtrl),
                      sal: _p(_salCtrl),
                      envases: _p(_envasesCtrl),
                      manoObra: _p(_manoObraCtrl),
                      energia: _p(_energiaCtrl),
                      precioVenta: _p(_precioVentaCtrl),
                      notas: _notasCtrl.text,
                    ),
                  );
                },
                child: const Text('Guardar lote e inventario'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SalidaInventarioDialog extends StatefulWidget {
  const _SalidaInventarioDialog({required this.elab});
  final ElaboracionQueseriaModel elab;

  @override
  State<_SalidaInventarioDialog> createState() =>
      _SalidaInventarioDialogState();
}

class _SalidaInventarioDialogState extends State<_SalidaInventarioDialog> {
  final _cantCtrl = TextEditingController(text: '1.0');

  @override
  void dispose() {
    _cantCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Venta / salida · ${widget.elab.producto.etiqueta}'),
      content: TextField(
        controller: _cantCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText:
              'Cantidad vendida (${widget.elab.unidad}, disp. ${widget.elab.inventarioDisponible.toStringAsFixed(1)})',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            final cant =
                double.tryParse(_cantCtrl.text.replaceAll(',', '.')) ?? 0;
            Navigator.of(context).pop(cant);
          },
          child: const Text('Descontar stock'),
        ),
      ],
    );
  }
}

class _FormSectionTitle extends StatelessWidget {
  const _FormSectionTitle(this.number, this.title);
  final String number;
  final String title;

  @override
  Widget build(BuildContext context) => Row(children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: context.tono(LactoColors.azulTintaSuave),
          child: Text(number,
              style: TextStyle(
                  color: context.tono(LactoColors.azulTinta),
                  fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: 9),
        Text(title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      ]);
}
