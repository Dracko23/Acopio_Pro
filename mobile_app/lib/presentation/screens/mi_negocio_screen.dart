import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'cuaderno_screen.dart';
import 'package:flutter/material.dart';

import '../../data/services/comprobante_pdf_service.dart';
import '../../domain/models/entrega_con_calidad.dart';
import '../../domain/models/ganaderia_models.dart';
import '../../domain/repositories/importacion_repository.dart';
import 'acopiador/acopiador_ruta_screen.dart';
import 'acopio/productores_screen.dart';
import 'acopio/registros_screen.dart';
import 'planta/planta_queseria_screen.dart';
import 'productor/productor_gastos_screen.dart';
import 'productor/productor_hato_screen.dart';
import 'productor/productor_ordeno_screen.dart';
import 'productor/productor_pagos_screen.dart';

class MiNegocioScreen extends StatefulWidget {
  const MiNegocioScreen({
    super.key,
    required this.nombreFinca,
    required this.comprobanteService,
    required this.importacionRepository,
    required this.onNuevaRecepcion,
    required this.onGenerarBoleta,
    required this.onPrepararDeclaracion,
    required this.onConfigurarFinca,
    required this.initialArea,
    required this.onAreaChanged,
    this.productorIdRestringido,
  });

  final String nombreFinca;
  final ComprobantePdfService comprobanteService;
  final ImportacionRepository importacionRepository;
  final VoidCallback onNuevaRecepcion;
  final ValueChanged<EntregaConCalidad> onGenerarBoleta;
  final ValueChanged<RegistroOrdenoModel> onPrepararDeclaracion;
  final VoidCallback onConfigurarFinca;
  final int initialArea;
  final ValueChanged<int> onAreaChanged;

  /// Restringe el alcance de `Acopio` (`Productores`, `Ruta` y `Recepciones`)
  /// a una sola finca cuando el rol activo es Productor.
  final String? productorIdRestringido;

  @override
  State<MiNegocioScreen> createState() => _MiNegocioScreenState();
}

class _MiNegocioScreenState extends State<MiNegocioScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialArea.clamp(0, 3).toInt(),
    )..addListener(_notificarArea);
  }

  @override
  void didUpdateWidget(covariant MiNegocioScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = widget.initialArea.clamp(0, 3).toInt();
    if (target != _controller.index) _controller.animateTo(target);
  }

  void _notificarArea() {
    if (!_controller.indexIsChanging) {
      widget.onAreaChanged(_controller.index);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_notificarArea);
    _controller.dispose();
    super.dispose();
  }

  Widget _innerTabs(List<String> labels, List<Widget> pages,
          {int initialIndex = 0}) =>
      DefaultTabController(
        length: labels.length,
        initialIndex: initialIndex,
        child: Column(children: [
          Material(
            color: context.tono(Colors.white),
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [for (final label in labels) Tab(text: label)],
            ),
          ),
          Expanded(
            child: TabBarView(children: pages),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Material(
        color: context.tono(Colors.white),
        child: TabBar(
          controller: _controller,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Finca'),
            Tab(text: 'Acopio'),
            Tab(text: 'Transformar'),
            Tab(text: 'Dinero'),
          ],
        ),
      ),
      Expanded(
        child: TabBarView(
          controller: _controller,
          children: [
            _innerTabs(const [
              'Ordeño',
              'Ganado',
              'Sanidad'
            ], [
              ProductorOrdenoScreen(
                onCrearEntrega: widget.onPrepararDeclaracion,
                onConfigurarFinca: widget.onConfigurarFinca,
              ),
              const ProductorHatoScreen(),
              const ProductorHatoScreen(soloSanidad: true),
            ]),
            _innerTabs(const [
              'Ruta',
              'Recepciones',
              'Productores'
            ], [
              AcopiadorRutaScreen(
                productorIdRestringido: widget.productorIdRestringido,
              ),
              RegistrosScreen(
                onNuevaEntrega: widget.onNuevaRecepcion,
                onGenerarBoleta: widget.onGenerarBoleta,
                importacionRepository: widget.importacionRepository,
                productorIdRestringido: widget.productorIdRestringido,
              ),
              ProductoresScreen(
                productorIdRestringido: widget.productorIdRestringido,
              ),
            ]),
            PlantaQueseriaScreen(
              nombreFinca: widget.nombreFinca,
              comprobanteService: widget.comprobanteService,
            ),
            _innerTabs(const [
              'Gastos',
              'Cobros',
              'Balance'
            ], const [
              ProductorGastosScreen(),
              ProductorPagosScreen(),
              BalanceCampo(),
            ], initialIndex: 1),
          ],
        ),
      ),
    ]);
  }
}
