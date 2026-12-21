import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/usecases/aprende/simulador_ganadero_usecase.dart';

/// Perfil 4: «Aprende y comienza» — Espacio educativo independiente sin requerir
/// datos productivos previos (14 guías prácticas, glosario interactivo y simulador Bs.).
class AprendeScreen extends StatefulWidget {
  const AprendeScreen({
    super.key,
    required this.subTabIndex,
  });

  /// 0 = 14 Guías prácticas, 1 = Glosario interactivo, 2 = Simulador de inicio (Bs.)
  final int subTabIndex;

  @override
  State<AprendeScreen> createState() => _AprendeScreenState();
}

class _AprendeScreenState extends State<AprendeScreen> {
  String _categoriaGuia = 'Todas';
  String _busquedaGlosario = '';

  // Parámetros del Simulador financiero de inicio
  double _numeroAnimales = 6;
  double _vacasEnProduccion = 4;
  double _litrosVacaDia = 11.0;
  double _precioVentaBs = 3.90;
  double _costoAlimentacionDia = 26.0;
  double _otrosGastosMes = 650.0;

  @override
  Widget build(BuildContext context) {
    return switch (widget.subTabIndex) {
      1 => _buildGlosario(),
      2 => _buildSimulador(),
      _ => _buildGuias(),
    };
  }

  Widget _buildGuias() {
    final categorias = <String>{
      'Todas',
      for (final g in SimuladorGanaderoUseCase.guiasPracticas) g.categoria,
    }.toList();

    final filtradas = _categoriaGuia == 'Todas'
        ? SimuladorGanaderoUseCase.guiasPracticas
        : SimuladorGanaderoUseCase.guiasPracticas
            .where((g) => g.categoria == _categoriaGuia)
            .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Text(
          'Aprende y comienza en la ganadería',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: context.tono(LactoColors.textoPrincipal),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '14 guías prácticas offline con fuentes referenciales, pensadas para empezar con orden.',
          style: TextStyle(
              fontSize: 12.5, color: context.tono(LactoColors.grisNeutro)),
        ),
        const SizedBox(height: 10),

        // Nota veterinaria obligatoria
        Container(
          key: const Key('aprende_aviso_veterinario'),
          padding: const EdgeInsets.all(12),
          decoration: LactoDecor.banner(
            fondo: context.tono(LactoColors.terracotaSuave),
            acento: context.tono(LactoColors.terracota),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.medical_information_outlined,
                size: 18,
                color: context.tono(LactoColors.terracota),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  SimuladorGanaderoUseCase.avisoVeterinarioObligatorio,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    height: 1.35,
                    color: context.tono(LactoColors.textoPrincipal),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categorias.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final cat = categorias[idx];
              return ChoiceChip(
                label: Text(cat),
                selected: _categoriaGuia == cat,
                onSelected: (_) => setState(() => _categoriaGuia = cat),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        for (final g in filtradas)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: LactoDecor.card(context),
            child: ExpansionTile(
              tilePadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              shape: const Border(),
              title: Text(
                '${g.numero}. ${g.titulo}',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.textoPrincipal),
                ),
              ),
              subtitle: Text(
                '${g.categoria} · Revisión ${g.fechaRevision}',
                style: TextStyle(
                  fontSize: 11.5,
                  color: context.tono(LactoColors.grisNeutro),
                ),
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    g.resumen,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: context.tono(LactoColors.textoPrincipal),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final paso in g.pasosClave)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '• ',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: context.tono(LactoColors.verdeOscuro),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            paso,
                            style:
                                const TextStyle(fontSize: 12.5, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Fuente: ${g.fuenteReferencial}',
                    style: TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: context.tono(LactoColors.grisNeutro),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildGlosario() {
    final q = _busquedaGlosario.trim().toLowerCase();
    final items = q.isEmpty
        ? SimuladorGanaderoUseCase.glosario
        : SimuladorGanaderoUseCase.glosario
            .where(
              (t) =>
                  t.termino.toLowerCase().contains(q) ||
                  t.definicion.toLowerCase().contains(q),
            )
            .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        const Text(
          'Glosario ganadero y lechero',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Términos clave explicados en lenguaje sencillo para el día a día en finca y quesería.',
          style: TextStyle(
              fontSize: 12.5, color: context.tono(LactoColors.grisNeutro)),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('glosario_search_field'),
          onChanged: (v) => setState(() => _busquedaGlosario = v),
          decoration: const InputDecoration(
            hintText: 'Buscar término (ej. CMT, calostro, cuajada)...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        for (final t in items)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: LactoDecor.card(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.termino,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: context.tono(LactoColors.verdeOscuro),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t.definicion,
                  style: const TextStyle(fontSize: 13, height: 1.35),
                ),
                const SizedBox(height: 6),
                Text(
                  'En campo: ${t.ejemploEnCampo}',
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: context.tono(LactoColors.grisNeutro),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSimulador() {
    final vacasClamped = _vacasEnProduccion.clamp(0.0, _numeroAnimales);
    final res = SimuladorGanaderoUseCase.simularEmprendimiento(
      numeroAnimales: _numeroAnimales.round(),
      vacasEnProduccion: vacasClamped.round(),
      litrosPorVacaDia: _litrosVacaDia,
      precioVentaBsLitro: _precioVentaBs,
      costoAlimentacionVacaDiaBs: _costoAlimentacionDia,
      otrosGastosMensualesBs: _otrosGastosMes,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        const Text(
          'Simulador de inicio (Bs.)',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Estima inversión inicial, ingresos, gastos mensuales y punto de equilibrio antes de invertir.',
          style: TextStyle(
              fontSize: 12.5, color: context.tono(LactoColors.grisNeutro)),
        ),
        const SizedBox(height: 12),

        // Tarjeta de resultados
        Container(
          padding: const EdgeInsets.all(16),
          decoration: LactoDecor.heroValle(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Resultado mensual estimado',
                style: TextStyle(
                    fontSize: 12, color: LactoColors.textoSobreOscuroSuave),
              ),
              Text(
                '${res.resultadoMensualEstimadoBs >= 0 ? '+' : ''}Bs ${res.resultadoMensualEstimadoBs.toStringAsFixed(2)} / mes',
                key: const Key('simulador_resultado_mensual'),
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFeatures: AppTheme.cifras,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _simStat(
                      'Inversión est.',
                      'Bs ${res.inversionInicialEstimadaBs.toStringAsFixed(0)}',
                    ),
                  ),
                  Expanded(
                    child: _simStat(
                      'Ingresos / mes',
                      'Bs ${res.ingresosMensualesEstimadosBs.toStringAsFixed(0)}',
                    ),
                  ),
                  Expanded(
                    child: _simStat(
                      'Gastos / mes',
                      'Bs ${res.gastosMensualesEstimadosBs.toStringAsFixed(0)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: res.esRentable
                      ? context.tono(LactoColors.verdeProductivo)
                      : context.tono(LactoColors.terracota),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  res.esRentable
                      ? 'Costo est. Bs ${res.costoPorLitroEstimadoBs.toStringAsFixed(2)}/L · Recuperación estimada en ${res.mesesPuntoEquilibrio} meses.'
                      : 'Con estos valores el proyecto opera en pérdida (costo Bs ${res.costoPorLitroEstimadoBs.toStringAsFixed(2)}/L). Ajusta alimentación, litros/vaca o precio.',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Sliders configurables
        Container(
          padding: const EdgeInsets.all(14),
          decoration: LactoDecor.card(context),
          child: Column(
            children: [
              _slider(
                'Total de animales en finca',
                _numeroAnimales,
                'cabezas',
                1,
                30,
                29,
                (v) => setState(() {
                  _numeroAnimales = v;
                  if (_vacasEnProduccion > v) _vacasEnProduccion = v;
                }),
              ),
              _slider(
                'Vacas en producción',
                vacasClamped,
                'vacas',
                0,
                _numeroAnimales,
                _numeroAnimales.round().clamp(1, 30),
                (v) => setState(() => _vacasEnProduccion = v),
              ),
              _slider(
                'Litros promedio por vaca al día',
                _litrosVacaDia,
                'L/día',
                5,
                25,
                40,
                (v) => setState(() => _litrosVacaDia = v),
              ),
              _slider(
                'Precio de venta estimado',
                _precioVentaBs,
                'Bs/L',
                3.0,
                6.5,
                35,
                (v) => setState(() => _precioVentaBs = v),
              ),
              _slider(
                'Alimentación por vaca al día',
                _costoAlimentacionDia,
                'Bs/día',
                10,
                55,
                45,
                (v) => setState(() => _costoAlimentacionDia = v),
              ),
              _slider(
                'Otros gastos mensuales (sanidad/agua)',
                _otrosGastosMes,
                'Bs/mes',
                100,
                3000,
                29,
                (v) => setState(() => _otrosGastosMes = v),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _simStat(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: LactoColors.maiz),
        ),
        Text(
          val,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }

  Widget _slider(
    String label,
    double valor,
    String unidad,
    double min,
    double max,
    int divisions,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w500),
              ),
            ),
            Text(
              '${valor.toStringAsFixed(unidad == 'Bs/L' ? 2 : (unidad == 'L/día' ? 1 : 0))} $unidad',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.verdeOscuro),
                fontFeatures: AppTheme.cifras,
              ),
            ),
          ],
        ),
        Slider(
          value: valor.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions < 1 ? 1 : divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
