import 'dart:async';
import 'dart:convert';
import '../../widgets/inicio_demoday.dart';
import '../productor/productor_pagos_screen.dart';
import '../comunidad_campo.dart';
import '../mapa_campo.dart';
import '../tiempo_campo.dart';
import '../../../data/repositories/red_campo.dart';
import '../../widgets/qr_animal_widgets.dart';
import '../../../domain/usecases/ganaderia/ficha_campo.dart';
import '../productor/productor_hato_screen.dart';
import '../trabajo_campo.dart';
import '../../../data/repositories/trabajo_campo.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../../widgets/jornada_v9.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/clima_service.dart';
import '../../../data/services/comprobante_pdf_service.dart';
import '../../../data/services/noticias_agro_service.dart';
import '../../../domain/models/clima_agro_model.dart';
import '../../../domain/models/configuracion_inicial_model.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../../domain/models/estado_operativo.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../../domain/models/perfil_usuario.dart';
import '../../../domain/repositories/acopio_repository.dart';
import '../../../domain/repositories/gestion_ganadera_repository.dart';
import '../../../domain/repositories/importacion_repository.dart';
import '../../../domain/repositories/queseria_repository.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';
import '../../widgets/perfil_header_bar.dart';
import '../../widgets/campo_visual.dart';
import '../../bloc/cuaderno_cubit.dart';
import '../cuaderno_screen.dart';
import 'entrega_detail_screen.dart';
import '../active_recall/capacitacion_screen.dart';
import '../aprende/aprende_screen.dart';
import 'actividad_screen.dart';
import '../ecosistema/asistente_rural_screen.dart';
import '../../../domain/usecases/asistente/asistente_rural_usecase.dart';
import '../../bloc/ecosistema/ecosistema_rural_bloc.dart';
import '../ecosistema/comunidad_rural_screen.dart';
import '../ecosistema/mis_documentos_screen.dart';
import '../ecosistema/territorio_recursos_screen.dart';
import '../productor/declarar_entrega_screen.dart';
import '../productor/productor_gastos_screen.dart';
import '../productor/productor_ordeno_screen.dart';
import '../sincronizacion/cuenta_jornada.dart';
import '../../../data/services/jornada_sync.dart';
import '../../../data/services/captura_campo.dart';
import '../../../data/repositories/bitacora_v9.dart';
import '../../../domain/usecases/lacto_ia.dart';
import '../avisos_v9.dart';
import '../lacto_ia_screen.dart';
import '../panel_v9.dart';
import 'calculadora_campo_screen.dart';
import 'entrega_form_screen.dart';
import 'inicio_rapido_screen.dart';
import 'noticias_agro_screen.dart';
import '../mi_negocio_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.acopioRepository,
    required this.gestionRepository,
    required this.importacionRepository,
    required this.queseriaRepository,
    required this.climaService,
    required this.noticiasService,
    required this.comprobanteService,
  });

  final AcopioRepository acopioRepository;
  final GestionGanaderaRepository gestionRepository;
  final ImportacionRepository importacionRepository;
  final QueseriaRepository queseriaRepository;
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
  static const _operationKey = 'lactoruta.setup.operacion.v1';

  final _tabs = const [
    _Section('Hoy', Icons.home_outlined, Icons.home_rounded),
    _Section('Actividad', Icons.history_outlined, Icons.history_rounded),
    _Section('Negocio', Icons.storefront_outlined, Icons.storefront_rounded),
    _Section('Mi campo', Icons.grass_outlined, Icons.grass_rounded),
    _Section('Comunidad', Icons.groups_outlined, Icons.groups_rounded),
  ];

  bool _loading = true;
  late final JornadaSync _sync;
  bool _revisarEntrega = false;
  late final AppLifecycleListener _lifecycle;
  bool _connected = true;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  ConfiguracionInicialModel? _config;
  int _section = 0;
  int _businessInitialArea = 0;
  String? _morePage;
  String _activityQuery = '';
  late Future<ClimaAgroModel> _weather;

  @override
  void initState() {
    super.initState();
    _sync = JornadaSync(context.read<CapturaCampo>().db)
      ..onRecepcion = () {
        if (!mounted) return;
        context.read<CuadernoCubit>().cargar(_config?.productorId ?? "");
        context
            .read<GestionGanaderaBloc>()
            .add(const CargarGestionGanaderaEvent());
        context.read<AcopioBloc>().add(const CargarAcopioEvent());
      };
    _sync.addListener(() {
      final revisar = _sync.diferencia != null;
      if (mounted && _revisarEntrega != revisar) {
        setState(() => _revisarEntrega = revisar);
      }
    });
    _lifecycle = AppLifecycleListener(onResume: _sync.actualizar);
    unawaited(_sync.restaurar());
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
          if (_connected) _sync.actualizar();
        },
      );
    } catch (_) {
      // En pruebas sin plugin se mantiene una interfaz operativa.
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _lifecycle.dispose();
    _sync.dispose();
    super.dispose();
  }

  Future<void> _abrirAplicacion() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      ConfiguracionInicialModel? config;
      final complete = prefs.getBool(_setupKey) ?? false;
      if (complete) {
        final operation = prefs.getString(_operationKey);
        config = ConfiguracionInicialModel(
          nombreFinca: prefs.getString(_nameKey) ?? 'Mi finca',
          municipio: prefs.getString(_municipalityKey) ?? 'San Lorenzo',
          precioReferenciaBs: prefs.getDouble(_priceKey),
          tipoOperacion: TipoOperacion.values.firstWhere(
            (tipo) => tipo.name == operation,
            orElse: () => TipoOperacion.finca,
          ),
          productorId: prefs.getString(_producerKey),
        );
      } else {
        final stored = await widget.gestionRepository.getConfiguracionPerfil();
        if (stored.modoOperacion == ModoOperacion.demo) {
          await widget.gestionRepository.activarModoRealLimpio();
        }
        final producers = await widget.acopioRepository.getProductores();
        final matched = stored.productorActivoId == null
            ? null
            : producers
                .where((p) => p.id == stored.productorActivoId)
                .firstOrNull;
        if (matched != null) {
          config = ConfiguracionInicialModel(
            nombreFinca: matched.nombreCompleto,
            municipio: matched.comunidad,
            precioReferenciaBs: null,
            productorId: matched.id,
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
    if (config.precioReferenciaBs case final precio?) {
      await prefs.setDouble(_priceKey, precio);
    } else {
      await prefs.remove(_priceKey);
    }
    await prefs.setString(_operationKey, config.tipoOperacion.name);
    if (config.productorId != null) {
      await prefs.setString(_producerKey, config.productorId!);
    } else {
      await prefs.remove(_producerKey);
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
      tipoOperacion: input.tipoOperacion,
      productorId: productorId,
    );
    final prefs = await SharedPreferences.getInstance();
    await _guardarPreferencias(prefs, config);
    await _sync.db.customStatement(
        "DELETE FROM borradores_campo WHERE clave='inicio:alta'");
    await widget.gestionRepository.guardarConfiguracionPerfil(
      perfil: PerfilUsuario.productor,
      modo: ModoOperacion.real,
      productorActivoId: productorId,
    );
    if (!mounted) return;
    setState(() => _config = config);
    _aplicarConfiguracion(config);
  }

  Future<void> _omitirInicio(ConfiguracionInicialModel config) async {
    final prefs = await SharedPreferences.getInstance();
    await _guardarPreferencias(prefs, config);
    await widget.gestionRepository.guardarConfiguracionPerfil(
      perfil: PerfilUsuario.productor,
      modo: ModoOperacion.real,
    );
    if (!mounted) return;
    setState(() => _config = config);
    _aplicarConfiguracion(config);
  }

  void _aplicarConfiguracion(ConfiguracionInicialModel config) {
    context.read<CuadernoCubit>().cargar(config.productorId ?? '');
    final ganaderia = context.read<GestionGanaderaBloc>();
    if (config.productorId != null) {
      ganaderia.add(CambiarProductorActivoEvent(config.productorId!));
    }
    _businessInitialArea = switch (config.tipoOperacion) {
      TipoOperacion.centroAcopio => 1,
      TipoOperacion.queseria => 2,
      _ => 0
    };
    ganaderia.add(CambiarPerfilActivoEvent(switch (_businessInitialArea) {
      1 => PerfilUsuario.acopiador,
      2 => PerfilUsuario.plantaQueseria,
      _ => PerfilUsuario.productor
    }));
    ganaderia.add(const CargarGestionGanaderaEvent());
    context.read<AcopioBloc>().add(const CargarAcopioEvent());
    _weather = widget.climaService.obtenerClima(config.municipio);
  }

  void _irASeccion(int section) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    setState(() {
      _section = section;
      _morePage = null;
    });
    if (section == 2) {
      final perfil = switch (_businessInitialArea) {
        1 => PerfilUsuario.acopiador,
        2 => PerfilUsuario.plantaQueseria,
        _ => PerfilUsuario.productor,
      };
      context.read<GestionGanaderaBloc>().add(CambiarPerfilActivoEvent(perfil));
    }
  }

  void _cambiarAreaNegocio(int area) {
    if (_businessInitialArea != area) {
      setState(() => _businessInitialArea = area);
    }
    final perfil = switch (area) {
      1 => PerfilUsuario.acopiador,
      2 => PerfilUsuario.plantaQueseria,
      _ => PerfilUsuario.productor,
    };
    context.read<GestionGanaderaBloc>().add(CambiarPerfilActivoEvent(perfil));
  }

  Future<void> _abrirNuevaEntrega({
    String? productorId,
    double? litros,
    String? origenOrdenoId,
  }) async {
    final entregaId = await Navigator.of(context).push<String?>(
      MaterialPageRoute<String?>(
        builder: (_) => EntregaFormScreen(
          productorInicialId: productorId,
          litrosIniciales: litros,
          origenOrdenoId: origenOrdenoId,
        ),
      ),
    );
    if (!mounted || entregaId == null) return;
    context.read<GestionGanaderaBloc>().add(const CargarGestionGanaderaEvent());
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EntregaDetailScreen(entregaId: entregaId),
      ),
    );
  }

  Future<void> _abrirDeclaracion({
    RegistroOrdenoModel? ordeno,
    double? sugerencia,
    bool Function()? autorizado,
  }) async {
    final productorId = _config?.productorId;
    if (productorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Configura la finca para guardar una declaración.'),
      ));
      return;
    }
    final id = await Navigator.of(context).push<String?>(
      MaterialPageRoute<String?>(
        builder: (_) => DeclararEntregaScreen(
          productorId: productorId,
          ordenoIdInicial: ordeno?.id,
          litrosIniciales: ordeno?.litros ?? sugerencia,
          autorizado: autorizado,
        ),
      ),
    );
    if (!mounted) return;
    if (id != null) _irASeccion(0);
  }

  Future<void> _abrirAccionesRegistrar() async {
    final perfil = context.read<GestionGanaderaBloc>().state.perfilActivo;
    final propias = switch (perfil) {
      PerfilUsuario.productor => const [
          ('Ordeño', 'ordeno', Icons.water_drop_outlined),
          ('Declarar entrega', 'declarar', Icons.local_shipping_outlined),
          ('Gasto', 'gasto', Icons.receipt_long_outlined),
        ],
      PerfilUsuario.acopiador => const [
          ('Recibir leche', 'recibir', Icons.scale_outlined),
          ('Abrir ruta', 'ruta', Icons.route_outlined),
        ],
      PerfilUsuario.plantaQueseria => const [
          ('Registrar recepción', 'recibir', Icons.fact_check_outlined),
          ('Elaborar producto', 'elaborar', Icons.factory_outlined),
        ],
      _ => const <(String, String, IconData)>[],
    };
    final acciones = [
      ...propias.where((a) =>
          a.$2 != 'recibir' || _sync.rol == null || _sync.rol != 'productor'),
      if (perfil == PerfilUsuario.productor)
        ('Añadir animal', 'animal', Icons.agriculture_outlined),
      if (['administrador', 'centro', 'queseria', 'acopiador']
              .contains(_sync.rol) &&
          perfil == PerfilUsuario.productor)
        ('Recibir leche', 'recibir', Icons.scale_outlined),
      if ((_sync.rol == null && perfil != PerfilUsuario.acopiador) ||
          ['administrador', 'centro', 'productor'].contains(_sync.rol))
        ('Registrar cobro', 'pago', Icons.payments_outlined),
      ('Tomar fotografía', 'foto', Icons.add_a_photo_outlined),
      ('Grabar video', 'video', Icons.videocam_outlined),
      ('Escanear QR', 'qr', Icons.qr_code_scanner),
      ('Registrar incidencia', 'incidencia', Icons.campaign_outlined),
    ];
    if (acciones.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Elige un área de trabajo en Mi negocio para registrar.'),
      ));
      return;
    }
    final accion = await showModalBottomSheet<String>(
      isScrollControlled: true,
      useSafeArea: true,
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(8, 4, 8, 10),
              child: Text('¿Qué vas a registrar?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            AccionesCampo(acciones, (item) => Navigator.pop(sheetContext, item),
                compacto: true),
          ],
        ),
      ),
    );
    if (!mounted || accion == null) return;
    await _registrar(accion);
  }

  Future<void> _registrar(String accion) async {
    final productorId = _config?.productorId;
    switch (accion) {
      case 'animal':
        if (productorId != null) await abrirNuevoAnimal(context, productorId);
      case 'pago':
        _cambiarAreaNegocio(3);
        _irASeccion(2);
      case 'foto':
      case 'video':
      case 'incidencia':
        final ok = await nuevaHistoria(context, _sync, _config!.municipio,
            inicio: accion);
        if (mounted && ok == true) {
          _irASeccion(0);
          _irASeccion(4);
          _sync.cambiosRed.value++;
        }
      case 'qr':
        final valor = await Navigator.of(context).push<String>(
          MaterialPageRoute<String>(
            builder: (_) => const EscanerQrScreen(
              titulo: 'Escanear QR',
              subtitulo:
                  'Enfoca el código QR del animal, entrega o lote, o ingrésalo manualmente.',
            ),
          ),
        );
        if (mounted && valor != null && valor.trim().isNotEmpty) {
          await _resolverQr(valor);
        }
      case 'ordeno':
        if (productorId == null) {
          setState(() => _config = null);
        } else {
          await abrirFormularioOrdeno(context, productorId);
        }
      case 'declarar':
        await _abrirDeclaracion();
      case 'gasto':
        if (productorId == null) {
          setState(() => _config = null);
        } else {
          await abrirFormularioGasto(context, productorId);
        }
      case 'recibir':
        await _abrirNuevaEntrega();
      case 'recepcion':
        _cambiarAreaNegocio(1);
        _irASeccion(2);
      case 'ruta':
        _cambiarAreaNegocio(1);
        _irASeccion(2);
      case 'elaborar':
        _cambiarAreaNegocio(2);
        _irASeccion(2);
    }
  }

  Future<void> _resolverQr(String codigo) async {
    final productorActivo = _config?.productorId;
    if (productorActivo == null || productorActivo.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Configura primero tu finca para identificar códigos QR.'),
        ));
      }
      return;
    }

    final raw = codigo.trim();
    final parsed = CodigoQrLactoRuta.parsear(raw);
    final animalesFinca =
        await widget.gestionRepository.getAnimales(productorId: productorActivo);
    if (!mounted) return;

    // 1) Coincidencia directa con un animal de la finca activa (lr7/a/, lactoruta://animal/, JSON o arete)
    final animalEncontrado =
        identificarArete(animalesFinca, productorActivo, raw);
    if (animalEncontrado != null) {
      await mostrarFichaAnimalRapida(
        context,
        animal: animalEncontrado,
        nombreFinca: _config!.nombreFinca,
        onAnotarOrdeno: () {
          abrirFormularioOrdeno(context, productorActivo);
        },
        onAgregarObservacion: () {
          _openMore('ganado');
        },
        onVerHistorial: () {
          _openMore('ganado');
        },
        onVerQr: () {
          mostrarModalQrAnimal(
            context,
            animal: animalEncontrado,
            nombreFinca: _config!.nombreFinca,
            hatoCompleto: animalesFinca,
          );
        },
      );
      return;
    }

    String detalle =
        'Código QR no encontrado en ${_config!.nombreFinca}. Revisa el arete o el comprobante.';

    if (parsed != null && parsed.tipo == 'animal') {
      final todosAnimales = await widget.gestionRepository.getAnimales();
      if (!mounted) return;
      final enOtraFinca = todosAnimales
          .any((a) => a.id == parsed.id && a.productorId != productorActivo);
      if (enOtraFinca) {
        detalle =
            'Este código QR pertenece a otra finca y no puede abrirse desde ${_config!.nombreFinca}.';
      }
    } else if (parsed != null && parsed.tipo == 'recepcion') {
      final e = context
          .read<AcopioBloc>()
          .state
          .entregas
          .where((e) => e.id == parsed.id && e.productorId == productorActivo)
          .firstOrNull;
      if (e != null) {
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => EntregaDetailScreen(entregaId: e.id)));
        return;
      }
      detalle =
          'El comprobante de entrega no pertenece a esta finca o no está guardado en este dispositivo.';
    } else if (parsed != null && parsed.tipo == 'lote') {
      final r = await _sync.db
          .customSelect(
              "SELECT elaboracion_id AS id,productor_id FROM finca_lote")
          .get();
      if (r.any((e) =>
          e.data['id'] == parsed.id &&
          e.data['productor_id'] == productorActivo)) {
        detalle = 'Lote registrado. Consulta su ficha en Negocio · Transformar.';
      }
    }

    if (mounted) {
      await showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
                  title: const Text('Consulta de código QR'),
                  content: Text(detalle),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c),
                        child: const Text('Cerrar'))
                  ]));
    }
  }

  void _prepararEntregaDesdeOrdeno(RegistroOrdenoModel ordeno) {
    _abrirDeclaracion(ordeno: ordeno);
  }

  Future<void> _abrirBoletaEntrega(EntregaConCalidad? entrega) async {
    if (entrega == null || _config == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Todavía no hay una entrega para generar la boleta.'),
      ));
      return;
    }
    final restringido = _productorRestringidoPara(context);
    if (restringido != null && entrega.productorId != restringido) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No tienes permiso para ver la boleta de otra finca.'),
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

  List<
      ({
        String title,
        String detalle,
        int area,
        String? pagina,
        IconData icon
      })> _avisos(GestionGanaderaState g) {
    final lista = context.read<CuadernoCubit>().state;
    final hoy = DateUtils.dateOnly(DateTime.now());
    final prev = hoy.subtract(const Duration(days: 1));
    double litros(DateTime fecha) => g.ordenosProductorActivo
        .where((o) => DateUtils.isSameDay(o.fechaUtc.toLocal(), fecha))
        .fold<double>(0, (s, o) => s + o.litros);
    final ayer = litros(prev), actual = litros(hoy);
    return [
      if (_revisarEntrega)
        (
          title: 'Revisar declaración',
          detalle:
              'Hay dos versiones de la misma entrega. Elige cuál conservar.',
          area: 0,
          pagina: 'sync',
          icon: Icons.compare_arrows
        ),
      for (final t in lista.tareas.where((t) =>
          !t.hecha && t.fecha.isBefore(hoy.add(const Duration(days: 3)))))
        (
          title: t.fecha.isBefore(DateTime.now())
              ? '${t.tipo} · vencimiento pasado'
              : t.tipo,
          detalle: t.titulo,
          area: 0,
          pagina: 'agenda',
          icon: Icons.event_available_outlined
        ),
      if (lista.ventas.any((v) => v.cobrada == null))
        (
          title: 'Ventas por cobrar',
          detalle: 'Revisar salidas de quesería',
          area: 3,
          pagina: 'balance',
          icon: Icons.payments_outlined
        ),
      if (g.elaboraciones
          .any((e) => e.inventarioDisponible <= e.cantidadVendible * .1))
        (
          title: 'Inventario bajo',
          detalle: 'Hay lotes con 10 % o menos de su cantidad vendible.',
          area: 2,
          pagina: null,
          icon: Icons.inventory_2_outlined
        ),
      if (ayer > 0 && actual > 0 && (actual - ayer).abs() / ayer >= .2)
        (
          title: 'Cambio de producción',
          detalle:
              'Hoy $actual L · ayer $ayer L. Revisa los turnos registrados.',
          area: 0,
          pagina: null,
          icon: Icons.show_chart
        ),
    ];
  }

  void _abrirAlertas(AcopioState acopio, GestionGanaderaState ganaderia) {
    final alerts = <({
      String title,
      String detail,
      IconData icon,
      int tab,
      int? businessArea,
      String? morePage
    })>[];
    final pendientes = ganaderia.declaracionesEntrega.where((d) => d.pendiente);
    if (pendientes.isNotEmpty) {
      alerts.add((
        title: 'Entregas sin confirmar',
        detail:
            '${pendientes.length} ${pendientes.length == 1 ? 'pendiente' : 'pendientes'} · ${pendientes.fold<double>(0, (s, d) => s + d.litros).toStringAsFixed(1)} L',
        icon: Icons.pending_actions_rounded,
        tab: 1,
        businessArea: null,
        morePage: null
      ));
    }
    for (final a in _avisos(ganaderia)) {
      alerts.add((
        title: a.title,
        detail: a.detalle,
        icon: a.icon,
        tab: a.pagina == null ? 2 : 3,
        businessArea: a.pagina == null ? a.area : null,
        morePage: a.pagina
      ));
    }
    final rechazadas = acopio.entregas.where((e) => e.rechazoTotal > 0);
    if (rechazadas.isNotEmpty) {
      alerts.add((
        title: rechazadas.length == 1
            ? 'Una entrega con rechazo'
            : '${rechazadas.length} entregas con rechazo',
        detail:
            '${rechazadas.fold<double>(0, (s, e) => s + e.rechazoTotal).toStringAsFixed(1)} L de diferencia entre lo entregado y lo aceptado. Revisa los controles.',
        icon: Icons.report_gmailerrorred_outlined,
        tab: 1,
        businessArea: null,
        morePage: null,
      ));
    }
    if (ganaderia.resumenProductor.dineroPendienteCobroBs > 0) {
      alerts.add((
        title: 'Tienes un saldo por cobrar',
        detail:
            'Bs ${ganaderia.resumenProductor.dineroPendienteCobroBs.toStringAsFixed(2)} pendiente.',
        icon: Icons.account_balance_wallet_outlined,
        tab: 2,
        businessArea: 3,
        morePage: null,
      ));
    }
    if (ganaderia.proximasActividadesSanitarias.isNotEmpty) {
      alerts.add((
        title: 'Calendario sanitario',
        detail:
            '${ganaderia.proximasActividadesSanitarias.length} actividades próximas para el hato.',
        icon: Icons.vaccines_outlined,
        tab: 3,
        businessArea: null,
        morePage: 'agenda',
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
                    if (alert.businessArea != null) {
                      _businessInitialArea = alert.businessArea!;
                    }
                    _irASeccion(alert.tab);
                    if (alert.morePage != null) _openMore(alert.morePage!);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  int _numeroAlertas(AcopioState acopio, GestionGanaderaState ganaderia) =>
      _avisos(ganaderia).length +
      (ganaderia.declaracionesEntrega.any((d) => d.pendiente) ? 1 : 0) +
      (acopio.entregas.any((e) => e.rechazoTotal > 0) ? 1 : 0) +
      (ganaderia.resumenProductor.dineroPendienteCobroBs > 0 ? 1 : 0) +
      (ganaderia.proximasActividadesSanitarias.isNotEmpty ? 1 : 0);

  String _ambitoAutorizado(BuildContext context) {
    final restringido = _productorRestringidoPara(context);
    if (restringido == '') return '';
    return _config?.productorId ?? '';
  }

  ResumenFinca _resumenFincaActual(BuildContext context,
      {List<MedicionAnimalResumen> medidas = const []}) {
    final acopio = context.read<AcopioBloc>().state;
    final gan = context.read<GestionGanaderaBloc>().state;
    final finca = _ambitoAutorizado(context);
    return ResumenFinca(
      finca: finca,
      ahora: DateTime.now(),
      produccion: gan.ordenos,
      recepciones: acopio.entregas,
      declaraciones: gan.declaracionesEntrega,
      cuentas: gan.liquidaciones,
      costos: gan.gastos,
      hato: gan.animales,
      medicionesPorAnimal: medidas,
      avisosPendientes: _numeroAlertas(acopio, gan),
    );
  }

  Future<void> _cobrar({double? sugerido}) async {
    final id = _ambitoAutorizado(context), cuenta = _sync.identidad;
    bool vigente() =>
        mounted &&
        _config?.productorId == id &&
        _sync.identidad == cuenta &&
        _sync.permite(id, 'pago');
    if (!await _sync.accesoLocal(id) || !vigente()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Revisa tu finca y tus permisos para anotar pagos.')));
      }
      return;
    }
    if (!mounted) return;
    final opciones = _resumenFincaActual(context)
        .confirmadas
        .where((l) => l.saldoPendienteCentavos > 0)
        .toList();
    if (opciones.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Sin liquidaciones confirmadas por cobrar. Revisa las recepciones.')));
      _openMore('pagos');
      return;
    }
    final liq = await showModalBottomSheet<LiquidacionEntregaModel>(
        context: context,
        showDragHandle: true,
        builder: (c) => SafeArea(
                child: ListView(shrinkWrap: true, children: [
              const ListTile(
                  title: Text('Elige una liquidación',
                      style: TextStyle(fontWeight: FontWeight.bold))),
              for (final l in opciones)
                ListTile(
                    leading: const Icon(Icons.receipt_long_outlined),
                    title: Text(l.compradorNombre),
                    subtitle: Text(
                        '${DateFormat('dd/MM/yy').format(l.fechaEntregaUtc.toLocal())} · ${litros(l.litros)}\nSaldo · ${moneda(l.saldoPendienteBs)}'),
                    onTap: () => Navigator.pop(c, l))
            ])));
    if (!mounted || liq == null || !vigente()) return;
    await ProductorPagosScreen.abrirPago(context, liq,
        inicial: sugerido, autorizado: vigente);
  }

  Future<void> _abrirLactoIA() async {
    final id = _ambitoAutorizado(context);
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Configura tu finca antes de consultar LactoIA.')));
      return;
    }
    final cuenta = _sync.identidad;
    bool vigente() =>
        mounted &&
        _config?.productorId == id &&
        _sync.identidad == cuenta &&
        context.read<GestionGanaderaBloc>().state.productorActivoId == id;
    if (!await _sync.accesoLocal(id) || !vigente()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Abre la cuenta vinculada a esta finca.')));
      }
      return;
    }
    if (!mounted) return;
    final libro = BitacoraV9(_sync.db, jsonEncode([id, cuenta]));
    final cuaderno = context.read<CuadernoCubit>();
    final ahora = DateTime.now();
    final manana = DateUtils.dateOnly(ahora).add(const Duration(days: 1));
    final tareas =
        cuaderno.state.tareas.where((t) => !t.hecha && cuaderno.finca == id);
    final datos = _resumenFincaActual(context);
    final medidas = <MedicionAnimalResumen>[];
    for (final a in datos.animales) {
      final historial = await cuaderno.repo.historial(a.id);
      if (historial.isNotEmpty) {
        medidas.add((
          nombre: a.nombre,
          arete: a.codigoIdentificacion,
          litros: sumar(historial, (m) => m.litros)
        ));
      }
    }
    ClimaAgroModel? clima;
    try {
      clima = await _weather.timeout(const Duration(milliseconds: 300));
    } catch (_) {}
    if (!mounted || !vigente()) return;
    final ecoState = context.read<EcosistemaRuralBloc?>()?.state;
    final gan = context.read<GestionGanaderaBloc>().state;
    final acopio = context.read<AcopioBloc>().state;
    final recs = ecoState == null
        ? const <({String titulo, String mensaje, String fuente})>[]
        : AsistenteRuralUseCase.generarRecomendaciones(
            resumen: gan.resumenProductor,
            entregas:
                acopio.entregas.where((e) => e.productorId == id).toList(),
            elaboraciones: gan.elaboraciones,
            recursoActual: ecoState.recursoActual,
            documentos: ecoState.documentos,
            publicacionesComunidad: ecoState.publicaciones,
            municipioActivo: _config?.municipio ?? 'San Lorenzo',
            consentimientoAnalitica: ecoState.consentimientoAnalitica,
          )
            .map(
                (r) => (titulo: r.titulo, mensaje: r.mensaje, fuente: r.fuente))
            .toList();
    final res = await Navigator.of(context).push<RespuestaIA>(
      MaterialPageRoute<RespuestaIA>(
        builder: (_) => LactoIAScreen(
          libro: libro,
          recomendaciones: recs,
          consultar: (q, ctx) => LactoIA.interpretar(
            q,
            _resumenFincaActual(context, medidas: medidas),
            tareas: tareas.map((t) => t.titulo).toList(),
            manana: tareas
                .where((t) => DateUtils.isSameDay(t.fecha, manana))
                .map((t) => t.titulo)
                .toList(),
            ventasMesCent: cuaderno.finca == id
                ? cuaderno.state.ventas
                    .where((v) =>
                        !v.fecha.isBefore(datos.mes) && !v.fecha.isAfter(ahora))
                    .fold<int>(0, (n, e) => n + e.total)
                : 0,
            clima: clima,
            contextoAnterior: ctx,
          ),
          vigente: vigente,
        ),
      ),
    );
    if (!mounted || res?.paso == null || !vigente()) return;
    bool autorizado() => vigente() && _sync.permite(id, 'ordeno');
    if ([PasoIA.ordeno, PasoIA.gasto, PasoIA.entrega].contains(res!.paso) &&
        !autorizado()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Tu cuenta no puede hacer este registro.')));
      return;
    }
    switch (res.paso!) {
      case PasoIA.ordeno:
        await abrirFormularioOrdeno(context, id,
            inicial: res.cantidad,
            sugerenciaTurno: res.detalle,
            autorizado: autorizado);
      case PasoIA.entrega:
        await _abrirDeclaracion(
            sugerencia: res.cantidad, autorizado: autorizado);
      case PasoIA.gasto:
        if (res.cantidad == null) {
          _openMore('gastos');
        } else {
          await abrirFormularioGasto(context, id,
              inicial: res.cantidad,
              concepto: res.detalle,
              autorizado: autorizado);
        }
      case PasoIA.cobros:
        if (res.cantidad == null) {
          _openMore('pagos');
        } else {
          await _cobrar(sugerido: res.cantidad);
        }
      case PasoIA.comprobante:
        final match = context
            .read<AcopioBloc>()
            .state
            .entregas
            .where((e) => e.id == res.detalle && e.productorId == id)
            .firstOrNull;
        if (match != null) {
          await _abrirBoletaEntrega(match);
        } else {
          _cambiarAreaNegocio(3);
          _irASeccion(2);
        }
      case PasoIA.actividad:
        _irASeccion(1);
      case PasoIA.avisos:
        await _abrirAvisosV9();
      case PasoIA.animal:
        _openMore('ganado');
      case PasoIA.agenda:
        _openMore('agenda');
      case PasoIA.clima:
        _openMore('clima');
      case PasoIA.mapa:
        _openMore('mapa');
      case PasoIA.biblioteca:
        break;
    }
  }

  Future<void> _abrirAvisosV9() async {
    final id = _ambitoAutorizado(context);
    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Configura tu finca para revisar tus avisos.')));
      return;
    }
    final libro = BitacoraV9(_sync.db, id);
    final resumen = _resumenFincaActual(context);
    await libro.evaluar(
      ReglaCampo.jornada(
        resumen,
        pendienteRed:
            !_connected || _sync.estado.toLowerCase().contains('enviar'),
        hayDiferencia: _revisarEntrega,
      ),
      DateTime.now(),
    );
    if (!mounted) return;
    final ruta = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => CentroAvisos(libro)),
    );
    if (!mounted || ruta == null) return;
    if (ruta == 'indicadores') {
      _openMore('panel');
    } else if (ruta == 'entregas') {
      _irASeccion(1);
    } else if (ruta == 'cobros') {
      _cambiarAreaNegocio(3);
      _irASeccion(2);
    } else if (ruta == 'agenda' || ruta == 'recordar') {
      _openMore('agenda');
    } else if (ruta == 'clima') {
      _openMore('clima');
    } else if (ruta == 'ganado') {
      _openMore('ganado');
    } else if (ruta == 'comunidad') {
      _irASeccion(4);
    } else if (ruta == 'conexion') {
      _openMore('sync');
    }
  }

  Future<void> _guia() async {
    final destino = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const GuiaCampo()));
    if (mounted && destino != null) _openMore(destino);
  }

  void _openMore(String page) {
    if (page == 'guia') {
      unawaited(_guia());
      return;
    }
    if (page == 'red') {
      _irASeccion(4);
      return;
    }
    if (page == 'finca') {
      if (_config?.productorId == null) {
        setState(() => _config = null);
      } else {
        _openMore('panel');
      }
      return;
    }
    if (page == 'anotarPago') {
      unawaited(_cobrar());
      return;
    }
    if (['nuevoGasto', 'foto', 'qr', 'declarar'].contains(page)) {
      unawaited(_registrar(page == 'nuevoGasto' ? 'gasto' : page));
      return;
    }
    if (page == 'vista') {
      opcionesVista(context);
      return;
    }
    if (page == 'actividad') {
      _irASeccion(1);
      return;
    }
    if (page == 'lactoia' || page == 'asistente') {
      unawaited(_abrirLactoIA());
      return;
    }
    if (page == 'activerecall') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const CapacitacionScreen()),
      );
      return;
    }
    if (page == 'ordeno') {
      final id = _ambitoAutorizado(context);
      if (id.isNotEmpty) {
        unawaited(abrirFormularioOrdeno(context, id));
      } else {
        setState(() => _config = null);
      }
      return;
    }
    if (page == 'pagos' || page == 'gastos') {
      _cambiarAreaNegocio(3);
      _irASeccion(2);
      return;
    }
    if (page == 'entregas') {
      _irASeccion(1);
      return;
    }
    if (page == 'avisos') {
      unawaited(_abrirAvisosV9());
      return;
    }
    if (page == 'panel') {
      final resumen = _resumenFincaActual(context);
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PanelV9(resumen)),
      );
      return;
    }
    if (page == 'simulador') {
      final id = _ambitoAutorizado(context);
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => SimuladorCampo(ambito: id)),
      );
      return;
    }
    setState(() {
      _section = 3;
      _morePage = page;
    });
  }

  Future<void> _onSearch(String query) async {
    if (query.trim().isEmpty) return;
    setState(() => _activityQuery = query.trim());
    _irASeccion(1);
  }

  /// Denegación por defecto: el rol remoto manda sobre el perfil local, y la
  /// ausencia de una finca configurada nunca concede acceso multi-finca.
  String? _productorRestringidoPara(BuildContext context) {
    final rolRemoto = _sync.rol;
    if (rolRemoto == 'administrador' ||
        rolRemoto == 'acopiador' ||
        rolRemoto == 'centro' ||
        rolRemoto == 'queseria') {
      return null;
    }
    if (rolRemoto != null) {
      return _config?.productorId ?? '';
    }
    final productorId = _config?.productorId;
    if (productorId == null || productorId.isEmpty) {
      return '';
    }
    final perfilLocal = context.read<GestionGanaderaBloc>().state.perfilActivo;
    return perfilLocal == PerfilUsuario.productor ? productorId : null;
  }

  Widget _buildBody({required bool desktop}) {
    final config = _config!;
    return switch (_section) {
      0 => _InicioDashboard(
          config: config,
          clima: _weather,
          onActualizarClima: () {
            setState(() {
              _weather = widget.climaService.obtenerClima(config.municipio);
            });
          },
          onCampo: _openMore,
          admin: _sync.rol == 'administrador',
          onHistorial: () => _irASeccion(1),
          onOrdeno: () {
            final productorId = config.productorId;
            if (productorId == null) {
              setState(() => _config = null);
            } else {
              abrirFormularioOrdeno(context, productorId);
            }
          },
          onDinero: () {
            _cambiarAreaNegocio(3);
            _irASeccion(2);
          },
          onRecibir: () => _abrirNuevaEntrega(),
          onNegocio: () => _irASeccion(2),
          onEntrega: () => _abrirDeclaracion(),
          onBoleta: _abrirBoletaEntrega,
          onConfigurarFinca: () => setState(() => _config = null),
        ),
      4 => BlocProvider(
          create: (_) => ComunidadCubit(RedCampo(_sync.db), _sync),
          child: ComunidadCampo(config.municipio,
              onNoticias: () => _openMore('noticias'))),
      1 => ActividadScreen(
          key: const ValueKey('actividad_screen'),
          productorId: config.productorId,
          initialQuery: _activityQuery,
          onRegistrarOrdeno: () {
            final productorId = config.productorId;
            if (productorId != null) {
              abrirFormularioOrdeno(context, productorId);
            }
          },
          onDeclararEntrega: () => _abrirDeclaracion(),
        ),
      2 => MiNegocioScreen(
          nombreFinca: config.nombreFinca,
          comprobanteService: widget.comprobanteService,
          importacionRepository: widget.importacionRepository,
          initialArea: _businessInitialArea,
          onAreaChanged: _cambiarAreaNegocio,
          onNuevaRecepcion: () => _abrirNuevaEntrega(),
          onGenerarBoleta: _abrirBoletaEntrega,
          onPrepararDeclaracion: _prepararEntregaDesdeOrdeno,
          onConfigurarFinca: () => setState(() => _config = null),
          productorIdRestringido: _productorRestringidoPara(context),
        ),
      _ =>
        _morePage != null ? _moreBody(_morePage!) : _MasGrid(onOpen: _openMore),
    };
  }

  Widget _moreBody(String page) {
    final title = switch (page) {
      'mapa' => 'Mapa de campo',
      'trabajo' => 'Trabajo de campo',
      'clima' => 'Tiempo y pronóstico',
      'agenda' => 'Agenda de campo',
      'balance' => 'Estado de cuenta',
      'sync' => 'Mi organización',
      'calculadora' => 'Calculadora de campo',
      'noticias' => 'Noticias y comunidad',
      'comunidad' => 'Comunidad rural',
      'documentos' => 'Trámites y documentos',
      'ganado' => 'Ganado',
      'sanidad' => 'Sanidad del hato',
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
              tooltip: "Volver",
              icon: const Icon(Icons.arrow_back)),
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800))),
        ]),
      ),
      Expanded(
        child: switch (page) {
          'mapa' => MapaCampo(finca: _config!.productorId ?? ''),
          'trabajo' => _config?.productorId == null
              ? const Center(
                  child: Text('Configura tu finca para guardar recorridos.'))
              : TrabajoCampo(
                  TrabajoRepository(_sync.db, _config!.productorId!)),
          'clima' => TiempoCampo(widget.climaService, _config!.municipio),
          'agenda' => const AgendaCampo(),
          'balance' => const BalanceCampo(),
          'calculadora' => CalculadoraCampoScreen(
              precioReferencia: _config?.precioReferenciaBs),
          'noticias' => NoticiasAgroScreen(
              service: widget.noticiasService, conectado: _connected),
          'comunidad' => const ComunidadRuralScreen(),
          'documentos' => const MisDocumentosScreen(),
          'ganado' => ProductorHatoScreen(nombreFinca: _config!.nombreFinca),
          'sanidad' => ProductorHatoScreen(
              soloSanidad: true, nombreFinca: _config!.nombreFinca),
          'aprende' =>
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => const CapacitacionScreen())),
                      icon: const Icon(Icons.school_outlined),
                      label: const Text('Practicar sin internet'))),
              const Expanded(child: AprendeScreen(subTabIndex: 0))
            ]),
          'territorio' => const TerritorioRecursosScreen(),
          'asistente' => const AsistenteRuralScreen(),
          'sync' => CuentaJornada(
              sync: _sync,
              productor: _config?.productorId,
              finca: _config!.nombreFinca),
          _ => const SizedBox.shrink(),
        },
      ),
    ]);
  }

  Widget _sidebar() => Container(
        width: 236,
        color: LactoColors.azulTinta,
        child: SafeArea(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 18, 24),
              child: Row(children: [
                const Icon(Icons.agriculture_rounded,
                    color: LactoColors.maiz, size: 30),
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
                                color: LactoColors.textoSobreOscuroSuave,
                                fontSize: 12)),
                      ]),
                ),
              ]),
            ),
            for (final i in [0, 3, 1, 2, 4])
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
                        ? Icons.phone_android_outlined
                        : Icons.cloud_off_outlined,
                    color: LactoColors.maiz,
                    size: 19,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      !_connected
                          ? 'Sin señal · puedes seguir trabajando'
                          : 'Guardado en este dispositivo',
                      style: const TextStyle(
                          color: LactoColors.textoSobreOscuroSuave,
                          fontSize: 11,
                          height: 1.3),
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
            final ganaderia = context.read<GestionGanaderaBloc>().state;
            return PerfilHeaderBar(
              titulo: _tabs[_section].label,
              municipio: _config?.municipio ?? 'Tarija',
              alertas: _numeroAlertas(acopio, ganaderia),
              onAbrirAlertas: () => _abrirAlertas(acopio, ganaderia),
              onActividad: () => _irASeccion(1),
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 1120;
              return Container(
                height: 76,
                padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 26),
                decoration: BoxDecoration(
                  color: context.tono(Colors.white),
                  border: Border(
                    bottom: BorderSide(color: context.tono(LactoColors.borde)),
                  ),
                ),
                child: Row(children: [
                  if (!compact) ...[
                    SizedBox(
                      width: 118,
                      child: Text(
                        _tabs[_section].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: TextField(
                      onSubmitted: _onSearch,
                      decoration: InputDecoration(
                        hintText: compact
                            ? 'Buscar actividad…'
                            : 'Buscar productor, comprador o recibo…',
                        prefixIcon: const Icon(Icons.search_rounded),
                        isDense: true,
                        filled: true,
                        fillColor: context.tono(LactoColors.fondo),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: context.tono(LactoColors.borde)),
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
                          color: context.tono(LactoColors.fondo),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.wb_sunny_outlined,
                              color: LactoColors.maiz, size: 16),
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
                          ? 'Sin señal · puedes seguir trabajando'
                          : 'Guardado en este dispositivo',
                      child: Icon(
                        !_connected
                            ? Icons.cloud_off_outlined
                            : Icons.wifi_rounded,
                        color: !_connected
                            ? context.tono(LactoColors.grisNeutro)
                            : context.tono(LactoColors.verdeFuncional),
                      ),
                    )
                  else
                    _ConnectionBadge(
                      connected: _connected,
                    ),
                  if (compact)
                    IconButton.filled(
                      tooltip: 'Registrar',
                      onPressed: _abrirAccionesRegistrar,
                      style: IconButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary),
                      icon: const Icon(Icons.add_rounded),
                    )
                  else ...[
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _abrirAccionesRegistrar,
                      style: FilledButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Registrar'),
                    ),
                  ],
                  IconButton(
                    tooltip: 'Centro de alertas',
                    onPressed: () => _abrirAlertas(
                        acopio, context.read<GestionGanaderaBloc>().state),
                    icon: Badge(
                      isLabelVisible: _numeroAlertas(acopio,
                              context.read<GestionGanaderaBloc>().state) >
                          0,
                      label: Text(
                          '${_numeroAlertas(acopio, context.read<GestionGanaderaBloc>().state)}'),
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
    context.watch<CuadernoCubit>();
    if (_loading) {
      return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: const Center(child: CircularProgressIndicator()));
    }
    if (_config == null) {
      return InicioRapidoScreen(
        onGuardar: _completarInicio,
        onOmitir: _omitirInicio,
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 960;
      final content = MultiBlocListener(
        listeners: [
          BlocListener<AcopioBloc, AcopioState>(
            listenWhen: (previous, current) =>
                previous.successMessage != current.successMessage ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              final message = state.errorMessage ?? state.successMessage;
              if (message == null || !mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text(message),
                  backgroundColor: state.errorMessage == null
                      ? context.tono(LactoColors.verdeFuncional)
                      : context.tono(LactoColors.rojoAlerta),
                ));
            },
          ),
          BlocListener<GestionGanaderaBloc, GestionGanaderaState>(
            listenWhen: (previous, current) =>
                previous.mensajeExito != current.mensajeExito ||
                previous.mensajeError != current.mensajeError,
            listener: (context, state) {
              if (state.mensajeExito != null) {
                context
                    .read<CuadernoCubit>()
                    .cargar(_config?.productorId ?? '');
              }
              final message = state.mensajeError ?? state.mensajeExito;
              if (message == null || !mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text(message),
                  backgroundColor: state.mensajeError == null
                      ? context.tono(LactoColors.verdeFuncional)
                      : context.tono(LactoColors.rojoAlerta),
                ));
            },
          ),
        ],
        child: BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
          builder: (context, state) => Column(children: [
            _topBar(desktop: desktop),
            if (!desktop && !_connected)
              Semantics(
                  liveRegion: true,
                  child: ColoredBox(
                      color: context.tono(LactoColors.maizSuave),
                      child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          child: Row(children: [
                            Icon(Icons.cloud_off_outlined,
                                size: 18,
                                color: context.tono(LactoColors.maizTexto)),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(
                                    'Sin conexión, puedes seguir trabajando.',
                                    style: TextStyle(
                                        color:
                                            context.tono(LactoColors.maizTexto),
                                        fontSize: 13)))
                          ])))),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1480),
                  child: _buildBody(desktop: desktop),
                ),
              ),
            ),
          ]),
        ),
      );

      final asistente = _section == 0 &&
          _ambitoAutorizado(context).isNotEmpty &&
          MediaQuery.viewInsetsOf(context).bottom == 0;
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: [
            Padding(
                padding: EdgeInsets.only(bottom: asistente ? 74 : 0),
                child: desktop
                    ? Row(children: [_sidebar(), Expanded(child: content)])
                    : SafeArea(bottom: false, child: content)),
            if (asistente)
              Positioned(
                  left: 16,
                  bottom: 12,
                  child: TextButton.icon(
                      onPressed: _guia,
                      icon: const Icon(Icons.help_outline),
                      label: Text(MediaQuery.sizeOf(context).width < 370
                          ? 'Guía'
                          : 'Guía de uso'))),
            if (asistente) LactoIAFlotante(_abrirLactoIA),
          ],
        ),
        bottomNavigationBar: desktop
            ? null
            : NavigationBar(
                key: const Key('unified_bottom_navigation'),
                selectedIndex: _section == 1
                    ? 1
                    : const [0, 3, -1, 2, 4].indexOf(_section),
                onDestinationSelected: (n) {
                  if (n == 2) {
                    _abrirAccionesRegistrar();
                  } else {
                    _irASeccion(const [0, 3, -1, 2, 4][n]);
                  }
                },
                destinations: [
                  for (final i in [0, 3, -1, 2, 4])
                    if (i == -1)
                      NavigationDestination(
                          key: const Key('registrar_action_button'),
                          icon: Container(
                              decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  shape: BoxShape.circle),
                              padding: const EdgeInsets.all(6),
                              child: Icon(Icons.add_rounded,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary)),
                          label: 'Registrar')
                    else
                      NavigationDestination(
                          icon: Icon(_tabs[i].icon),
                          selectedIcon: Icon(_tabs[i].activeIcon),
                          label: _tabs[i].label),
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

class _InicioDashboard extends StatelessWidget {
  const _InicioDashboard({
    required this.config,
    required this.clima,
    required this.onActualizarClima,
    required this.onCampo,
    required this.admin,
    required this.onHistorial,
    required this.onOrdeno,
    required this.onDinero,
    required this.onRecibir,
    required this.onNegocio,
    required this.onEntrega,
    required this.onBoleta,
    required this.onConfigurarFinca,
  });

  final ConfiguracionInicialModel config;
  final Future<ClimaAgroModel> clima;
  final VoidCallback onActualizarClima;
  final ValueChanged<String> onCampo;
  final bool admin;
  final VoidCallback onHistorial;
  final VoidCallback onOrdeno;
  final VoidCallback onRecibir, onNegocio, onDinero;
  final VoidCallback onEntrega;
  final ValueChanged<EntregaConCalidad> onBoleta;
  final VoidCallback onConfigurarFinca;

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
            final productorId = config.productorId;
            final ruta = ganaderia.perfilActivo == PerfilUsuario.acopiador;
            final vista = VistaV9.de(context);
            final planta =
                ganaderia.perfilActivo == PerfilUsuario.plantaQueseria;
            final operativo = ruta || planta;
            final allOrdeos = ganaderia.ordenosProductorActivo;
            final ordenos = allOrdeos
                .where((o) => !o.esDemo && _esHoy(o.fechaUtc))
                .toList()
              ..sort((a, b) => b.fechaUtc.compareTo(a.fechaUtc));
            final declaraciones = productorId == null
                ? const []
                : ganaderia.declaracionesEntrega
                    .where((declaracion) =>
                        (operativo || declaracion.productorId == productorId) &&
                        declaracion.pendiente &&
                        _esHoy(declaracion.fechaHoraUtc))
                    .toList();
            final entregas = productorId == null
                ? <EntregaConCalidad>[]
                : acopio.entregas
                    .where((e) =>
                        (operativo || e.productorId == productorId) &&
                        _esHoy(e.fechaHoraEntrega))
                    .toList();
            final litrosOrdenados =
                ordenos.fold<double>(0, (sum, o) => sum + o.litros);
            final litrosEntregados = entregas
                .where(
                    (e) => e.estadoOperativo == EstadoOperativoEntrega.aceptada)
                .fold<double>(0, (sum, e) => sum + e.litrosAceptados);
            final litrosDeclarados = declaraciones.fold<double>(
                0, (sum, declaracion) => sum + declaracion.litros);
            final activity = <_Activity>[];
            for (final o in ordenos) {
              activity.add(_Activity(
                  o.fechaUtc,
                  'Ordeño · ${o.turno.etiqueta}',
                  '${o.litros.toStringAsFixed(1)} L · ${o.destino.etiqueta}',
                  Icons.water_drop_outlined));
            }
            for (final declaracion in declaraciones) {
              activity.add(_Activity(
                  declaracion.fechaHoraUtc,
                  'Entrega declarada',
                  '${declaracion.litros.toStringAsFixed(1)} L · espera confirmación',
                  Icons.local_shipping_outlined));
            }
            for (final e in entregas) {
              activity.add(_Activity(
                  e.fechaHoraEntrega,
                  'Entrega · ${e.productorNombre}',
                  '${e.litrosAceptados} L aceptados · ${e.rechazoTotal} L rechazados',
                  Icons.local_shipping_outlined));
            }
            activity.sort((a, b) => b.date.compareTo(a.date));
            final latest = entregas.isEmpty
                ? null
                : (entregas
                      ..sort((a, b) =>
                          b.fechaHoraEntrega.compareTo(a.fechaHoraEntrega)))
                    .first;
            final ordenosSemana = allOrdeos.where((o) {
              if (o.esDemo) return false;
              final fecha = o.fechaUtc.toLocal();
              final inicio = DateTime.now().subtract(const Duration(days: 6));
              final desde = DateTime(inicio.year, inicio.month, inicio.day);
              return !fecha.isBefore(desde);
            }).toList();

            final resumen = ResumenFinca(
                finca: productorId ?? '',
                ahora: DateTime.now(),
                produccion: allOrdeos,
                recepciones: acopio.entregas,
                declaraciones: ganaderia.declaracionesEntrega,
                cuentas: ganaderia.liquidaciones,
                costos: ganaderia.gastos);
            final cuaderno = context.watch<CuadernoCubit>();
            final ventas =
                cuaderno.finca == productorId ? cuaderno.state.ventas : null;
            for (final p
                in resumen.pagos.where((p) => _esHoy(p.fechaPagoUtc))) {
              activity.add(_Activity(p.fechaPagoUtc, 'Cobro de leche',
                  moneda(p.montoBs), Icons.payments_outlined));
            }
            for (final g in resumen.gastos.where((g) => _esHoy(g.fechaUtc))) {
              activity.add(_Activity(
                  g.fechaUtc,
                  'Gasto · ${g.categoria.etiqueta}',
                  moneda(g.montoBs),
                  Icons.receipt_long_outlined));
            }
            activity.sort((a, b) => b.date.compareTo(a.date));
            final izquierda = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeroMetrics(
                      onPanel: () => onCampo('panel'),
                      planta: planta,
                      libres: ordenos.fold<double>(0, (n, o) => n + o.libres),
                      ordenados: litrosOrdenados,
                      declarados: litrosDeclarados,
                      entregados: litrosEntregados,
                      operativo: operativo,
                      recibidos:
                          entregas.fold(0.0, (n, e) => n + e.cantidadLitros),
                      rechazo:
                          entregas.fold(0.0, (n, e) => n + e.rechazoTotal)),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                      key: const Key('home_primary_action'),
                      onPressed: operativo
                          ? onRecibir
                          : productorId == null
                              ? onConfigurarFinca
                              : onOrdeno,
                      icon: Icon(operativo
                          ? Icons.scale_outlined
                          : Icons.water_drop_outlined),
                      label: Text(operativo
                          ? 'Recibir leche'
                          : productorId == null
                              ? 'Completar datos de la finca'
                              : 'Anotar ordeño')),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                      onPressed: operativo ? onNegocio : onEntrega,
                      icon: Icon(planta
                          ? Icons.factory_outlined
                          : Icons.local_shipping_outlined),
                      label: Text(planta
                          ? 'Ver lotes de quesería'
                          : ruta
                              ? 'Ver ruta y productores'
                              : 'Registrar entrega de leche')),
                  const SizedBox(height: 12),
                  AtajosJornada(onCampo,
                      productor: !operativo && productorId != null),
                  const SizedBox(height: 8),
                  if (productorId != null) ...[
                    if ((vista?.meta ?? 0) >= 4)
                      ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.near_me_outlined),
                          title: Text(switch (vista!.meta) {
                            4 => 'Territorio y recursos',
                            5 => 'Quiero comenzar',
                            _ => 'Capacitación'
                          }),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => onCampo(switch (vista.meta) {
                                4 => 'territorio',
                                5 => 'simulador',
                                _ => 'aprende'
                              })),
                    AccionesCampo([
                      if (admin)
                        ('Indicadores', 'panel', Icons.insights_outlined)
                      else if (ruta)
                        ('Mapa de campo', 'mapa', Icons.map_outlined)
                      else if (planta)
                        ('Ventas', 'balance', Icons.sell_outlined)
                      else
                        ('Anotar cobro', 'anotarPago', Icons.add_card_rounded),
                      if (admin)
                        ('Gestión', 'sync', Icons.groups_outlined)
                      else if (ruta)
                        ('Actividad', 'actividad', Icons.history)
                      else if (planta)
                        ('Costos', 'calculadora', Icons.calculate_outlined)
                      else
                        (
                          'Cobros',
                          'cobros',
                          Icons.account_balance_wallet_outlined
                        )
                    ], (key) {
                      if (key == 'cobros') {
                        onDinero();
                      } else {
                        onCampo(key);
                      }
                    }, compacto: true),
                    if (!operativo)
                      TextButton.icon(
                          onPressed: onHistorial,
                          icon: const Icon(Icons.history_rounded),
                          label: const Text('Historial de ordeños'))
                    else
                      EspacioCampo.separador,
                  ],
                  const SizedBox(height: 8),
                  _ClimaCard(clima: clima, onRefresh: onActualizarClima),
                  ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.offline_pin_outlined),
                      title: const Text('Guardado en tu teléfono'),
                      subtitle: const Text('Consulta tus registros sin señal'),
                      onTap: onHistorial)
                ]);
            final derecha = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!operativo && productorId != null)
                    MiResumen(resumen, ventas ?? const [], onCampo),
                  if (!operativo)
                    if (vista?.avanzado == true ||
                        MediaQuery.sizeOf(context).width >= 840)
                      _TendenciaOrdeno(registros: ordenosSemana)
                    else
                      ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          leading: const Icon(Icons.bar_chart_rounded),
                          title: const Text('Resumen de 7 días'),
                          children: [
                            _TendenciaOrdeno(registros: ordenosSemana)
                          ])
                  else
                    Card(
                        child: ListTile(
                            leading: Icon(planta
                                ? Icons.inventory_2_outlined
                                : Icons.route_outlined),
                            title: Text(
                                planta ? 'Lotes elaborados' : 'Visitas de hoy'),
                            trailing: Text(
                                '${planta ? ganaderia.elaboraciones.length : ganaderia.visitasRutaHoy.length}'),
                            onTap: onNegocio)),
                  const SizedBox(height: 16),
                  Row(children: [
                    const Expanded(
                        child: Text('Actividad de hoy',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800))),
                    Text('${activity.length}',
                        style: TextStyle(
                            fontSize: 12,
                            color: context.tono(LactoColors.piedra))),
                  ]),
                  const SizedBox(height: 8),
                  if (activity.isEmpty)
                    _AlertCard(
                      icon: Icons.event_note_outlined,
                      title: 'Todavía no registraste leche hoy.',
                      detail: productorId == null
                          ? 'Completa los datos básicos de la finca para guardar tus primeros registros.'
                          : 'Registrar primer ordeño',
                      onTap: productorId == null ? onConfigurarFinca : onOrdeno,
                    )
                  else
                    for (final item in activity.take(5))
                      InkWell(
                          onTap: item.title.startsWith('Cobro') ||
                                  item.title.startsWith('Gasto')
                              ? onDinero
                              : onHistorial,
                          child: _ActivityTile(item: item)),
                  if (latest != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => onBoleta(latest),
                        icon:
                            const Icon(Icons.picture_as_pdf_outlined, size: 18),
                        label: const Text('Boleta de la última entrega'),
                      ),
                    ),
                  ],
                ]);
            return LayoutBuilder(builder: (context, c) {
              final wide = c.maxWidth >= 800 &&
                  MediaQuery.textScalerOf(context).scale(14) < 21;
              return ListView(
                  key: const Key('home_unified_dashboard'),
                  padding: EdgeInsets.fromLTRB(
                      wide ? 26 : 16, 16, wide ? 26 : 16, 32),
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(
                              '${DateTime.now().hour < 12 ? 'Buen día' : DateTime.now().hour < 19 ? 'Buenas tardes' : 'Buenas noches'}, ${config.nombreFinca}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: context
                                          .tono(LactoColors.azulTinta)))),
                      const SizedBox(width: 8),
                    ]),
                    Text(
                        '${config.municipio}  ·  ${DateFormat('dd/MM/yyyy').format(DateTime.now())}  ·  ${ganaderia.perfilActivo.etiquetaCorta}',
                        style:
                            TextStyle(color: context.tono(LactoColors.piedra))),
                    const SizedBox(height: 10),
                    if (wide)
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: izquierda),
                            const SizedBox(width: 20),
                            Expanded(child: derecha)
                          ])
                    else ...[izquierda, const SizedBox(height: 16), derecha]
                  ]);
            });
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
          final minutos = data == null
              ? 0
              : DateTime.now()
                  .toUtc()
                  .difference(data.actualizadoUtc)
                  .inMinutes;
          if (data != null &&
              data.desdeCache &&
              (minutos >= 360 || minutos < 0)) {
            return ListTile(
                title: Text('${data.municipio} · Pronóstico vencido'),
                subtitle: Text(
                    'Open-Meteo · ${DateFormat('dd/MM HH:mm').format(data.actualizadoUtc.toLocal())} · ${minutos < 0 ? "Revisa la hora" : "Hace ${minutos ~/ 60} h"}'),
                trailing: IconButton(
                    onPressed: onRefresh,
                    tooltip: 'Actualizar pronóstico',
                    icon: const Icon(Icons.refresh)));
          }
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: LactoDecor.card(context),
            child: data == null
                ? Row(children: [
                    Icon(Icons.cloud_outlined,
                        color: context.tono(LactoColors.azulTinta)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(snapshot.hasError
                            ? 'Clima no disponible. Puedes reintentar.'
                            : 'Consultando el pronóstico…')),
                    IconButton(
                        onPressed: onRefresh,
                        tooltip: 'Actualizar pronóstico',
                        icon: const Icon(Icons.refresh)),
                  ])
                : Row(children: [
                    const Icon(Icons.wb_cloudy_outlined,
                        color: LactoColors.maiz),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('${data.municipio} · Pronóstico',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          Text(
                              'Humedad ${data.humedadRelativa}% · Lluvia ${data.probabilidadLluvia}%',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: context.tono(LactoColors.piedra))),
                          Text(
                              'Open-Meteo · ${DateFormat('HH:mm').format(data.actualizadoUtc.toLocal())}${data.desdeCache ? ' · Guardado hace $minutos min' : ''}',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: context.tono(LactoColors.piedra))),
                        ])),
                    Text('${data.temperaturaC.toStringAsFixed(0)}°',
                        style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: context.tono(LactoColors.azulTinta))),
                    IconButton(
                        onPressed: onRefresh,
                        tooltip: 'Actualizar pronóstico',
                        icon: const Icon(Icons.refresh, size: 19)),
                  ]),
          );
        },
      );
}

class _HeroMetrics extends StatelessWidget {
  final VoidCallback onPanel;
  const _HeroMetrics(
      {required this.onPanel,
      required this.ordenados,
      required this.declarados,
      required this.entregados,
      required this.operativo,
      required this.recibidos,
      required this.rechazo,
      required this.planta,
      required this.libres});
  final double ordenados, declarados, entregados, recibidos, rechazo, libres;
  final bool operativo, planta;
  @override
  Widget build(BuildContext context) {
    final base = operativo ? recibidos : ordenados;
    final valor = operativo ? entregados : ordenados - libres;
    final f = base > 0 ? (valor / base).clamp(0.0, 1.0) : 0.0;
    return ResumenJornada(
        onPanel: onPanel,
        titulo: operativo
            ? planta
                ? 'Leche recibida en planta'
                : 'Recepción de hoy'
            : 'Producción de hoy',
        cantidad: base,
        fraccion: f,
        etiqueta: base == 0
            ? 'Toca para ver tus indicadores'
            : '${(100 * f).round()} % ${operativo ? 'aceptado' : 'con destino asignado'} · Ver detalle',
        datos: [
          if (!operativo) ('Disponible', libres),
          ('Por confirmar', declarados),
          ('Aceptados', entregados),
          if (operativo || rechazo > 0) ('Rechazados', rechazo)
        ]);
  }
}

class _TendenciaOrdeno extends StatelessWidget {
  const _TendenciaOrdeno({required this.registros});
  final List<RegistroOrdenoModel> registros;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dias = List.generate(
        7,
        (index) => DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: 6 - index)));
    final litros = dias
        .map((dia) => registros.where((registro) {
              final fecha = registro.fechaUtc.toLocal();
              return fecha.year == dia.year &&
                  fecha.month == dia.month &&
                  fecha.day == dia.day;
            }).fold<double>(0, (sum, registro) => sum + registro.litros))
        .toList();
    final maximo =
        litros.fold<double>(0, (max, valor) => valor > max ? valor : max);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: LactoDecor.card(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Producción · últimos 7 días',
            style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        if (maximo <= 0)
          Text('Aún no hay registros suficientes para mostrar una tendencia.',
              style: TextStyle(
                  fontSize: 12, color: context.tono(LactoColors.piedra)))
        else ...[
          Text(
              '${litros.reduce((a, b) => a + b).toStringAsFixed(1)} L en la semana',
              style: TextStyle(color: context.tono(LactoColors.piedra))),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final (i, n) in litros.indexed)
              Expanded(
                  child: Semantics(
                      label:
                          '${DateFormat('dd/MM').format(dias[i])}, $n litros',
                      excludeSemantics: true,
                      child: Tooltip(
                          message: '$n L',
                          child: Column(children: [
                            FittedBox(
                                child: Text(n.toStringAsFixed(1),
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold))),
                            const SizedBox(height: 6),
                            Container(
                                width: 24,
                                height: n == 0 ? 2 : 100 * n / maximo,
                                decoration: BoxDecoration(
                                    color: i == 6
                                        ? context.tono(LactoColors.terracota)
                                        : context.tono(LactoColors.cobalto),
                                    borderRadius: BorderRadius.circular(6))),
                            const SizedBox(height: 6),
                            FittedBox(
                                child: Text(const [
                              'Lu',
                              'Ma',
                              'Mi',
                              'Ju',
                              'Vi',
                              'Sá',
                              'Do'
                            ][dias[i].weekday - 1]))
                          ]))))
          ]),
        ],
      ]),
    );
  }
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
          decoration: LactoDecor.card(context),
          child: Row(children: [
            Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                    color: context.tono(LactoColors.azulTintaSuave),
                    borderRadius: BorderRadius.circular(11)),
                child: Icon(item.icon,
                    size: 19, color: context.tono(LactoColors.azulTinta))),
            const SizedBox(width: 11),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(item.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(item.detail,
                      style: TextStyle(
                          fontSize: 12,
                          color: context.tono(LactoColors.piedra))),
                ])),
            Text(DateFormat('HH:mm').format(item.date.toLocal()),
                style: TextStyle(
                    fontSize: 11, color: context.tono(LactoColors.piedra))),
          ]),
        ),
      );
}

class _MasGrid extends StatelessWidget {
  const _MasGrid({required this.onOpen});
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final produccion = const [
      ('Mi finca', 'finca', Icons.home_work_outlined),
      ('Ganado', 'ganado', Icons.agriculture_outlined),
      ('Ordeño', 'ordeno', Icons.water_drop_outlined),
      ('Entregas', 'entregas', Icons.local_shipping_outlined),
      ('Mi dinero', 'balance', Icons.account_balance_wallet_outlined),
      ('Mapa de campo', 'mapa', Icons.map_outlined),
    ];
    final negocio = const [
      ('Pagos', 'pagos', Icons.payments_outlined),
      ('Gastos', 'gastos', Icons.receipt_long_outlined),
      ('Estado de cuenta', 'balance', Icons.account_balance_wallet_outlined),
      ('Indicadores', 'panel', Icons.bar_chart_rounded),
      ('Simulador A/B', 'simulador', Icons.compare_arrows_rounded),
      ('Trámites y documentos', 'documentos', Icons.folder_open_outlined),
      ('Mi organización', 'sync', Icons.cloud_sync_outlined),
    ];
    final herramientas = const [
      ('Sanidad', 'sanidad', Icons.medical_services_outlined),
      ('Tiempo y pronóstico', 'clima', Icons.wb_cloudy_outlined),
      ('Trabajo de campo', 'trabajo', Icons.explore_outlined),
      ('Territorio y recursos', 'territorio', Icons.terrain_outlined),
      ('Agenda de campo', 'agenda', Icons.calendar_month_outlined),
      ('Calculadora de campo', 'calculadora', Icons.calculate_outlined),
      ('Mis avisos', 'avisos', Icons.notifications_outlined),
    ];
    final aprender = const [
      ('Capacitación', 'aprende', Icons.menu_book_outlined),
      ('Active Recall', 'activerecall', Icons.school_outlined),
      ('Noticias y comunidad', 'noticias', Icons.newspaper_outlined),
      ('LactoIA', 'lactoia', Icons.spa_outlined),
    ];
    return SingleChildScrollView(
      padding: EspacioCampo.margen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.tune_rounded),
              title: const Text('Personalizar mi jornada'),
              subtitle: Text(VistaV9.de(context)?.avanzado == true
                  ? 'Modo avanzado'
                  : 'Modo sencillo'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onOpen('vista')),
          const TituloCampo('Mi producción',
              subtitulo: 'Ganado, ordeño, entregas y sanidad'),
          AccionesCampo(produccion, onOpen, compacto: true),
          const SizedBox(height: 16),
          AccionesCampo([
            herramientas.firstWhere((e) => e.$2 == 'calculadora'),
            aprender.first,
            herramientas.firstWhere((e) => e.$2 == 'clima'),
            aprender.firstWhere((e) => e.$2 == 'noticias'),
            herramientas.firstWhere((e) => e.$2 == 'agenda'),
            negocio.firstWhere((e) => e.$2 == 'balance'),
          ], onOpen, compacto: true),
          for (final (titulo, icono, items) in [
            (
              'Mi negocio',
              Icons.storefront_outlined,
              negocio.where((e) => e.$2 != 'balance').toList()
            ),
            (
              'Herramientas de campo',
              Icons.handyman_outlined,
              herramientas
                  .where(
                      (x) => !{'calculadora', 'clima', 'agenda'}.contains(x.$2))
                  .toList()
            ),
            (
              'Aprender y compartir',
              Icons.school_outlined,
              aprender.skip(1).where((e) => e.$2 != 'noticias').toList()
            )
          ])
            ExpansionTile(
                key: PageStorageKey(titulo),
                leading: Icon(icono),
                title: Text(titulo),
                children: [AccionesCampo(items, onOpen, compacto: true)]),
        ],
      ),
    );
  }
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
                    color: selected
                        ? Colors.white
                        : LactoColors.textoSobreOscuroSuave),
                const SizedBox(width: 12),
                Text(section.label,
                    style: TextStyle(
                        color: selected
                            ? Colors.white
                            : LactoColors.oscuroTextoPrincipal,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500)),
              ])),
        ),
      );
}

class _ConnectionBadge extends StatelessWidget {
  const _ConnectionBadge({required this.connected});
  final bool connected;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
            color: connected
                ? context.tono(LactoColors.verdeSuave)
                : context.tono(LactoColors.neutroSuave),
            borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(connected ? Icons.wifi_rounded : Icons.cloud_off_outlined,
              size: 16,
              color: connected
                  ? context.tono(LactoColors.verdeFuncional)
                  : context.tono(LactoColors.grisNeutro)),
          const SizedBox(width: 6),
          Text(connected ? 'Red disponible' : 'Sin conexión',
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
        color: context.tono(Colors.white),
        shape: RoundedRectangleBorder(
            side: BorderSide(color: context.tono(LactoColors.borde)),
            borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(detail),
          trailing:
              onTap == null ? null : const Icon(Icons.chevron_right_rounded),
        ),
      );
}
