import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/services/clima_service.dart';
import '../../../data/services/comprobante_pdf_service.dart';
import '../../../data/services/noticias_agro_service.dart';
import '../../../domain/models/clima_agro_model.dart';
import '../../../domain/models/configuracion_inicial_model.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../../domain/models/perfil_usuario.dart';
import '../../../domain/repositories/acopio_repository.dart';
import '../../../domain/repositories/gestion_ganadera_repository.dart';
import '../../../domain/repositories/importacion_repository.dart';
import '../../../domain/repositories/queseria_repository.dart';
import '../../../domain/repositories/sincronizacion_repository.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';
import '../../widgets/perfil_header_bar.dart';
import '../acopiador/acopiador_ruta_screen.dart';
import '../aprende/aprende_screen.dart';
import '../ecosistema/asistente_rural_screen.dart';
import '../ecosistema/comunidad_rural_screen.dart';
import '../ecosistema/mis_documentos_screen.dart';
import '../ecosistema/territorio_recursos_screen.dart';
import '../planta/planta_queseria_screen.dart';
import '../productor/productor_gastos_screen.dart';
import '../productor/productor_hato_screen.dart';
import '../productor/productor_ordeno_screen.dart';
import '../productor/productor_pagos_screen.dart';
import '../sincronizacion/sincronizacion_screen.dart';
import 'calculadora_campo_screen.dart';
import 'entrega_form_screen.dart';
import 'inicio_rapido_screen.dart';
import 'noticias_agro_screen.dart';
import 'registros_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.acopioRepository,
    required this.gestionRepository,
    required this.importacionRepository,
    required this.queseriaRepository,
    required this.crearSincronizacionService,
    required this.climaService,
    required this.noticiasService,
    required this.comprobanteService,
  });

  final AcopioRepository acopioRepository;
  final GestionGanaderaRepository gestionRepository;
  final ImportacionRepository importacionRepository;
  final QueseriaRepository queseriaRepository;
  final SincronizacionRepository Function() crearSincronizacionService;
  final ClimaService climaService;
  final NoticiasAgroService noticiasService;
  final ComprobantePdfService comprobanteService;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  static const _setupKey = 'lactoruta.setup.complete.v1';
  static const _nameKey = 'lactoruta.setup.finca.v1';
  static const _municipalityKey = 'lactoruta.setup.municipio.v1';
  static const _priceKey = 'lactoruta.setup.precio.v1';
  static const _producerKey = 'lactoruta.setup.productor.v1';

  final _tabs = const [
    _Section('Inicio', Icons.home_outlined, Icons.home_rounded),
    _Section('Mi Finca', Icons.agriculture_outlined, Icons.agriculture_rounded),
    _Section(
        'Acopio', Icons.local_shipping_outlined, Icons.local_shipping_rounded),
    _Section('Quesería', Icons.storefront_outlined, Icons.storefront_rounded),
    _Section('Más', Icons.grid_view_outlined, Icons.grid_view_rounded),
  ];

  bool _loading = true;
  bool _connected = true;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  ConfiguracionInicialModel? _config;
  int _section = 0;
  final Map<int, int> _subTabs = {1: 0, 2: 0};
  String? _morePage;
  late Future<ClimaAgroModel> _weather;

  @override
  void initState() {
    super.initState();
    _watchConnectivity();
    _abrirAplicacion();
  }

  Future<void> _watchConnectivity() async {
    try {
      final connectivity = Connectivity();
      final current = await connectivity.checkConnectivity();
      if (mounted) {
        setState(() => _connected =
            current.any((result) => result != ConnectivityResult.none));
      }
      _connectivitySubscription = connectivity.onConnectivityChanged.listen(
        (results) {
          if (!mounted) return;
          setState(() => _connected =
              results.any((result) => result != ConnectivityResult.none));
        },
      );
    } catch (_) {
      // En pruebas sin plugin se mantiene una interfaz operativa.
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _abrirAplicacion() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      ConfiguracionInicialModel? config;
      final complete = prefs.getBool(_setupKey) ?? false;
      if (complete) {
        config = ConfiguracionInicialModel(
          nombreFinca: prefs.getString(_nameKey) ?? 'Mi finca',
          municipio: prefs.getString(_municipalityKey) ?? 'San Lorenzo',
          precioReferenciaBs: prefs.getDouble(_priceKey) ?? 3.8,
          productorId: prefs.getString(_producerKey),
        );
      } else {
        final stored = await widget.gestionRepository.getConfiguracionPerfil();
        if (stored.modoOperacion == ModoOperacion.demo) {
          await widget.gestionRepository.activarModoRealLimpio();
        }
        final producers = await widget.acopioRepository.getProductores();
        if (producers.isNotEmpty) {
          final producer = producers.firstWhere(
            (p) => p.id == stored.productorActivoId,
            orElse: () => producers.first,
          );
          config = ConfiguracionInicialModel(
            nombreFinca: producer.nombreCompleto,
            municipio: producer.comunidad,
            precioReferenciaBs: 3.8,
            productorId: producer.id,
          );
          await _guardarPreferencias(prefs, config);
        }
      }
      if (!mounted) return;
      setState(() {
        _config = config;
        _loading = false;
      });
      if (config != null) _aplicarConfiguracion(config);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo abrir la finca: $error')),
      );
    }
  }

  Future<void> _guardarPreferencias(
    SharedPreferences prefs,
    ConfiguracionInicialModel config,
  ) async {
    await prefs.setBool(_setupKey, true);
    await prefs.setString(_nameKey, config.nombreFinca);
    await prefs.setString(_municipalityKey, config.municipio);
    await prefs.setDouble(_priceKey, config.precioReferenciaBs);
    if (config.productorId != null) {
      await prefs.setString(_producerKey, config.productorId!);
    }
  }

  Future<void> _completarInicio(ConfiguracionInicialModel input) async {
    final productorId = await widget.acopioRepository.inicializarPrimeraFinca(
      nombreFinca: input.nombreFinca,
      municipio: input.municipio,
    );
    final config = ConfiguracionInicialModel(
      nombreFinca: input.nombreFinca,
      municipio: input.municipio,
      precioReferenciaBs: input.precioReferenciaBs,
      productorId: productorId,
    );
    final prefs = await SharedPreferences.getInstance();
    await _guardarPreferencias(prefs, config);
    await widget.gestionRepository.guardarConfiguracionPerfil(
      perfil: PerfilUsuario.productor,
      modo: ModoOperacion.real,
      productorActivoId: productorId,
    );
    if (!mounted) return;
    setState(() => _config = config);
    _aplicarConfiguracion(config);
  }

  void _aplicarConfiguracion(ConfiguracionInicialModel config) {
    final ganaderia = context.read<GestionGanaderaBloc>();
    if (config.productorId != null) {
      ganaderia.add(CambiarProductorActivoEvent(config.productorId!));
    }
    ganaderia.add(const CambiarPerfilActivoEvent(PerfilUsuario.productor));
    ganaderia.add(const CargarGestionGanaderaEvent());
    context.read<AcopioBloc>().add(const CargarAcopioEvent());
    _weather = widget.climaService.obtenerClima(config.municipio);
  }

  void _irASeccion(int section, {int? subTab}) {
    setState(() {
      _section = section;
      _morePage = null;
      if (subTab != null && (section == 1 || section == 2)) {
        _subTabs[section] = subTab;
      }
    });
    final perfil = switch (section) {
      2 => PerfilUsuario.acopiador,
      3 => PerfilUsuario.plantaQueseria,
      4 => PerfilUsuario.ecosistemaRural,
      _ => PerfilUsuario.productor,
    };
    context.read<GestionGanaderaBloc>().add(CambiarPerfilActivoEvent(perfil));
  }

  Future<void> _abrirNuevaEntrega() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const EntregaFormScreen()),
    );
  }

  Future<void> _abrirBoletaEntrega(EntregaConCalidad? entrega) async {
    if (entrega == null || _config == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Todavía no hay una entrega para generar la boleta.'),
      ));
      return;
    }
    final bytes = await widget.comprobanteService.generarBoletaAcopio(
      entrega,
      nombreFinca: _config!.nombreFinca,
    );
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Boleta de acopio lista',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
                '${entrega.codigoLoteTrazabilidad} · ${entrega.cantidadLitros.toStringAsFixed(1)} L'),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await widget.comprobanteService.imprimir(bytes,
                        nombreArchivo:
                            'boleta_acopio_${entrega.codigoLoteTrazabilidad}.pdf');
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
                    await widget.comprobanteService.guardarOCompartir(bytes,
                        nombreArchivo:
                            'boleta_acopio_${entrega.codigoLoteTrazabilidad}.pdf');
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

  void _abrirAlertas(AcopioState acopio, GestionGanaderaState ganaderia) {
    final alerts = <({String title, String detail, IconData icon, int tab})>[];
    if (acopio.totalRechazadas > 0) {
      alerts.add((
        title: '${acopio.totalRechazadas} entregas rechazadas',
        detail: 'Revisa la calidad y el motivo registrado.',
        icon: Icons.report_gmailerrorred_outlined,
        tab: 2
      ));
    }
    if (acopio.totalSinEnviar > 0) {
      alerts.add((
        title: '${acopio.totalSinEnviar} registros por enviar',
        detail: 'Quedaron guardados en este equipo.',
        icon: Icons.cloud_upload_outlined,
        tab: 4
      ));
    }
    if (ganaderia.resumenProductor.dineroPendienteCobroBs > 0) {
      alerts.add((
        title: 'Tienes un saldo por cobrar',
        detail:
            'Bs ${ganaderia.resumenProductor.dineroPendienteCobroBs.toStringAsFixed(2)} pendiente.',
        icon: Icons.account_balance_wallet_outlined,
        tab: 2
      ));
    }
    if (ganaderia.proximasActividadesSanitarias.isNotEmpty) {
      alerts.add((
        title: 'Calendario sanitario',
        detail:
            '${ganaderia.proximasActividadesSanitarias.length} actividades próximas para el hato.',
        icon: Icons.vaccines_outlined,
        tab: 1
      ));
    }
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * .72),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 6, 4, 12),
                child: Text('Centro de alertas',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ),
              if (alerts.isEmpty)
                const _AlertCard(
                    icon: Icons.check_circle_outline,
                    title: 'Todo está en orden',
                    detail: 'Aquí verás pendientes y avisos de tu finca.'),
              for (final alert in alerts)
                _AlertCard(
                  icon: alert.icon,
                  title: alert.title,
                  detail: alert.detail,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _irASeccion(alert.tab, subTab: alert.tab == 2 ? 2 : 2);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openMore(String page) => setState(() => _morePage = page);

  Future<void> _onSearch(String query) async {
    if (query.trim().isEmpty) return;
    _irASeccion(2, subTab: 1);
    context.read<AcopioBloc>().add(BuscarEntregasEvent(query));
  }

  Widget _buildBody({required bool desktop}) {
    final config = _config!;
    if (_section == 0) {
      return _InicioDashboard(
        config: config,
        clima: _weather,
        onActualizarClima: () => setState(() =>
            _weather = widget.climaService.obtenerClima(config.municipio)),
        onOrdeno: () => _irASeccion(1, subTab: 0),
        onEntrega: _abrirNuevaEntrega,
        onCalculadora: () => _openMore('calculadora'),
        onBoleta: (entrega) => _abrirBoletaEntrega(entrega),
        onAlertas: _abrirAlertas,
      );
    }
    if (_section == 1) {
      return _SubSectionFrame(
        title: 'Mi Finca',
        labels: const ['Ordeño', 'Ganado', 'Sanidad', 'Gastos'],
        selected: _subTabs[1] ?? 0,
        onSelected: (index) => setState(() => _subTabs[1] = index),
        children: const [
          ProductorOrdenoScreen(),
          ProductorHatoScreen(),
          ProductorHatoScreen(),
          ProductorGastosScreen(),
        ],
      );
    }
    if (_section == 2) {
      return _SubSectionFrame(
        title: 'Acopio',
        labels: const ['Ruta', 'Entregas', 'Cuentas por cobrar'],
        selected: _subTabs[2] ?? 0,
        onSelected: (index) => setState(() => _subTabs[2] = index),
        children: [
          const AcopiadorRutaScreen(),
          RegistrosScreen(
            onNuevaEntrega: _abrirNuevaEntrega,
            onGenerarBoleta: _abrirBoletaEntrega,
            importacionRepository: widget.importacionRepository,
          ),
          const ProductorPagosScreen(),
        ],
      );
    }
    if (_section == 3) {
      return PlantaQueseriaScreen(
        nombreFinca: config.nombreFinca,
        comprobanteService: widget.comprobanteService,
      );
    }
    if (_morePage != null) return _moreBody(_morePage!);
    return _MasGrid(
      onOpen: _openMore,
      onSync: () => _openMore('sync'),
    );
  }

  Widget _moreBody(String page) {
    final title = switch (page) {
      'calculadora' => 'Calculadora de campo',
      'noticias' => 'Noticias y comunidad',
      'comunidad' => 'Comunidad rural',
      'documentos' => 'Trámites y documentos',
      'aprende' => 'Capacitación',
      'territorio' => 'Territorio y recursos',
      'asistente' => 'Asistente rural',
      _ => 'Más herramientas',
    };
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Row(children: [
          IconButton(
              onPressed: () => setState(() => _morePage = null),
              icon: const Icon(Icons.arrow_back)),
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800))),
        ]),
      ),
      Expanded(
        child: switch (page) {
          'calculadora' => CalculadoraCampoScreen(
              precioReferencia: _config?.precioReferenciaBs ?? 3.8),
          'noticias' => NoticiasAgroScreen(service: widget.noticiasService),
          'comunidad' => const ComunidadRuralScreen(),
          'documentos' => const MisDocumentosScreen(),
          'aprende' => const AprendeScreen(subTabIndex: 0),
          'territorio' => const TerritorioRecursosScreen(),
          'asistente' => const AsistenteRuralScreen(),
          'sync' => SincronizacionScreen(
              crearServicio: widget.crearSincronizacionService),
          _ => const SizedBox.shrink(),
        },
      ),
    ]);
  }

  Widget _sidebar() => Container(
        width: 236,
        color: const Color(0xFF17324A),
        child: SafeArea(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 18, 24),
              child: Row(children: [
                const Icon(Icons.agriculture_rounded,
                    color: Color(0xFFD9A441), size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('LactoRuta Tarija',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16)),
                        Text(_config?.municipio ?? 'Valle Central',
                            style: const TextStyle(
                                color: Color(0xFFCBD6DC), fontSize: 12)),
                      ]),
                ),
              ]),
            ),
            for (var i = 0; i < _tabs.length; i++)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                child: _NavItem(
                  section: _tabs[i],
                  selected: i == _section,
                  onTap: () => _irASeccion(i),
                ),
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(children: [
                  Icon(
                    _connected
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_off_outlined,
                    color: const Color(0xFFD9A441),
                    size: 19,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: BlocBuilder<AcopioBloc, AcopioState>(
                      builder: (context, state) => Text(
                        !_connected
                            ? 'Sin señal · Guardado en el equipo'
                            : state.totalSinEnviar > 0
                                ? 'Pendiente de envío'
                                : 'Datos al día',
                        style: const TextStyle(
                            color: Color(0xFFE4EBEF),
                            fontSize: 11,
                            height: 1.3),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      );

  Widget _topBar({required bool desktop}) =>
      BlocBuilder<AcopioBloc, AcopioState>(
        builder: (context, acopio) {
          if (!desktop) {
            return PerfilHeaderBar(
              titulo: _tabs[_section].label,
              municipio: _config?.municipio ?? 'Tarija',
              alertas: acopio.totalSinEnviar + acopio.totalRechazadas,
              onAbrirAlertas: () => _abrirAlertas(
                  acopio, context.read<GestionGanaderaBloc>().state),
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 1120;
              return Container(
                height: 76,
                padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 26),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE3E8E4)),
                  ),
                ),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      onSubmitted: _onSearch,
                      decoration: InputDecoration(
                        hintText: compact
                            ? 'Buscar…'
                            : 'Buscar finca, productor o lote…',
                        prefixIcon: const Icon(Icons.search_rounded),
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFFF6F8F6),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE3E8E4)),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: compact ? 6 : 18),
                  FutureBuilder<ClimaAgroModel>(
                    future: _weather,
                    builder: (context, snapshot) {
                      final label = snapshot.hasData
                          ? compact
                              ? '${snapshot.data!.temperaturaC.toStringAsFixed(0)}°'
                              : '${snapshot.data!.temperaturaC.toStringAsFixed(0)}° · ${_config!.municipio}'
                          : compact
                              ? 'Clima'
                              : 'Clima local';
                      return Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 8 : 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F8F6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.wb_sunny_outlined,
                              color: Color(0xFFD9A441), size: 16),
                          if (!compact) ...[
                            const SizedBox(width: 5),
                            Text(label,
                                style: const TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.w700)),
                          ],
                        ]),
                      );
                    },
                  ),
                  SizedBox(width: compact ? 2 : 10),
                  if (compact)
                    Tooltip(
                      message: !_connected
                          ? 'Sin señal · Guardado en el equipo'
                          : acopio.totalSinEnviar > 0
                              ? 'Pendiente de envío'
                              : 'Datos al día',
                      child: Icon(
                        !_connected
                            ? Icons.cloud_off_outlined
                            : acopio.totalSinEnviar > 0
                                ? Icons.cloud_upload_outlined
                                : Icons.cloud_done_outlined,
                        color: !_connected
                            ? const Color(0xFF5A6B75)
                            : acopio.totalSinEnviar > 0
                                ? const Color(0xFF9B711F)
                                : const Color(0xFF287A55),
                      ),
                    )
                  else
                    _ConnectionBadge(
                      pending: acopio.totalSinEnviar,
                      connected: _connected,
                    ),
                  if (compact)
                    IconButton.filled(
                      tooltip: 'Nuevo registro',
                      onPressed: _abrirNuevaEntrega,
                      style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFC66A43),
                          foregroundColor: Colors.white),
                      icon: const Icon(Icons.add_rounded),
                    )
                  else ...[
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _abrirNuevaEntrega,
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFC66A43)),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Nuevo registro'),
                    ),
                  ],
                  IconButton(
                    tooltip: 'Centro de alertas',
                    onPressed: () => _abrirAlertas(
                        acopio, context.read<GestionGanaderaBloc>().state),
                    icon: Badge(
                      isLabelVisible: acopio.totalSinEnviar > 0 ||
                          acopio.totalRechazadas > 0,
                      child: const Icon(Icons.notifications_none_rounded),
                    ),
                  ),
                ]),
              );
            },
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          backgroundColor: Color(0xFFF6F8F6),
          body: Center(child: CircularProgressIndicator()));
    }
    if (_config == null) {
      return InicioRapidoScreen(onGuardar: _completarInicio);
    }

    return LayoutBuilder(builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 960;
      final content = BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
        builder: (context, state) => Column(children: [
          _topBar(desktop: desktop),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1480),
                child: _buildBody(desktop: desktop),
              ),
            ),
          ),
        ]),
      );

      return Scaffold(
        backgroundColor: const Color(0xFFF6F8F6),
        body: desktop
            ? Row(children: [_sidebar(), Expanded(child: content)])
            : content,
        bottomNavigationBar: desktop
            ? null
            : NavigationBar(
                key: const Key('unified_bottom_navigation'),
                selectedIndex: _section,
                onDestinationSelected: _irASeccion,
                destinations: [
                  for (final tab in _tabs)
                    NavigationDestination(
                      icon: Icon(tab.icon),
                      selectedIcon: Icon(tab.activeIcon),
                      label: tab.label,
                    ),
                ],
              ),
      );
    });
  }
}

class _Section {
  const _Section(this.label, this.icon, this.activeIcon);
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _SubSectionFrame extends StatelessWidget {
  const _SubSectionFrame({
    required this.title,
    required this.labels,
    required this.selected,
    required this.onSelected,
    required this.children,
  });

  final String title;
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (var i = 0; i < labels.length; i++)
                  ButtonSegment(value: i, label: Text(labels[i])),
              ],
              selected: {selected.clamp(0, labels.length - 1)},
              onSelectionChanged: (set) => onSelected(set.first),
            ),
          ),
        ),
        Expanded(child: IndexedStack(index: selected, children: children)),
      ]);
}

class _InicioDashboard extends StatelessWidget {
  const _InicioDashboard({
    required this.config,
    required this.clima,
    required this.onActualizarClima,
    required this.onOrdeno,
    required this.onEntrega,
    required this.onCalculadora,
    required this.onBoleta,
    required this.onAlertas,
  });

  final ConfiguracionInicialModel config;
  final Future<ClimaAgroModel> clima;
  final VoidCallback onActualizarClima;
  final VoidCallback onOrdeno;
  final VoidCallback onEntrega;
  final VoidCallback onCalculadora;
  final ValueChanged<EntregaConCalidad?> onBoleta;
  final void Function(AcopioState, GestionGanaderaState) onAlertas;

  bool _esHoy(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<AcopioBloc, AcopioState>(
        builder: (context, acopio) =>
            BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
          builder: (context, ganaderia) {
            final ordenos = ganaderia.ordenosProductorActivo
                .where((o) => _esHoy(o.fechaUtc))
                .toList();
            final entregas = acopio.entregas
                .where((e) => _esHoy(e.fechaHoraEntrega))
                .toList();
            final litros = ordenos.fold<double>(0, (sum, o) => sum + o.litros);
            final estimado = litros * config.precioReferenciaBs;
            final cobrado = ganaderia.liquidacionesProductorActivo
                .where((l) => _esHoy(l.fechaEntregaUtc))
                .fold<double>(0, (sum, l) => sum + l.totalPagadoBs);
            final pendiente = ganaderia.resumenProductor.dineroPendienteCobroBs;
            final activity = <_Activity>[];
            for (final o in ordenos) {
              activity.add(_Activity(
                  o.fechaUtc,
                  'Ordeño ${o.turno.etiqueta}',
                  '${o.litros.toStringAsFixed(1)} L registrados',
                  Icons.water_drop_outlined));
            }
            for (final e in entregas) {
              activity.add(_Activity(
                  e.fechaHoraEntrega,
                  'Entrega · ${e.productorNombre}',
                  '${e.cantidadLitros.toStringAsFixed(1)} L · ${e.estadoOperativo.etiqueta}',
                  Icons.local_shipping_outlined));
            }
            activity.sort((a, b) => b.date.compareTo(a.date));
            final latest = entregas.isEmpty
                ? null
                : (entregas
                      ..sort((a, b) =>
                          b.fechaHoraEntrega.compareTo(a.fechaHoraEntrega)))
                    .first;

            return ListView(
              key: const Key('home_unified_dashboard'),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: [
                Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Buen día, ${config.nombreFinca}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF25333B))),
                          Text(
                              '${config.municipio} · ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
                              style: const TextStyle(color: Color(0xFF5A6B75))),
                        ]),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => onAlertas(acopio, ganaderia),
                    icon: Badge(
                      isLabelVisible:
                          acopio.totalSinEnviar + acopio.totalRechazadas > 0,
                      label: Text(
                          '${acopio.totalSinEnviar + acopio.totalRechazadas}'),
                      child: const Icon(Icons.notifications_none_rounded),
                    ),
                  ),
                ]),
                const SizedBox(height: 14),
                _ClimaCard(clima: clima, onRefresh: onActualizarClima),
                const SizedBox(height: 12),
                _HeroMetrics(
                  litros: litros,
                  estimado: estimado,
                  cobrado: cobrado,
                  pendiente: pendiente,
                ),
                const SizedBox(height: 18),
                const Text('Accesos rápidos',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 9),
                LayoutBuilder(builder: (context, constraints) {
                  final count = constraints.maxWidth < 420 ? 2 : 4;
                  return GridView.count(
                    crossAxisCount: count,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: count == 2 ? 2.8 : 1.7,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: [
                      _QuickAccess(
                          'Ordeño', Icons.water_drop_outlined, onOrdeno),
                      _QuickAccess(
                          'Entrega', Icons.local_shipping_outlined, onEntrega),
                      _QuickAccess('Calculadora', Icons.calculate_outlined,
                          onCalculadora),
                      _QuickAccess('Boleta PDF', Icons.picture_as_pdf_outlined,
                          () => onBoleta(latest)),
                    ],
                  );
                }),
                const SizedBox(height: 18),
                Row(children: [
                  const Expanded(
                      child: Text('Actividad de hoy',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800))),
                  Text('${activity.length} registros',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF5A6B75))),
                ]),
                const SizedBox(height: 8),
                if (activity.isEmpty)
                  const _AlertCard(
                    icon: Icons.event_note_outlined,
                    title: 'Todavía no hay actividad',
                    detail: 'Los ordeños y entregas de hoy aparecerán aquí.',
                  )
                else
                  for (final item in activity) _ActivityTile(item: item),
              ],
            );
          },
        ),
      );
}

class _ClimaCard extends StatelessWidget {
  const _ClimaCard({required this.clima, required this.onRefresh});
  final Future<ClimaAgroModel> clima;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => FutureBuilder<ClimaAgroModel>(
        future: clima,
        builder: (context, snapshot) {
          final data = snapshot.data;
          return Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE3E8E4)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: data == null
                ? Row(children: [
                    const Icon(Icons.cloud_outlined, color: Color(0xFF17324A)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(snapshot.hasError
                          ? 'Clima no disponible · ${snapshot.error}'
                          : 'Consultando el clima de la zona…'),
                    ),
                    IconButton(
                        onPressed: onRefresh, icon: const Icon(Icons.refresh)),
                  ])
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Row(children: [
                          const Icon(Icons.wb_sunny_outlined,
                              color: Color(0xFFD9A441)),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text('${data.municipio} · Clima en vivo',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700))),
                          Text('${data.temperaturaC.toStringAsFixed(0)}°',
                              style: const TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF17324A))),
                          IconButton(
                              onPressed: onRefresh,
                              icon: const Icon(Icons.refresh, size: 19)),
                        ]),
                        const SizedBox(height: 6),
                        Wrap(spacing: 12, runSpacing: 4, children: [
                          Text('Humedad ${data.humedadRelativa}%',
                              style: const TextStyle(color: Color(0xFF5A6B75))),
                          Text('Lluvia ${data.probabilidadLluvia}%',
                              style: const TextStyle(color: Color(0xFF5A6B75))),
                          Text('ITH ${data.ith.toStringAsFixed(1)}',
                              style: const TextStyle(
                                  color: Color(0xFF17324A),
                                  fontWeight: FontWeight.w700)),
                        ]),
                        const SizedBox(height: 6),
                        Text(data.recomendacionGanado,
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF5A6B75))),
                        if (data.alertaHelada || data.avisoLluvia) ...[
                          const SizedBox(height: 5),
                          Text(
                              [
                                if (data.alertaHelada)
                                  'Alerta de helada (${data.minimaC.toStringAsFixed(0)}° mínima)',
                                if (data.avisoLluvia)
                                  'Aviso de lluvia (${data.probabilidadLluvia}%)',
                              ].join(' · '),
                              style: const TextStyle(
                                  color: Color(0xFFB42318),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                        ],
                        const SizedBox(height: 5),
                        Text(
                            '${data.desdeCache ? 'Guardado' : 'Open-Meteo'} · ${DateFormat('HH:mm').format(data.actualizadoUtc.toLocal())}',
                            style: const TextStyle(
                                fontSize: 10, color: Color(0xFF80909A))),
                      ]),
          );
        },
      );
}

class _HeroMetrics extends StatelessWidget {
  const _HeroMetrics(
      {required this.litros,
      required this.estimado,
      required this.cobrado,
      required this.pendiente});
  final double litros;
  final double estimado;
  final double cobrado;
  final double pendiente;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF17324A),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
                color: Color(0x1C17324A), blurRadius: 16, offset: Offset(0, 6))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Resumen de hoy',
              style: TextStyle(
                  color: Color(0xFFD7E2E8), fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8,
              children: [
                Text('${litros.toStringAsFixed(1)} L',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 31,
                        height: 1,
                        fontWeight: FontWeight.w800)),
                const Padding(
                    padding: EdgeInsets.only(bottom: 2),
                    child: Text('ordeñados',
                        style: TextStyle(color: Color(0xFFD7E2E8)))),
              ]),
          const SizedBox(height: 16),
          Wrap(spacing: 24, runSpacing: 10, children: [
            _Metric('Ingreso estimado', 'Bs ${estimado.toStringAsFixed(2)}'),
            _Metric('Cobrado', 'Bs ${cobrado.toStringAsFixed(2)}'),
            _Metric('Pendiente', 'Bs ${pendiente.toStringAsFixed(2)}'),
          ]),
        ]),
      );
}

class _Metric extends StatelessWidget {
  const _Metric(this.title, this.value);
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 11, color: Color(0xFFC7D4DC))),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: Colors.white)),
      ]);
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess(this.label, this.icon, this.onTap);
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFE3E8E4)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 19, color: const Color(0xFF17324A)),
              const SizedBox(width: 7),
              Flexible(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700))),
            ]),
          ),
        ),
      );
}

class _Activity {
  const _Activity(this.date, this.title, this.detail, this.icon);
  final DateTime date;
  final String title;
  final String detail;
  final IconData icon;
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.item});
  final _Activity item;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE3E8E4)),
              borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: const Color(0xFFEAF1EC),
                    borderRadius: BorderRadius.circular(11)),
                child:
                    Icon(item.icon, size: 19, color: const Color(0xFF17324A))),
            const SizedBox(width: 11),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(item.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(item.detail,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF5A6B75))),
                ])),
            Text(DateFormat('HH:mm').format(item.date.toLocal()),
                style: const TextStyle(fontSize: 11, color: Color(0xFF5A6B75))),
          ]),
        ),
      );
}

class _MasGrid extends StatelessWidget {
  const _MasGrid({required this.onOpen, required this.onSync});
  final ValueChanged<String> onOpen;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final items = const [
      ('Noticias y comunidad', Icons.newspaper_outlined, 'noticias'),
      ('Calculadora de campo', Icons.calculate_outlined, 'calculadora'),
      ('Trámites y documentos', Icons.folder_open_outlined, 'documentos'),
      ('Capacitación', Icons.menu_book_outlined, 'aprende'),
      ('Territorio y recursos', Icons.terrain_outlined, 'territorio'),
      ('Asistente rural', Icons.lightbulb_outline_rounded, 'asistente'),
      ('Sincronización', Icons.sync_rounded, 'sync'),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Más herramientas',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      const Text('Información útil para el trabajo de campo.',
          style: TextStyle(color: Color(0xFF5A6B75))),
      const SizedBox(height: 16),
      LayoutBuilder(builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 4
            : (constraints.maxWidth >= 520 ? 3 : 2);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.25),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return _ToolCard(
                title: item.$1, icon: item.$2, onTap: () => onOpen(item.$3));
          },
        );
      }),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: onSync,
        icon: const Icon(Icons.sync_rounded),
        label: const Text('Sincronización y servidor · Modo técnico'),
      ),
    ]);
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard(
      {required this.title, required this.icon, required this.onTap});
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
            side: const BorderSide(color: Color(0xFFE3E8E4)),
            borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 27, color: const Color(0xFF17324A)),
              const SizedBox(height: 8),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      );
}

class _NavItem extends StatelessWidget {
  const _NavItem(
      {required this.section, required this.selected, required this.onTap});
  final _Section section;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color:
            selected ? Colors.white.withValues(alpha: .12) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
              height: 48,
              child: Row(children: [
                const SizedBox(width: 14),
                Icon(selected ? section.activeIcon : section.icon,
                    size: 19,
                    color: selected ? Colors.white : const Color(0xFFBDCCD4)),
                const SizedBox(width: 12),
                Text(section.label,
                    style: TextStyle(
                        color:
                            selected ? Colors.white : const Color(0xFFE1E8EC),
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500)),
              ])),
        ),
      );
}

class _ConnectionBadge extends StatelessWidget {
  const _ConnectionBadge({required this.pending, required this.connected});
  final int pending;
  final bool connected;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
            color: !connected
                ? const Color(0xFFEAF0F3)
                : pending > 0
                    ? const Color(0xFFFFF3DE)
                    : const Color(0xFFE8F4ED),
            borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(
              !connected
                  ? Icons.cloud_off_outlined
                  : pending > 0
                      ? Icons.cloud_upload_outlined
                      : Icons.cloud_done_outlined,
              size: 16,
              color: !connected
                  ? const Color(0xFF5A6B75)
                  : pending > 0
                      ? const Color(0xFF9B711F)
                      : const Color(0xFF287A55)),
          const SizedBox(width: 6),
          Text(
              !connected
                  ? 'Sin señal · Guardado en el equipo'
                  : pending > 0
                      ? 'Pendiente de envío'
                      : 'Datos al día',
              style:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
        ]),
      );
}

class _AlertCard extends StatelessWidget {
  const _AlertCard(
      {required this.icon,
      required this.title,
      required this.detail,
      this.onTap});
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 9),
        color: Colors.white,
        shape: RoundedRectangleBorder(
            side: const BorderSide(color: Color(0xFFE3E8E4)),
            borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: const Color(0xFFC66A43)),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(detail),
          trailing:
              onTap == null ? null : const Icon(Icons.chevron_right_rounded),
        ),
      );
}
