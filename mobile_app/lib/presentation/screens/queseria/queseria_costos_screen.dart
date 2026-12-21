import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/queseria_costos_models.dart';
import '../../../domain/repositories/queseria_repository.dart';
import '../../../domain/usecases/queseria/calculador_queseria_costos_usecase.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_state.dart';

/// Pestaña 4: Taller de Quesería Artesanal & Hoja de Costos por Litro (Tarija).
///
/// Reemplaza el cuestionario escolar por 2 herramientas diarias reales:
/// A) Calculadora de transformación a Queso Criollo / Chaqueño y Yogurt con
///    bitácora local offline en SQLite (`bitacora_queseria`).
/// B) Simulador de Hoja de Costos Lecheros (`Bs/L`) frente al precio de planta.
class QueseriaCostosScreen extends StatefulWidget {
  const QueseriaCostosScreen({
    super.key,
    required this.queseriaRepository,
  });

  final QueseriaRepository queseriaRepository;

  @override
  State<QueseriaCostosScreen> createState() => _QueseriaCostosScreenState();
}

class _QueseriaCostosScreenState extends State<QueseriaCostosScreen> {
  int _vistaActiva = 0; // 0 = Quesería/Yogurt, 1 = Costos Bs/L

  // Estado Herramienta A (Quesería)
  final _litrosCtrl = TextEditingController(text: '90');
  final _precioVentaCtrl = TextEditingController(text: '42.0');
  ProductoDerivadoLacteo _producto = ProductoDerivadoLacteo.quesoCriollo;
  String _razaSeleccionada = 'Holstein';
  bool _guardando = false;
  List<LoteTransformacionModel> _bitacora = const [];

  // Estado Herramienta B (Costos por vaca / día en Tarija)
  double _forrajeDiaBs = 24.0;
  double _balanceadoDiaBs = 16.0;
  double _sanidadSalesDiaBs = 5.5;
  double _manoObraServiciosDiaBs = 9.0;
  double _litrosVacaDia = 11.5;
  double _precioPlantaBs =
      CalculadorQueseriaCostosUseCase.tarifaNegociadaPlantaBs;

  static const _razas = [
    'Holstein',
    'Jersey',
    'Criollo Tarijeño',
    'Pardo Suizo',
  ];

  @override
  void initState() {
    super.initState();
    _cargarBitacora();
  }

  @override
  void dispose() {
    _litrosCtrl.dispose();
    _precioVentaCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarBitacora() async {
    try {
      final lista = await widget.queseriaRepository.getBitacoraTransformacion();
      if (!mounted) return;
      setState(() => _bitacora = lista);
    } catch (_) {}
  }

  Future<void> _guardarLote(ResultadoCalculoQueseria calculo) async {
    if (calculo.litrosEntrada <= 0) return;
    setState(() => _guardando = true);
    try {
      await widget.queseriaRepository.guardarLoteTransformacion(calculo);
      final lista = await widget.queseriaRepository.getBitacoraTransformacion();
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _bitacora = lista;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Lote guardado en bitácora local: ${calculo.cantidadObtenida.toStringAsFixed(1)} ${calculo.unidad} de ${calculo.producto.nombre}.',
            ),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Quesería y Costos'),
            const SizedBox(height: 2),
            Text(
              'Valor agregado artesanal y punto de equilibrio (Bs/L)',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                color: context.tono(LactoColors.textoSecundario),
              ),
            ),
          ],
        ),
      ),
      body: BlocBuilder<AcopioBloc, AcopioState>(
        builder: (context, acopioState) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              SegmentedButton<int>(
                key: const Key('queseria_mode_selector'),
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor:
                      context.tono(LactoColors.valleOscuro),
                  selectedForegroundColor: context.tono(Colors.white),
                  backgroundColor: context.tono(LactoColors.superficie),
                  foregroundColor: context.tono(LactoColors.textoPrincipal),
                  side: BorderSide(color: context.tono(LactoColors.borde)),
                ),
                segments: const [
                  ButtonSegment<int>(
                    value: 0,
                    icon: Icon(Icons.soup_kitchen_outlined, size: 17),
                    label: Text('Queso y Yogurt'),
                  ),
                  ButtonSegment<int>(
                    value: 1,
                    icon: Icon(Icons.calculate_outlined, size: 17),
                    label: Text('Costos Bs/L'),
                  ),
                ],
                selected: {_vistaActiva},
                onSelectionChanged: (sel) =>
                    setState(() => _vistaActiva = sel.first),
              ),
              const SizedBox(height: 14),
              if (_vistaActiva == 0)
                _buildCalculadoraQueseria(acopioState)
              else
                _buildSimuladorCostos(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCalculadoraQueseria(AcopioState acopioState) {
    final litros = double.tryParse(_litrosCtrl.text.replaceAll(',', '.')) ?? 0;
    final precioVenta =
        double.tryParse(_precioVentaCtrl.text.replaceAll(',', '.')) ??
            _producto.precioVentaDefectoBs;

    final calculo = CalculadorQueseriaCostosUseCase.calcularTransformacion(
      litrosDisponibles: litros,
      producto: _producto,
      precioVentaUnitarioBs: precioVenta,
      razaHato: _razaSeleccionada,
    );

    final litrosDisponiblesHoy = acopioState.totalLitrosQueseriaArtesanal > 0
        ? acopioState.totalLitrosQueseriaArtesanal
        : acopioState.totalLitrosAceptados;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tarjeta de entrada de parámetros
        Container(
          padding: const EdgeInsets.all(16),
          decoration: LactoDecor.card(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Calculadora de rendimiento quesero',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.textoPrincipal),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Evalúa al instante si conviene transformar leche a queso criollo/chaqueño o yogurt frente a vender leche cruda.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  color: context.tono(LactoColors.textoSecundario),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('queseria_litros_field'),
                      controller: _litrosCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Litros disponibles (L)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const Key('queseria_precio_field'),
                      controller: _precioVentaCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Precio (Bs/${_producto.unidad})',
                      ),
                    ),
                  ),
                ],
              ),
              if (litrosDisponiblesHoy > 0) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _litrosCtrl.text =
                            litrosDisponiblesHoy.toStringAsFixed(1);
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.water_drop_outlined, size: 15),
                    label: Text(
                      'Usar litros del acopio (${litrosDisponiblesHoy.toStringAsFixed(1)} L)',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              DropdownButtonFormField<ProductoDerivadoLacteo>(
                key: const Key('queseria_producto_dropdown'),
                isExpanded: true,
                initialValue: _producto,
                decoration: const InputDecoration(
                  labelText: 'Producto artesanal derivado',
                ),
                items: ProductoDerivadoLacteo.values
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(
                          '${p.nombre} (${p.descripcionRendimiento})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _producto = v;
                    _precioVentaCtrl.text =
                        v.precioVentaDefectoBs.toStringAsFixed(1);
                  });
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _razaSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Raza del hato (ajusta sólidos/rendimiento)',
                ),
                items: _razas
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _razaSeleccionada = v);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Tarjeta de resultados económicos
        Container(
          padding: const EdgeInsets.all(16),
          decoration: LactoDecor.heroValle(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Producción estimada',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 11.5,
                            color: LactoColors.textoSobreOscuroSuave,
                          ),
                        ),
                        Text(
                          '${calculo.cantidadObtenida.toStringAsFixed(2)} ${calculo.unidad}',
                          key: const Key('queseria_resultado_cantidad'),
                          style: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontFeatures: AppTheme.cifras,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Ganancia neta',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11.5,
                          color: LactoColors.textoSobreOscuroSuave,
                        ),
                      ),
                      Text(
                        'Bs ${calculo.gananciaNetaBs.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFeatures: AppTheme.cifras,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _resItemOscuro(
                      'Ingreso bruto',
                      'Bs ${calculo.ingresoBrutoBs.toStringAsFixed(2)}',
                    ),
                  ),
                  Expanded(
                    child: _resItemOscuro(
                      'Cuajo/Sal/Insumos',
                      'Bs ${calculo.costoInsumosBs.toStringAsFixed(2)}',
                    ),
                  ),
                  Expanded(
                    child: _resItemOscuro(
                      'Suero útil',
                      '${calculo.litrosSuero.toStringAsFixed(1)} L',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: calculo.gananciaExtraVsCrudaBs >= 0
                      ? context.tono(LactoColors.verdeFuncional)
                      : context.tono(LactoColors.cobre),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  calculo.gananciaExtraVsCrudaBs >= 0
                      ? '+Bs ${calculo.gananciaExtraVsCrudaBs.toStringAsFixed(2)} extra frente a vender leche cruda (Bs ${calculo.precioLecheCrudaRefBs.toStringAsFixed(2)}/L)'
                      : 'Bs ${calculo.gananciaExtraVsCrudaBs.toStringAsFixed(2)} vs. leche cruda: revisa precio de venta',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFeatures: AppTheme.cifras,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('btn_guardar_lote_queseria'),
            onPressed:
                _guardando || litros <= 0 ? null : () => _guardarLote(calculo),
            icon: _guardando
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_outlined, size: 18),
            label:
                const Text('Guardar lote de transformación en bitácora local'),
          ),
        ),
        if (_bitacora.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            'Registro de quesería',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: context.tono(LactoColors.textoPrincipal),
            ),
          ),
          const SizedBox(height: 8),
          for (final item in _bitacora.take(5))
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: LactoDecor.card(context),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productoNombre,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: context.tono(LactoColors.textoPrincipal),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.litrosUsados.toStringAsFixed(1)} L -> ${item.cantidadObtenida.toStringAsFixed(2)} ${item.unidad} · ${DateFormat('dd/MM HH:mm').format(item.fechaUtc.toLocal())}',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 11.5,
                            color: context.tono(LactoColors.textoSecundario),
                            fontFeatures: AppTheme.cifras,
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
                        'Bs ${item.gananciaNetaBs.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: context.tono(LactoColors.acentoTexto),
                          fontFeatures: AppTheme.cifras,
                        ),
                      ),
                      Text(
                        '${item.gananciaExtraVsCrudaBs >= 0 ? '+' : ''}Bs ${item.gananciaExtraVsCrudaBs.toStringAsFixed(0)} vs cruda',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 10.5,
                          color: context.tono(LactoColors.cobre),
                          fontFeatures: AppTheme.cifras,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildSimuladorCostos() {
    final res = CalculadorQueseriaCostosUseCase.calcularCostoPorLitro(
      costoForrajeDiaBs: _forrajeDiaBs,
      costoBalanceadoDiaBs: _balanceadoDiaBs,
      costoSanidadSalesDiaBs: _sanidadSalesDiaBs,
      costoManoObraServiciosDiaBs: _manoObraServiciosDiaBs,
      litrosPorVacaDia: _litrosVacaDia,
      precioPlantaBs: _precioPlantaBs,
    );

    final Color bgEstado = res.estaEnPerdida
        ? context.tono(LactoColors.errorSuave)
        : res.margenAjustado
            ? context.tono(LactoColors.cobreSuave)
            : context.tono(LactoColors.verdeSuave);
    final Color fgEstado = res.estaEnPerdida
        ? context.tono(LactoColors.error)
        : res.margenAjustado
            ? context.tono(LactoColors.cobre)
            : context.tono(LactoColors.acentoTexto);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Resumen de punto de equilibrio
        Container(
          padding: const EdgeInsets.all(16),
          decoration: LactoDecor.card(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Costo real por litro',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12,
                            color: context.tono(LactoColors.textoSecundario),
                          ),
                        ),
                        Text(
                          'Bs ${res.costoPorLitroBs.toStringAsFixed(2)} / L',
                          key: const Key('costos_resultado_bs_l'),
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: context.tono(LactoColors.textoPrincipal),
                            fontFeatures: AppTheme.cifras,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Margen neto',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12,
                          color: context.tono(LactoColors.textoSecundario),
                        ),
                      ),
                      Text(
                        '${res.margenNetoPorLitroBs >= 0 ? '+' : ''}Bs ${res.margenNetoPorLitroBs.toStringAsFixed(2)} / L',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: fgEstado,
                          fontFeatures: AppTheme.cifras,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration:
                    LactoDecor.banner(fondo: bgEstado, acento: fgEstado),
                child: Text(
                  res.estaEnPerdida
                      ? 'Alerta de déficit: la finca pierde Bs ${res.margenNetoPorLitroBs.abs().toStringAsFixed(2)}/L al precio de planta (Bs ${res.precioPlantaBs.toStringAsFixed(2)}/L). Conviene negociar tarifa o derivar a quesería.'
                      : res.margenAjustado
                          ? 'Margen ajustado (gasto diario Bs ${res.gastoTotalVacaDiaBs.toStringAsFixed(2)}/vaca). Optimiza forraje o agrega valor en queso.'
                          : 'Operación rentable: margen positivo de Bs ${res.margenNetoPorLitroBs.toStringAsFixed(2)}/L (gasto diario Bs ${res.gastoTotalVacaDiaBs.toStringAsFixed(2)}/vaca).',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fgEstado,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Sliders de costos diarios por vaca
        Container(
          padding: const EdgeInsets.all(16),
          decoration: LactoDecor.card(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gastos diarios por vaca en ordeño (Tarija)',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.textoPrincipal),
                ),
              ),
              const SizedBox(height: 8),
              _sliderCosto(
                label: 'Forraje / Alfalfa / Silo',
                valor: _forrajeDiaBs,
                unidad: 'Bs/día',
                min: 5,
                max: 50,
                onChanged: (v) => setState(() => _forrajeDiaBs = v),
              ),
              _sliderCosto(
                label: 'Alimento balanceado',
                valor: _balanceadoDiaBs,
                unidad: 'Bs/día',
                min: 0,
                max: 45,
                onChanged: (v) => setState(() => _balanceadoDiaBs = v),
              ),
              _sliderCosto(
                label: 'Sanidad veterinaria y sales',
                valor: _sanidadSalesDiaBs,
                unidad: 'Bs/día',
                min: 1,
                max: 20,
                onChanged: (v) => setState(() => _sanidadSalesDiaBs = v),
              ),
              _sliderCosto(
                label: 'Mano de obra, agua y energía',
                valor: _manoObraServiciosDiaBs,
                unidad: 'Bs/día',
                min: 2,
                max: 25,
                onChanged: (v) => setState(() => _manoObraServiciosDiaBs = v),
              ),
              const Divider(height: 18),
              _sliderCosto(
                label: 'Producción promedio por vaca',
                valor: _litrosVacaDia,
                unidad: 'L/día',
                min: 5,
                max: 25,
                onChanged: (v) => setState(() => _litrosVacaDia = v),
              ),
              _sliderCosto(
                label: 'Precio pagado por planta (EBA/PIL)',
                valor: _precioPlantaBs,
                unidad: 'Bs/L',
                min: 3.0,
                max: 7.0,
                divisions: 40,
                onChanged: (v) => setState(() => _precioPlantaBs = v),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sliderCosto({
    required String label,
    required double valor,
    required String unidad,
    required double min,
    required double max,
    int? divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: context.tono(LactoColors.textoPrincipal),
                ),
              ),
            ),
            Text(
              '${valor.toStringAsFixed(unidad == 'Bs/L' ? 2 : 1)} $unidad',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.valleOscuro),
                fontFeatures: AppTheme.cifras,
              ),
            ),
          ],
        ),
        Slider(
          value: valor.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions ?? ((max - min) * 2).round(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _resItemOscuro(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 10.5,
            color: LactoColors.maiz,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }
}
