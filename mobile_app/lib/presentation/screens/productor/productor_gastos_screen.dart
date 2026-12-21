import 'package:flutter/material.dart';
import '../../widgets/borrador_campo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

Future<void> abrirFormularioGasto(
  BuildContext context,
  String productorId, {
  double? inicial,
  String concepto = '',
  bool Function()? autorizado,
}) async {
  final res = await showModalBottomSheet<_GastoFormResult>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _GastoModalForm(productorId, inicial, concepto),
  );
  if (res == null || !context.mounted) return;
  if (autorizado != null && !autorizado()) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('La cuenta cambió. No se guardó la operación.')));
    return;
  }
  context.read<GestionGanaderaBloc>().add(
        RegistrarGastoEvent(
          productorId: productorId,
          fechaUtc: res.fecha.toUtc(),
          categoria: res.categoria,
          descripcion: res.descripcion,
          montoBs: res.montoBs,
        ),
      );
}

/// Perfil 1 (Tab 4): Gastos reales del ganado por 10 categorías y costo real Bs/L.
class ProductorGastosScreen extends StatelessWidget {
  const ProductorGastosScreen({super.key});

  Future<void> _abrirNuevoGasto(
    BuildContext context,
    String productorId,
  ) async {
    await abrirFormularioGasto(context, productorId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
      builder: (context, state) {
        final productorId = state.productorActivoId ?? '';
        final gastos = state.gastosProductorActivo;
        final res = state.resumenProductor;

        return Scaffold(
          backgroundColor: context.tono(LactoColors.fondo),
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
              Text(
                'Gastos del ganado y costo por litro',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.textoPrincipal),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Incluye alimentación, forraje, transporte/diésel y sanidad para medir tu margen real.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: context.tono(LactoColors.grisNeutro),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: LactoDecor.card(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _cifra(
                            'Gasto registrado (mes)',
                            'Bs ${res.gastosRegistradosBs.toStringAsFixed(2)}',
                            context.tono(LactoColors.terracota),
                          ),
                        ),
                        Expanded(
                          child: _cifra(
                            'Costo real registrado / L',
                            res.tieneCostoRegistrado
                                ? 'Bs ${res.costoRealPorLitroRegistradoBs!.toStringAsFixed(2)}'
                                : 'Requiere ordeños',
                            context.tono(LactoColors.azulTinta),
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
                            context.tono(LactoColors.textoPrincipal),
                          ),
                        ),
                        Expanded(
                          child: _cifra(
                            'Resultado neto estimado',
                            'Bs ${res.resultadoNetoEstimadoBs.toStringAsFixed(2)}',
                            res.resultadoNetoEstimadoBs >= 0
                                ? context.tono(LactoColors.verdeFuncional)
                                : context.tono(LactoColors.rojoAlerta),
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
                  decoration: LactoDecor.card(context),
                  child: Text(
                    'No hay gastos registrados todavía. Anota balanceado, forraje, sanidad o transporte/combustible para conocer tu costo real por litro.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13.5,
                      color: context.tono(LactoColors.grisNeutro),
                    ),
                  ),
                )
              else
                for (final g in gastos)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: LactoDecor.card(context),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                g.categoria.etiqueta,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.tono(LactoColors.terracota),
                                ),
                              ),
                              Text(
                                g.descripcion,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      context.tono(LactoColors.textoPrincipal),
                                ),
                              ),
                              Text(
                                DateFormat('dd/MM/yyyy')
                                    .format(g.fechaUtc.toLocal()),
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 11.5,
                                  color: context.tono(LactoColors.grisNeutro),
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
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: context.tono(LactoColors.textoPrincipal),
                                fontFeatures: AppTheme.cifras,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Eliminar gasto',
                              onPressed: () => context
                                  .read<GestionGanaderaBloc>()
                                  .add(EliminarGastoEvent(g.id)),
                              icon: Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: context.tono(LactoColors.grisNeutro),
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

class _GastoFormResult {
  const _GastoFormResult({
    required this.categoria,
    required this.fecha,
    required this.descripcion,
    required this.montoBs,
  });

  final CategoriaGastoGanadero categoria;
  final DateTime fecha;
  final String descripcion;
  final double montoBs;
}

class _GastoModalForm extends StatefulWidget {
  const _GastoModalForm(this.finca, this.inicial, this.concepto);
  final double? inicial;
  final String concepto;
  final String finca;

  @override
  State<_GastoModalForm> createState() => _GastoModalFormState();
}

class _GastoModalFormState extends State<_GastoModalForm>
    with BorradorCampo<_GastoModalForm> {
  DateTime fecha = DateTime.now();
  String? error;
  @override
  void initState() {
    super.initState();
    if (widget.inicial != null) {
      _montoCtrl.text = widget.inicial.toString();
      _descCtrl.text = widget.concepto;
    }
    recuperar('gasto:${widget.finca}',
        {'monto': _montoCtrl, 'descripcion': _descCtrl});
  }

  @override
  Map<String, String> extras() =>
      {'fecha': fecha.toIso8601String(), 'categoria': _categoria.codigo};
  @override
  void aplicarExtras(Map<String, String> datos) {
    fecha = DateTime.tryParse(datos['fecha'] ?? '') ?? fecha;
    _categoria = CategoriaGastoGanadero.fromCodigo(datos['categoria'] ?? '');
  }

  Future<void> seleccionarDia() async {
    final hoy = DateTime.now();
    final d = await showDatePicker(
        context: context,
        initialDate: fecha,
        firstDate: DateTime(1990),
        lastDate: hoy);
    if (!mounted || d == null) return;
    final h = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(fecha));
    if (!mounted || h == null) return;
    final valor = DateTime(d.year, d.month, d.day, h.hour, h.minute);
    if (valor.isAfter(DateTime.now())) {
      setState(() => error = 'La fecha del gasto está en el futuro.');
      return;
    }
    setState(() {
      fecha = valor;
      error = null;
    });
    anotar();
  }

  final _descCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  CategoriaGastoGanadero _categoria = CategoriaGastoGanadero.alimentoBalanceado;

  @override
  void dispose() {
    _descCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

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
            Text(
              'Registrar gasto de la finca',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 12),
            aviso,
            TextButton.icon(
                onPressed: seleccionarDia,
                icon: const Icon(Icons.event_outlined),
                label: Text(DateFormat('dd/MM/yyyy · HH:mm').format(fecha))),
            DropdownButtonFormField<CategoriaGastoGanadero>(
              key: ValueKey(_categoria),
              isExpanded: true,
              initialValue: _categoria,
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
                if (v != null) {
                  setState(() => _categoria = v);
                  anotar();
                }
              },
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('gasto_descripcion_field'),
              controller: _descCtrl,
              decoration: const InputDecoration(
                labelText: '¿En qué se gastó? *',
                hintText: 'Ej. Balanceado, alfalfa, diésel o flete',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('gasto_monto_field'),
              controller: _montoCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Monto en Bolivianos (Bs) *',
                hintText: 'Ej. 480.00',
              ),
            ),
            const SizedBox(height: 14),
            if (error != null)
              Semantics(
                  liveRegion: true,
                  child: Text(error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error))),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('btn_guardar_gasto'),
                onPressed: () {
                  final monto =
                      double.tryParse(_montoCtrl.text.replaceAll(',', '.')) ??
                          0;
                  if (!monto.isFinite ||
                      monto <= 0 ||
                      _descCtrl.text.trim().length < 2) {
                    setState(() => error =
                        'Describe el gasto e indica un monto mayor a cero.');
                    return;
                  }
                  Navigator.of(context).pop(
                    _GastoFormResult(
                      fecha: fecha,
                      categoria: _categoria,
                      descripcion: _descCtrl.text,
                      montoBs: monto,
                    ),
                  );
                },
                child: const Text('Guardar gasto'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
