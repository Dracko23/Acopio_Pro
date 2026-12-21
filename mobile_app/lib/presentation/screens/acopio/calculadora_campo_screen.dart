import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

import '../../../domain/usecases/calculadora/calculadora_campo_usecase.dart';

class CalculadoraCampoScreen extends StatefulWidget {
  const CalculadoraCampoScreen({super.key, this.precioReferencia});

  final double? precioReferencia;

  @override
  State<CalculadoraCampoScreen> createState() => _CalculadoraCampoScreenState();
}

class _CalculadoraCampoScreenState extends State<CalculadoraCampoScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  final _litros = TextEditingController(text: '100');
  final _precio = TextEditingController();
  final _bono = TextEditingController(text: '0');
  final _descuento = TextEditingController(text: '0');
  final _litrosQueso = TextEditingController(text: '100');
  final _rendimiento = TextEditingController(text: '9');
  final _precioQueso = TextEditingController(text: '45');
  final _precioLeche = TextEditingController();
  final _a = TextEditingController();
  final _b = TextEditingController();
  String _operador = '+';

  @override
  void initState() {
    super.initState();
    _precio.text = widget.precioReferencia?.toStringAsFixed(2) ?? '';
    _precioLeche.text = widget.precioReferencia?.toStringAsFixed(2) ?? '';
  }

  @override
  void dispose() {
    _tabs.dispose();
    for (final c in [
      _litros,
      _precio,
      _bono,
      _descuento,
      _litrosQueso,
      _rendimiento,
      _precioQueso,
      _precioLeche,
      _a,
      _b,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double _n(TextEditingController c) =>
      double.tryParse(c.text.replaceAll(',', '.')) ?? 0;

  Widget _campo(String label, TextEditingController controller,
      {String? sufijo}) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(labelText: label, suffixText: sufijo),
    );
  }

  Widget _resultado(String titulo, String valor, {String? detalle}) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: LactoColors.azulTinta,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo,
              style: const TextStyle(color: LactoColors.textoSobreOscuroSuave)),
          const SizedBox(height: 4),
          Text(valor,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w800)),
          if (detalle != null) ...[
            const SizedBox(height: 4),
            Text(detalle,
                style:
                    const TextStyle(color: LactoColors.textoSobreOscuroSuave)),
          ],
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(children: [
          Material(
            color: context.tono(Colors.white),
            child: TabBar(
              controller: _tabs,
              isScrollable: true,
              tabs: const [
                Tab(text: 'Pago de leche'),
                Tab(text: 'Rendimiento'),
                Tab(text: 'Cuenta rápida'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(controller: _tabs, children: [
              ListView(padding: const EdgeInsets.all(16), children: [
                const Text('Calcula el monto de una entrega',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _campo('Litros', _litros, sufijo: 'L'),
                const SizedBox(height: 10),
                _campo('Precio acordado', _precio, sufijo: 'Bs/L'),
                const SizedBox(height: 10),
                _campo('Bonificación', _bono, sufijo: 'Bs'),
                const SizedBox(height: 10),
                _campo('Descuento', _descuento, sufijo: 'Bs'),
                const SizedBox(height: 16),
                Builder(builder: (_) {
                  try {
                    final r = CalculadoraCampoUseCase.calcularPago(
                      litros: _n(_litros),
                      precioPorLitroBs: _n(_precio),
                      bonificacionBs: _n(_bono),
                      descuentoBs: _n(_descuento),
                    );
                    return _resultado(
                        'Total estimado', 'Bs ${r.totalBs.toStringAsFixed(2)}');
                  } on ArgumentError catch (e) {
                    return Text(e.message.toString());
                  }
                }),
              ]),
              ListView(padding: const EdgeInsets.all(16), children: [
                const Text('Compara queso y leche cruda',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _campo('Leche a procesar', _litrosQueso, sufijo: 'L'),
                const SizedBox(height: 10),
                _campo('Rendimiento', _rendimiento, sufijo: 'L/kg'),
                const SizedBox(height: 10),
                _campo('Precio de venta', _precioQueso, sufijo: 'Bs/kg'),
                const SizedBox(height: 10),
                _campo('Precio de leche', _precioLeche, sufijo: 'Bs/L'),
                const SizedBox(height: 16),
                Builder(builder: (_) {
                  try {
                    final r = CalculadoraCampoUseCase.calcularQueso(
                      litrosLeche: _n(_litrosQueso),
                      litrosPorKilo: _n(_rendimiento),
                      precioVentaPorKiloBs: _n(_precioQueso),
                      precioLechePorLitroBs: _n(_precioLeche),
                    );
                    return _resultado(
                      'Rendimiento estimado',
                      '${r.kilosEstimados.toStringAsFixed(2)} kg',
                      detalle:
                          'Diferencia bruta frente a vender leche: Bs ${r.diferenciaBrutaBs.toStringAsFixed(2)}',
                    );
                  } on ArgumentError catch (e) {
                    return Text(e.message.toString());
                  }
                }),
              ]),
              ListView(padding: const EdgeInsets.all(16), children: [
                const Text('Operaciones sencillas para el día',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: _campo('Primer número', _a)),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _operador,
                    items: ['+', '−', '×', '÷']
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) => setState(() => _operador = v ?? '+'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _campo('Segundo número', _b)),
                ]),
                const SizedBox(height: 18),
                Builder(builder: (_) {
                  final a = _n(_a);
                  final b = _n(_b);
                  final value = switch (_operador) {
                    '+' => a + b,
                    '−' => a - b,
                    '×' => a * b,
                    _ => b == 0 ? double.nan : a / b,
                  };
                  return _resultado(
                      'Resultado',
                      value.isFinite
                          ? value.toStringAsFixed(2)
                          : 'No se puede dividir entre cero');
                }),
              ]),
            ]),
          ),
        ]),
      );
}
