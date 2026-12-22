import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart' show DateFormat;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/suelo_campo.dart';
import '../../data/repositories/trabajo_campo.dart';
import '../../data/services/busqueda_lugar_service.dart';
import '../../data/services/captura_campo.dart';
import '../../data/services/herramientas.dart';
import '../../data/services/territorio.dart';
import '../widgets/captura_campo.dart';
import 'cartografia.dart';
import 'suelo_campo.dart';
import 'trabajo_campo.dart';

enum CapaMapa { calles, satelite, limites, mbtiles }

/// Construye la URI de navegación en Google Maps sin API key:
/// - Android: `geo:<lat>,<lng>?q=<lat>,<lng>(<etiqueta>)`
/// - Linux / escritorio / fallback: `https://www.google.com/maps/search/?api=1&query=<lat>,<lng>`
Uri uriGoogleMaps(
  double lat,
  double lon, {
  String etiqueta = '',
  required bool esAndroid,
}) {
  final latS = lat.toStringAsFixed(6);
  final lonS = lon.toStringAsFixed(6);
  if (esAndroid) {
    final nombre =
        etiqueta.trim().isEmpty ? 'Ubicación LactoRuta' : etiqueta.trim();
    return Uri.parse(
      'geo:$latS,$lonS?q=$latS,$lonS(${Uri.encodeComponent(nombre)})',
    );
  }
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '$latS,$lonS',
  });
}

/// Abre una ubicación real en Google Maps (Android `geo:` con fallback web)
/// o en el navegador del sistema (Ubuntu Linux), manejando errores sin crashear.
Future<bool> abrirEnGoogleMaps(
  BuildContext context,
  double lat,
  double lon, {
  String etiqueta = '',
}) async {
  try {
    if (Platform.isAndroid) {
      final geoUri =
          uriGoogleMaps(lat, lon, etiqueta: etiqueta, esAndroid: true);
      if (await launchUrl(geoUri, mode: LaunchMode.externalApplication)) {
        return true;
      }
    }
    final webUri =
        uriGoogleMaps(lat, lon, etiqueta: etiqueta, esAndroid: false);
    if (await launchUrl(webUri, mode: LaunchMode.externalApplication)) {
      return true;
    }
  } catch (_) {}
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'No se pudo abrir Google Maps ni el navegador en este dispositivo.',
        ),
      ),
    );
  }
  return false;
}

class MapaCampo extends StatefulWidget {
  const MapaCampo({
    super.key,
    this.finca = '',
    this.tileProvider,
    this.capaInicial = CapaMapa.calles,
    this.buscadorLugares,
    this.proveedorUbicacion,
    this.proveedorPermisoGps,
  });

  final String finca;
  final TileProvider? tileProvider;
  final CapaMapa capaInicial;
  final BusquedaLugarService? buscadorLugares;
  final Future<String?> Function()? proveedorUbicacion;
  final Future<String> Function()? proveedorPermisoGps;

  @override
  State<MapaCampo> createState() => _MapaState();
}

class _MapaState extends State<MapaCampo> {
  static const _userAgentPackage = 'bo.upds.agroacopio.agroacopio_tarija';
  static const _urlCalles =
      'https://a.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png';
  static const _urlCallesFallback =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}';
  static const _urlSatelite =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

  static const _centrosZona = [
    LatLng(-21.5355, -64.7296), // Valle Central (Tarija / San Lorenzo)
    LatLng(-22.0200, -64.5500), // Sur (Padcaya / Bermejo)
    LatLng(-21.4500, -63.5500), // Chaco (Villa Montes / Yacuiba)
  ];

  late final repo = Territorio(context.read<CapturaCampo>().db);
  final MapController _mapCtrl = MapController();
  late final TileProvider _tileProvider =
      widget.tileProvider ?? NetworkTileProvider(silenceExceptions: true);
  late final BusquedaLugarService _buscador =
      widget.buscadorLugares ?? BusquedaLugarService();

  final TextEditingController _busquedaCtrl = TextEditingController();
  Timer? _debounceBusqueda;
  List<SugerenciaLugar> _sugerencias = const [];
  bool _buscandoLugares = false;
  bool _mostrarSugerencias = false;
  SugerenciaLugar? _lugarSeleccionado;
  List<Lugar> _lugaresActuales = const [];

  int zona = 0;
  late CapaMapa _capa = widget.capaInicial;
  bool _sinRed = false;
  bool _falloTiles = false;
  bool medir = false;
  List<Coordenada> vertices = [];
  List<Trabajo> trabajos = [];
  Coordenada? _gpsActual;
  double _gpsPrecisionMetros = 35.0;
  String? _gpsEtiqueta;
  TrabajoRepository get memoria => TrabajoRepository(repo.db, widget.finca);
  SueloRepository get suelo => SueloRepository(repo.db, widget.finca);
  bool soloFavoritos = false;
  Set<String> favoritos = {};

  bool buscandoGps = false;
  String? estadoGps;
  String? accionGps;
  bool _mostrarBannerPermiso = false;

  late final espacio = repo.espacio();
  late Future<(List, List<Lugar>, String)> datos;
  double? progreso;
  http.Client? descarga;

  @override
  void initState() {
    super.initState();
    datos = leer();
    _comprobarRed();
    _iniciarUbicacionAutomatica();
  }

  Future<void> _comprobarRed() async {
    try {
      final res = await Connectivity().checkConnectivity();
      final offline = res.every((r) => r == ConnectivityResult.none);
      if (mounted && offline != _sinRed) {
        setState(() => _sinRed = offline);
      }
    } catch (_) {}
  }

  Future<void> _iniciarUbicacionAutomatica() async {
    if (!Platform.isAndroid && widget.proveedorUbicacion == null) return;
    try {
      final permiso = widget.proveedorPermisoGps != null
          ? await widget.proveedorPermisoGps!()
          : await Herramientas.permisoEstado('gps');
      if (!mounted) return;
      if (permiso == 'concedido') {
        await obtenerUbicacionMapa(abrirFormulario: false);
      } else {
        setState(() {
          _mostrarBannerPermiso = true;
          accionGps = permiso == 'bloqueado' ? 'ajustes' : 'solicitar';
        });
      }
    } catch (_) {}
  }

  @override
  void didUpdateWidget(MapaCampo old) {
    super.didUpdateWidget(old);
    if (old.finca != widget.finca) {
      trabajos = [];
      vertices = [];
      medir = false;
      favoritos = {};
      soloFavoritos = false;
      datos = leer();
    }
  }

  @override
  void dispose() {
    _debounceBusqueda?.cancel();
    _busquedaCtrl.dispose();
    descarga?.close();
    descarga = null;
    _mapCtrl.dispose();
    super.dispose();
  }

  void _alCambiarBusqueda(String valor) {
    _debounceBusqueda?.cancel();
    final q = valor.trim();
    if (q.isEmpty) {
      setState(() {
        _sugerencias = const [];
        _buscandoLugares = false;
        _mostrarSugerencias = false;
      });
      return;
    }

    // Sugerencias locales inmediatas (offline) mientras corre el debounce de red.
    final locales =
        _buscador.buscarLocal(q, lugaresGuardados: _lugaresActuales);
    setState(() {
      _sugerencias = locales;
      _mostrarSugerencias = true;
      _buscandoLugares = !_sinRed && q.length >= 3;
    });

    _debounceBusqueda = Timer(const Duration(milliseconds: 650), () async {
      if (!mounted) return;
      final res = await _buscador.buscar(
        q,
        lugaresGuardados: _lugaresActuales,
        latReferencia: _gpsActual?.lat ?? _centrosZona[zona].latitude,
        lonReferencia: _gpsActual?.lon ?? _centrosZona[zona].longitude,
      );
      if (!mounted || _busquedaCtrl.text.trim() != q) return;
      setState(() {
        _sugerencias = res;
        _buscandoLugares = false;
        _mostrarSugerencias = true;
      });
    });
  }

  void _seleccionarSugerencia(SugerenciaLugar sug) {
    FocusScope.of(context).unfocus();
    setState(() {
      _lugarSeleccionado = sug;
      _mostrarSugerencias = false;
      _busquedaCtrl.text = sug.titulo;
      if (_capa == CapaMapa.mbtiles) {
        _capa = CapaMapa.calles;
      }
    });
    _centrarMapa(LatLng(sug.lat, sug.lon), 15.0);
  }

  Future<void> cambiarFavorito(String id) async {
    final finca = widget.finca;
    final marcar = !favoritos.contains(id);
    try {
      await suelo.favorito(id, marcar);
      if (!mounted || widget.finca != finca) return;
      setState(() {
        if (marcar) {
          favoritos.add(id);
        } else {
          favoritos.remove(id);
          if (favoritos.isEmpty) soloFavoritos = false;
        }
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo cambiar el favorito.')),
        );
      }
    }
  }

  Future<void> guardarParcela() async {
    String nombre = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: const Text('Guardar parcela'),
        content: TextField(
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Nombre de la parcela'),
          onChanged: (v) => nombre = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final hora = DateTime.now().millisecondsSinceEpoch;
      await memoria.guardar(
        tipo: 'parcela',
        nombre: nombre,
        puntos: [for (final v in vertices) (pos: v, tramo: 0, ms: hora)],
      );
      if (mounted) {
        medir = false;
        vertices = [];
        recargar();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Revisa el nombre, las esquinas y el espacio disponible.',
            ),
          ),
        );
      }
    }
  }

  Future<(List, List<Lugar>, String)> leer() async {
    final z = zona, finca = widget.finca;
    final fila = await repo.paquete(z);
    final lista = await memoria.historial();
    final estrellas = await suelo.favoritos();
    final lugares = await repo.lugares(todos: true);
    if (mounted && finca == widget.finca && z == zona) {
      trabajos = lista;
      favoritos = estrellas;
      _lugaresActuales = lugares;
      if (favoritos.isEmpty) soloFavoritos = false;
    }
    final raw = fila?.data['datos'] as String? ?? await repo.incluida(z);
    return (
      jsonDecode(raw) as List,
      lugares,
      '${fila == null ? 'Base incluida' : 'Descarga del ${DateFormat('dd/MM').format(DateTime.fromMillisecondsSinceEpoch(fila.data['fecha']))}'} · ${raw.length ~/ 1024} KB'
    );
  }

  void recargar() {
    if (mounted) {
      setState(() {
        datos = leer();
      });
    }
  }

  void _centrarMapa([LatLng? destino, double zoom = 11.4]) {
    final target = destino ?? _centrosZona[zona];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _capa == CapaMapa.mbtiles) return;
      try {
        _mapCtrl.move(target, zoom);
      } catch (_) {}
    });
  }

  void _onTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (!mounted || _falloTiles) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_falloTiles) {
        setState(() => _falloTiles = true);
      }
    });
  }

  Future<void> obtenerUbicacionMapa({bool abrirFormulario = false}) async {
    if (buscandoGps) return;
    setState(() {
      buscandoGps = true;
      estadoGps = 'Obteniendo tu ubicación…';
      accionGps = null;
      _mostrarBannerPermiso = false;
    });
    try {
      final raw = widget.proveedorUbicacion != null
          ? await widget.proveedorUbicacion!()
          : await CapturaCampo.obtener<String>('gps');
      if (!mounted) return;
      final punto = posicion(raw ?? '');
      if (punto != null) {
        final detalleMatch = RegExp(r'\(([^)]+)\)').firstMatch(raw ?? '');
        final detalle = detalleMatch?.group(1);
        final precision = BusquedaLugarService.extraerPrecisionMetros(raw);
        setState(() {
          buscandoGps = false;
          _gpsActual = punto;
          _gpsPrecisionMetros = precision;
          _gpsEtiqueta = detalle == null
              ? 'Tu ubicación actual'
              : 'Tu ubicación actual ($detalle)';
          estadoGps = detalle == null
              ? 'Ubicación actual fijada'
              : 'Ubicación actual · $detalle';
          accionGps = null;
        });
        _centrarMapa(LatLng(punto.lat, punto.lon), 15.2);
        if (abrirFormulario) {
          await crear(punto);
        }
      } else {
        setState(() {
          buscandoGps = false;
          estadoGps = 'Sin señal satelital — toca el mapa o busca un lugar';
          accionGps = null;
        });
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        buscandoGps = false;
        _mostrarBannerPermiso = true;
        if (e.code == 'permiso_bloqueado') {
          estadoGps =
              'Permiso de ubicación bloqueado. Ábrelo en Ajustes o toca el mapa.';
          accionGps = 'ajustes';
        } else if (e.code == 'ubicacion_apagada') {
          estadoGps =
              'Ubicación del teléfono apagada. Actívala o toca el mapa.';
          accionGps = 'ubicacion';
        } else {
          estadoGps =
              e.message ?? 'Sin permiso de ubicación. Toca el mapa para fijar.';
          accionGps = 'solicitar';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        buscandoGps = false;
        estadoGps = 'Sin señal satelital — toca el mapa o busca un lugar';
        accionGps = null;
      });
    }
  }

  Future<void> descargar() async {
    final client = http.Client();
    setState(() {
      descarga = client;
      progreso = 0;
    });
    try {
      await repo.descargar(zona, client, (d) {
        if (mounted && descarga == client) setState(() => progreso = d);
      }, () => descarga != client);
    } catch (_) {
      if (mounted && descarga == client) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Se conserva el mapa previo. Revisa la conexión.'),
          ),
        );
      }
    } finally {
      client.close();
      if (mounted && descarga == client) {
        descarga = null;
        progreso = null;
        recargar();
      }
    }
  }

  Future<void> _mostrarDetalleMarcador({
    required String titulo,
    required String subtitulo,
    required double lat,
    required double lon,
    bool ofrecerGuardar = false,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                titulo,
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(subtitulo, style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: 6),
              SelectableText(
                '${lat.toStringAsFixed(6)}, ${lon.toStringAsFixed(6)}',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('btn_abrir_google_maps'),
                onPressed: () {
                  Navigator.pop(ctx);
                  abrirEnGoogleMaps(context, lat, lon, etiqueta: titulo);
                },
                icon: const Icon(Icons.directions_outlined),
                label: const Text('Abrir en Google Maps'),
              ),
              if (ofrecerGuardar) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    crear((lat: lat, lon: lon), titulo);
                  },
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: const Text('Guardar parada o finca'),
                ),
              ],
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _centrarMapa(LatLng(lat, lon), 15.8);
                },
                icon: const Icon(Icons.center_focus_strong),
                label: const Text('Acercar en este mapa'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> crear([Coordenada? coords, String? nombreInicial]) async {
    final x = TextEditingController(text: coords?.lat.toStringAsFixed(6)),
        y = TextEditingController(text: coords?.lon.toStringAsFixed(6)),
        nombre = TextEditingController(text: nombreInicial ?? '');
    String tipo = tiposLugar.first;
    bool guardando = false;
    final key = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, actualizar) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            18,
            0,
            18,
            24 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: Form(
            key: key,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Lugar privado', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: tipo,
                  items: [
                    for (final t in tiposLugar)
                      DropdownMenuItem(value: t, child: Text(t))
                  ],
                  onChanged: (v) => tipo = v!,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: nombre,
                  decoration:
                      const InputDecoration(labelText: 'Nombre del lugar'),
                  validator: (v) =>
                      v!.trim().isEmpty ? 'Escribe un nombre' : null,
                ),
                for (final (t, max, label) in [
                  (x, 90, 'Latitud'),
                  (y, 180, 'Longitud')
                ])
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: TextFormField(
                      controller: t,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                      decoration: InputDecoration(labelText: label),
                      validator: (v) =>
                          (double.tryParse(v!.replaceAll(',', '.'))?.abs() ??
                                      999) <=
                                  max
                              ? null
                              : 'Coordenada inválida',
                    ),
                  ),
                TextButton.icon(
                  onPressed: () async {
                    final p = posicion(await capturar<String>(ctx, 'gps') ?? '');
                    if (p != null && ctx.mounted) {
                      x.text = p.lat.toStringAsFixed(6);
                      y.text = p.lon.toStringAsFixed(6);
                    }
                  },
                  icon: const Icon(Icons.my_location),
                  label: const Text('Mi ubicación · usar GPS una vez'),
                ),
                if (coords != null)
                  OutlinedButton.icon(
                    onPressed: () => abrirEnGoogleMaps(
                      ctx,
                      coords.lat,
                      coords.lon,
                      etiqueta: nombre.text.trim().isEmpty
                          ? tipo
                          : nombre.text.trim(),
                    ),
                    icon: const Icon(Icons.directions_outlined),
                    label: const Text('Abrir en Google Maps'),
                  ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: guardando
                      ? null
                      : () async {
                          if (!key.currentState!.validate()) return;
                          actualizar(() => guardando = true);
                          await repo.guardar(nombre.text, tipo, (
                            lat: double.parse(x.text.replaceAll(',', '.')),
                            lon: double.parse(y.text.replaceAll(',', '.')),
                          ));
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: const Text('Guardar lugar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    recargar();
  }

  List<Polygon> _construirPoligonosMunicipios(
      List zonasData, bool mostrarTiles) {
    const paleta = [
      Color(0xFFC9DFBB),
      Color(0xFFA9D3BB),
      Color(0xFFE2DEB6),
      Color(0xFFB2D3C8),
      Color(0xFFC5E5D7),
    ];
    final result = <Polygon>[];
    for (final (i, f) in zonasData.indexed) {
      final nombre = f['properties']?['shapeName']?.toString() ?? '';
      final geom = f['geometry']?['coordinates'];
      if (geom is! List) continue;
      final anillos = <List<LatLng>>[];
      void extraer(dynamic nodo) {
        if (nodo is List && nodo.isNotEmpty) {
          if (nodo.first is List &&
              (nodo.first as List).isNotEmpty &&
              (nodo.first as List).first is num) {
            final pts = <LatLng>[];
            for (final pt in nodo) {
              if (pt is List && pt.length >= 2) {
                pts.add(
                    LatLng((pt[1] as num).toDouble(), (pt[0] as num).toDouble()));
              }
            }
            if (pts.length >= 3) anillos.add(pts);
          } else {
            for (final sub in nodo) {
              extraer(sub);
            }
          }
        }
      }

      extraer(geom);
      for (final (idx, ring) in anillos.indexed) {
        result.add(
          Polygon(
            points: ring,
            color: mostrarTiles
                ? paleta[i % paleta.length].withValues(alpha: 0.14)
                : paleta[i % paleta.length].withValues(alpha: 0.80),
            borderColor: const Color(0xFF16805B),
            borderStrokeWidth: mostrarTiles ? 1.2 : 1.7,
            label: idx == 0 ? nombre : null,
            labelStyle: TextStyle(
              color: const Color(0xFF0F2942),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              backgroundColor: Colors.white.withValues(alpha: 0.72),
            ),
          ),
        );
      }
    }
    return result;
  }

  List<Polyline> _construirTrazos() {
    final lineas = <Polyline>[];
    for (final t in trabajos) {
      final segmentos = <int, List<LatLng>>{};
      for (final p in t.puntos) {
        segmentos
            .putIfAbsent(p.tramo, () => [])
            .add(LatLng(p.pos.lat, p.pos.lon));
      }
      for (final pts in segmentos.values) {
        if (pts.length >= 2) {
          lineas.add(
            Polyline(
              points: t.tipo == 'parcela' ? [...pts, pts.first] : pts,
              strokeWidth: 3.0,
              color: t.tipo == 'parcela'
                  ? const Color(0xFFD95D39)
                  : const Color(0xFF0F2942),
            ),
          );
        }
      }
    }
    if (vertices.length >= 2) {
      final pts = [for (final v in vertices) LatLng(v.lat, v.lon)];
      lineas.add(
        Polyline(
          points: vertices.length >= 3 ? [...pts, pts.first] : pts,
          strokeWidth: 3.0,
          color: const Color(0xFF902254),
        ),
      );
    }
    return lineas;
  }

  List<Marker> _construirMarcadores(List<Lugar> lugares) {
    final markers = <Marker>[];
    for (final (i, l) in lugares.indexed) {
      markers.add(
        Marker(
          point: LatLng(l.lat, l.lon),
          width: 42,
          height: 42,
          child: Tooltip(
            message: '${l.nombre} (${l.tipo})',
            child: GestureDetector(
              onTap: () => _mostrarDetalleMarcador(
                titulo: l.nombre,
                subtitulo: l.tipo,
                lat: l.lat,
                lon: l.lon,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: l.id.isEmpty
                      ? const Color(0xFFD95D39)
                      : const Color(0xFF0F2942),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.2),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Marcador de sugerencia buscada/seleccionada
    if (_lugarSeleccionado case final sel?) {
      markers.add(
        Marker(
          point: LatLng(sel.lat, sel.lon),
          width: 48,
          height: 48,
          child: Tooltip(
            message: sel.titulo,
            child: GestureDetector(
              onTap: () => _mostrarDetalleMarcador(
                titulo: sel.titulo,
                subtitulo: sel.subtitulo,
                lat: sel.lat,
                lon: sel.lon,
                ofrecerGuardar: true,
              ),
              child: const Icon(
                Icons.location_on_rounded,
                key: Key('pin_lugar_buscado'),
                color: Color(0xFFD95D39),
                size: 42,
                shadows: [
                  Shadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Pin azul moderno de ubicación actual del usuario
    if (_gpsActual case final gps?) {
      markers.add(
        Marker(
          point: LatLng(gps.lat, gps.lon),
          width: 34,
          height: 34,
          child: Tooltip(
            message: _gpsEtiqueta ?? 'Tu ubicación actual',
            child: GestureDetector(
              onTap: () => _mostrarDetalleMarcador(
                titulo: _gpsEtiqueta ?? 'Tu ubicación actual',
                subtitulo:
                    'Precisión estimada ±${_gpsPrecisionMetros.round()} m',
                lat: gps.lat,
                lon: gps.lon,
                ofrecerGuardar: true,
              ),
              child: Container(
                key: const Key('pin_ubicacion_actual'),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    for (final v in vertices) {
      markers.add(
        Marker(
          point: LatLng(v.lat, v.lon),
          width: 14,
          height: 14,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF902254),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
          ),
        ),
      );
    }
    return markers;
  }

  Widget _construirMapaInteractivo(
    List zonasData,
    List<Lugar> lugares, {
    required MapController controller,
    bool pantallaCompleta = false,
  }) {
    final mostrarCalles = _capa == CapaMapa.calles;
    final mostrarSatelite = _capa == CapaMapa.satelite;
    final mostrarTiles = mostrarCalles || mostrarSatelite;
    final sinConexionVisual = mostrarTiles && (_sinRed || _falloTiles);
    final poligonos = _construirPoligonosMunicipios(zonasData, mostrarTiles);
    final polilineas = _construirTrazos();
    final marcadores = _construirMarcadores(lugares);

    return Stack(
      children: [
        FlutterMap(
          key: const ValueKey('flutter_map_principal'),
          mapController: controller,
          options: MapOptions(
            initialCenter: _gpsActual != null
                ? LatLng(_gpsActual!.lat, _gpsActual!.lon)
                : _centrosZona[zona],
            initialZoom: _gpsActual != null ? 15.0 : 11.2,
            minZoom: 6,
            maxZoom: 18,
            backgroundColor: const Color(0xFFEAF0F6),
            onTap: (_, latLng) {
              final coord = (lat: latLng.latitude, lon: latLng.longitude);
              if (medir) {
                setState(() => vertices = [...vertices, coord]);
              } else if (!pantallaCompleta) {
                crear(coord);
              }
            },
            onLongPress: (_, latLng) {
              if (!medir && !pantallaCompleta) {
                crear((lat: latLng.latitude, lon: latLng.longitude));
              }
            },
          ),
          children: [
            // Base offline siempre debajo para que el mapa jamás quede en blanco sin señal.
            PolygonLayer(polygons: poligonos),
            if (mostrarCalles)
              TileLayer(
                urlTemplate: _urlCalles,
                fallbackUrl: _urlCallesFallback,
                userAgentPackageName: _userAgentPackage,
                tileProvider: _tileProvider,
                maxNativeZoom: 19,
                errorTileCallback: _onTileError,
              ),
            if (mostrarSatelite)
              TileLayer(
                urlTemplate: _urlSatelite,
                userAgentPackageName: _userAgentPackage,
                tileProvider: _tileProvider,
                maxNativeZoom: 18,
                errorTileCallback: _onTileError,
              ),
            if (mostrarTiles)
              PolygonLayer(
                polygons: [
                  for (final p in poligonos)
                    Polygon(
                      points: p.points,
                      color: Colors.transparent,
                      borderColor: mostrarSatelite
                          ? Colors.white.withValues(alpha: 0.65)
                          : const Color(0xFF16805B).withValues(alpha: 0.55),
                      borderStrokeWidth: 1.4,
                    ),
                ],
              ),
            if (_gpsActual case final gps?)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: LatLng(gps.lat, gps.lon),
                    radius: _gpsPrecisionMetros,
                    useRadiusInMeter: true,
                    color: const Color(0xFF2563EB).withValues(alpha: 0.16),
                    borderColor:
                        const Color(0xFF2563EB).withValues(alpha: 0.45),
                    borderStrokeWidth: 1.4,
                  ),
                ],
              ),
            if (polilineas.isNotEmpty) PolylineLayer(polylines: polilineas),
            if (marcadores.isNotEmpty) MarkerLayer(markers: marcadores),
            SimpleAttributionLayer.singleLink(
              text: mostrarCalles
                  ? '© OpenStreetMap contributors · HOT · GeoBolivia'
                  : mostrarSatelite
                      ? '© Esri · Maxar · GeoBolivia'
                      : 'Límites: GeoBolivia / geoBoundaries (sin señal)',
              onTap: mostrarCalles
                  ? () => launchUrl(
                        Uri.https('www.openstreetmap.org', '/copyright'),
                        mode: LaunchMode.externalApplication,
                      )
                  : null,
              backgroundColor: Colors.white.withValues(alpha: 0.88),
              foregroundColor: const Color(0xFF0F2942),
            ),
          ],
        ),
        // Etiqueta flotante superior izquierda: estado offline o ubicación actual fija
        if (sinConexionVisual)
          Positioned(
            top: 10,
            left: 10,
            right: 58,
            child: _pildoraFlotante(
              key: const Key('aviso_mapa_sin_senal'),
              fondo: const Color(0xFF0F2942).withValues(alpha: 0.92),
              icono: Icons.cloud_off_outlined,
              colorIcono: LactoColors.maiz,
              texto: 'Sin señal · mostrando límites guardados',
            ),
          )
        else if (_gpsActual case final gps?)
          Positioned(
            top: 10,
            left: 10,
            right: 58,
            child: GestureDetector(
              onTap: () => _centrarMapa(LatLng(gps.lat, gps.lon), 15.6),
              child: _pildoraFlotante(
                key: const Key('badge_ubicacion_actual'),
                fondo: Colors.white.withValues(alpha: 0.94),
                icono: Icons.my_location_rounded,
                colorIcono: const Color(0xFF2563EB),
                colorTexto: const Color(0xFF0F2942),
                texto:
                    'Tu ubicación actual · ±${_gpsPrecisionMetros.round()} m',
              ),
            ),
          ),
        // Controles flotantes redondeados a la derecha
        Positioned(
          top: 10,
          right: 10,
          child: Column(
            children: [
              _botonFlotante(
                key: const Key('btn_flotante_centrar_mi_ubicacion'),
                tooltip: 'Centrar en mi ubicación',
                icon: buscandoGps
                    ? Icons.gps_not_fixed_rounded
                    : Icons.my_location_rounded,
                iconColor: _gpsActual != null
                    ? const Color(0xFF2563EB)
                    : const Color(0xFF0F2942),
                onTap: () {
                  if (_gpsActual case final gps?) {
                    _centrarMapa(LatLng(gps.lat, gps.lon), 15.5);
                  } else if (Platform.isAndroid ||
                      widget.proveedorUbicacion != null) {
                    obtenerUbicacionMapa(abrirFormulario: false);
                  } else {
                    _centrarMapa(_centrosZona[zona], 11.4);
                  }
                },
              ),
              const SizedBox(height: 6),
              _botonFlotante(
                tooltip: 'Acercar',
                icon: Icons.add,
                onTap: () {
                  try {
                    final cam = controller.camera;
                    controller.move(cam.center, (cam.zoom + 1).clamp(6, 18));
                  } catch (_) {}
                },
              ),
              const SizedBox(height: 6),
              _botonFlotante(
                tooltip: 'Alejar',
                icon: Icons.remove,
                onTap: () {
                  try {
                    final cam = controller.camera;
                    controller.move(cam.center, (cam.zoom - 1).clamp(6, 18));
                  } catch (_) {}
                },
              ),
              if (!pantallaCompleta) ...[
                const SizedBox(height: 6),
                _botonFlotante(
                  tooltip: 'Pantalla completa',
                  icon: Icons.fullscreen_rounded,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _MapaPantallaCompleta(
                        titulo: zonas[zona],
                        zonas: zonasData,
                        lugares: lugares,
                        trabajos: trabajos,
                        vertices: vertices,
                        capaInicial: _capa == CapaMapa.mbtiles
                            ? CapaMapa.calles
                            : _capa,
                        centroInicial: _gpsActual != null
                            ? LatLng(_gpsActual!.lat, _gpsActual!.lon)
                            : _centrosZona[zona],
                        gpsActual: _gpsActual,
                        gpsPrecisionMetros: _gpsPrecisionMetros,
                        tileProvider: _tileProvider,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _pildoraFlotante({
    Key? key,
    required Color fondo,
    required IconData icono,
    required Color colorIcono,
    required String texto,
    Color colorTexto = Colors.white,
  }) =>
      Container(
        key: key,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 15, color: colorIcono),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                texto,
                style: TextStyle(
                  color: colorTexto,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );

  Widget _botonFlotante({
    Key? key,
    required String tooltip,
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = const Color(0xFF0F2942),
  }) =>
      Material(
        key: key,
        color: Colors.white.withValues(alpha: 0.94),
        elevation: 2.5,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Tooltip(
            message: tooltip,
            child: SizedBox(
              width: 38,
              height: 38,
              child: Icon(icon, size: 20, color: iconColor),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return FutureBuilder(
      future: datos,
      builder: (ctx, s) {
        final d = s.data;
        if (d == null) {
          return Center(
            child: Text(s.hasError ? 'Mapa no disponible' : 'Abriendo mapa…'),
          );
        }
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          children: [
            // Buscador moderno de lugares / comunidades / fincas con sugerencias automáticas
            Container(
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.outlineVariant),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                key: const Key('campo_busqueda_mapa'),
                controller: _busquedaCtrl,
                onChanged: _alCambiarBusqueda,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Buscar finca, comunidad o calle en Tarija…',
                  prefixIcon: Icon(Icons.search_rounded, color: c.primary),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  suffixIcon: (_buscandoLugares || _busquedaCtrl.text.isNotEmpty)
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_buscandoLugares)
                              const Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                ),
                              ),
                            if (_busquedaCtrl.text.isNotEmpty)
                              IconButton(
                                tooltip: 'Limpiar búsqueda',
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _busquedaCtrl.clear();
                                  _alCambiarBusqueda('');
                                  setState(() => _lugarSeleccionado = null);
                                },
                              ),
                          ],
                        )
                      : null,
                ),
              ),
            ),
            if (_mostrarSugerencias && _sugerencias.isNotEmpty)
              Container(
                key: const Key('lista_sugerencias_mapa'),
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.outlineVariant),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (idx, sug) in _sugerencias.take(6).indexed) ...[
                        if (idx > 0)
                          Divider(height: 1, color: c.outlineVariant),
                        ListTile(
                          dense: true,
                          leading: Icon(
                            sug.esLocal
                                ? Icons.location_on_outlined
                                : Icons.public_rounded,
                            color: sug.esLocal
                                ? const Color(0xFF16805B)
                                : const Color(0xFF2563EB),
                            size: 20,
                          ),
                          title: Text(
                            sug.titulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            sug.subtitulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: (sug.esLocal
                                      ? const Color(0xFF16805B)
                                      : const Color(0xFF2563EB))
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              sug.esLocal ? 'Local' : 'En línea',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: sug.esLocal
                                    ? const Color(0xFF16805B)
                                    : const Color(0xFF2563EB),
                              ),
                            ),
                          ),
                          onTap: () => _seleccionarSugerencia(sug),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            // Fila compacta: zona + acción principal Nuevo lugar (sin desbordes en 360dp)
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: zona,
                    isExpanded: true,
                    isDense: true,
                    decoration: const InputDecoration(
                      labelText: 'Zona de Tarija',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    items: [
                      for (final (i, z) in zonas.indexed)
                        DropdownMenuItem(
                          value: i,
                          child: Text(z, overflow: TextOverflow.ellipsis),
                        )
                    ],
                    onChanged: progreso != null
                        ? null
                        : (n) {
                            zona = n!;
                            vertices = [];
                            medir = false;
                            recargar();
                            _centrarMapa(_centrosZona[zona], 11.0);
                          },
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                    onPressed: medir ? null : crear,
                    icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                    label: const Text('Nuevo lugar'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Selector de 4 capas limpias: Calles (CartoDB), Satélite, Sin señal, MBTiles
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const Key('capa_calles'),
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.map_outlined, size: 16),
                    label: const Text('Calles'),
                    selected: _capa == CapaMapa.calles,
                    onSelected: (_) {
                      setState(() {
                        _capa = CapaMapa.calles;
                        _falloTiles = false;
                      });
                      _comprobarRed();
                    },
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    key: const Key('capa_satelite'),
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.satellite_alt_outlined, size: 16),
                    label: const Text('Satélite'),
                    selected: _capa == CapaMapa.satelite,
                    onSelected: (_) {
                      setState(() {
                        _capa = CapaMapa.satelite;
                        _falloTiles = false;
                      });
                      _comprobarRed();
                    },
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    key: const Key('capa_limites'),
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.layers_outlined, size: 16),
                    label: const Text('Sin señal'),
                    selected: _capa == CapaMapa.limites,
                    onSelected: (_) => setState(() => _capa = CapaMapa.limites),
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    key: const Key('capa_mbtiles'),
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.sd_storage_outlined, size: 16),
                    label: const Text('MBTiles'),
                    selected: _capa == CapaMapa.mbtiles,
                    onSelected: (_) => setState(() => _capa = CapaMapa.mbtiles),
                  ),
                ],
              ),
            ),
            // Banner compacto si falta permiso, está buscando GPS o hubo error (cuando ya fijó GPS, la píldora sobre el mapa lo muestra limpio)
            if (_gpsActual == null &&
                (_mostrarBannerPermiso || estadoGps != null)) ...[
              const SizedBox(height: 6),
              Container(
                key: const Key('banner_estado_gps'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _gpsActual != null
                      ? const Color(0xFF2563EB).withValues(alpha: 0.08)
                      : c.surfaceContainerHighest.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _gpsActual != null
                        ? const Color(0xFF2563EB).withValues(alpha: 0.25)
                        : c.outlineVariant,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      buscandoGps
                          ? Icons.gps_not_fixed
                          : _gpsActual != null
                              ? Icons.my_location_rounded
                              : Icons.location_off_outlined,
                      size: 18,
                      color: _gpsActual != null
                          ? const Color(0xFF2563EB)
                          : c.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        estadoGps ??
                            'Activa tu ubicación para centrar el mapa automáticamente.',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                    if (_gpsActual case final gps?)
                      TextButton(
                        onPressed: () => abrirEnGoogleMaps(
                          context,
                          gps.lat,
                          gps.lon,
                          etiqueta: 'Tu ubicación actual',
                        ),
                        child: const Text('Maps'),
                      )
                    else if (accionGps == 'ajustes')
                      const TextButton(
                        onPressed: CapturaCampo.abrirAjustes,
                        child: Text('Ajustes'),
                      )
                    else if (accionGps == 'ubicacion')
                      const TextButton(
                        onPressed: CapturaCampo.abrirUbicacion,
                        child: Text('Activar GPS'),
                      )
                    else if (Platform.isAndroid ||
                        widget.proveedorUbicacion != null)
                      TextButton(
                        key: const Key('btn_activar_ubicacion_banner'),
                        onPressed: buscandoGps
                            ? null
                            : () => obtenerUbicacionMapa(abrirFormulario: false),
                        child: const Text('Activar ubicación'),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            // Lienzo principal del mapa
            if (_capa == CapaMapa.mbtiles)
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Mapa detallado local (MBTiles)',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Usa un paquete MBTiles autorizado por tu organización para ver calles y relieve sin conexión a internet.',
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                MapaDetallado(zona: zona, lugares: d.$2),
                          ),
                        ),
                        icon: const Icon(Icons.layers_outlined),
                        label: const Text('Abrir mapa detallado MBTiles'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Container(
                key: const ValueKey('mapa_campo_lienzo'),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: c.outlineVariant),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: SizedBox(
                    height: (MediaQuery.sizeOf(context).height * .38)
                        .clamp(225.0, 480.0),
                    child: _construirMapaInteractivo(
                      d.$1,
                      d.$2,
                      controller: _mapCtrl,
                    ),
                  ),
                ),
              ),
            // Tarjeta contextual del lugar elegido en el buscador
            if (_lugarSeleccionado case final sel?) ...[
              const SizedBox(height: 8),
              Card(
                key: const Key('tarjeta_lugar_seleccionado'),
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded,
                              color: Color(0xFFD95D39)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sel.titulo,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15),
                                ),
                                Text(
                                  '${sel.subtitulo} · ${sel.lat.toStringAsFixed(5)}, ${sel.lon.toStringAsFixed(5)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Cerrar selección',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () =>
                                setState(() => _lugarSeleccionado = null),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          FilledButton.icon(
                            key: const Key('btn_usar_lugar_seleccionado'),
                            onPressed: () {
                              _centrarMapa(LatLng(sel.lat, sel.lon), 15.8);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Ubicación centrada en ${sel.titulo}.'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.check_circle_outline,
                                size: 17),
                            label: const Text('Usar este lugar'),
                          ),
                          OutlinedButton.icon(
                            key: const Key('btn_guardar_lugar_seleccionado'),
                            onPressed: () => crear(
                              (lat: sel.lat, lon: sel.lon),
                              sel.titulo,
                            ),
                            icon: const Icon(Icons.bookmark_add_outlined,
                                size: 17),
                            label: const Text('Guardar parada/finca'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => abrirEnGoogleMaps(
                              context,
                              sel.lat,
                              sel.lon,
                              etiqueta: sel.titulo,
                            ),
                            icon: const Icon(Icons.directions_outlined,
                                size: 17),
                            label: const Text('Abrir en Google Maps'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 6),
            if (medir) ...[
              const Text(
                'Toca las esquinas en orden, sin cruzar los lados. Amplía con dos dedos. La superficie es aproximada y no tiene valor catastral.',
              ),
              Text(
                '${vertices.length} puntos · ${superficieCampo(vertices).toStringAsFixed(1)} m² · ${(superficieCampo(vertices) / 10000).toStringAsFixed(3)} ha',
              ),
              Wrap(children: [
                TextButton(
                  onPressed: vertices.isEmpty
                      ? null
                      : () => setState(
                            () => vertices =
                                vertices.sublist(0, vertices.length - 1),
                          ),
                  child: const Text('Deshacer'),
                ),
                FilledButton(
                  onPressed: vertices.length < 3 ? null : guardarParcela,
                  child: const Text('Guardar parcela'),
                ),
              ]),
            ] else
              Text(
                'Toca el mapa para fijar una finca o un marcador para Google Maps · ${d.$3}.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, children: [
              if (Platform.isAndroid || widget.proveedorUbicacion != null)
                OutlinedButton.icon(
                  key: const Key('btn_gps_mapa'),
                  onPressed: medir || buscandoGps
                      ? null
                      : () => obtenerUbicacionMapa(abrirFormulario: false),
                  icon: buscandoGps
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location, size: 18),
                  label: Text(buscandoGps ? 'Ubicando…' : 'Mi ubicación'),
                ),
              if (widget.finca.isNotEmpty)
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Trabajo de campo')),
                        body: TrabajoCampo(memoria),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.route_outlined, size: 18),
                  label: const Text('Iniciar recorrido'),
                ),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MapaDetallado(zona: zona, lugares: d.$2),
                  ),
                ),
                icon: const Icon(Icons.layers_outlined, size: 18),
                label: const Text('Mapa detallado'),
              ),
              if (widget.finca.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    medir = !medir;
                    vertices = [];
                  }),
                  icon: const Icon(Icons.square_foot, size: 18),
                  label: Text(medir ? 'Cancelar medición' : 'Añadir parcela'),
                ),
            ]),
            const SizedBox(height: 8),
            if (widget.finca.isNotEmpty)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.grass_outlined),
                  title: const Text('Suelo y agua'),
                  subtitle: const Text(
                    'Parcelas, pasturas y resultados de laboratorio',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SueloCampo(suelo, [
                        for (final t in trabajos)
                          if (t.tipo == 'parcela' && t.cerrado) t
                      ]),
                    ),
                  ),
                ),
              ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('Mapa sin conexión'),
              subtitle: FutureBuilder<String>(
                future: espacio,
                builder: (_, sn) =>
                    Text(sn.data ?? 'Consultar almacenamiento'),
              ),
              children: [
                const Text(
                  'Los límites municipales de GeoBolivia quedan guardados sin conexión. Las calles (OpenStreetMap HOT / Esri) se guardan en caché automáticamente conforme navegas.',
                ),
                if (progreso != null) LinearProgressIndicator(value: progreso),
                Wrap(children: [
                  if (progreso == null) ...[
                    TextButton(
                      onPressed: descargar,
                      child: Text(
                        d.$3.startsWith('Base')
                            ? 'Descargar zona'
                            : 'Actualizar zona',
                      ),
                    ),
                    if (!d.$3.startsWith('Base'))
                      TextButton(
                        onPressed: () async {
                          await repo.borrar(zona);
                          recargar();
                        },
                        child: const Text('Borrar descarga'),
                      ),
                  ] else
                    TextButton(
                      onPressed: () {
                        descarga?.close();
                        setState(() {
                          descarga = null;
                          progreso = null;
                        });
                      },
                      child: const Text('Cancelar'),
                    ),
                ]),
              ],
            ),
            if (favoritos.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: FilterChip(
                  avatar: const Icon(Icons.star, size: 18),
                  label: Text('Solo favoritos (${favoritos.length})'),
                  selected: soloFavoritos,
                  onSelected: (v) => setState(() => soloFavoritos = v),
                ),
              ),
            for (final (i, l) in d.$2.indexed)
              if (!soloFavoritos || favoritos.contains(l.id))
                Card(
                  key: ValueKey(l.id.isNotEmpty ? l.id : 'punto-$i'),
                  child: ExpansionTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(l.nombre),
                    subtitle: Text(
                      favoritos.contains(l.id)
                          ? '${l.tipo} · Favorito'
                          : l.tipo,
                    ),
                    children: [
                      Text(
                        '${l.lat.toStringAsFixed(5)}, ${l.lon.toStringAsFixed(5)}',
                      ),
                      Wrap(
                        spacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: () => abrirEnGoogleMaps(
                              context,
                              l.lat,
                              l.lon,
                              etiqueta: l.nombre,
                            ),
                            icon: const Icon(Icons.directions_outlined),
                            label: const Text('Abrir en Google Maps'),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                _centrarMapa(LatLng(l.lat, l.lon), 15.2),
                            icon: const Icon(Icons.center_focus_strong),
                            label: const Text('Ver en mapa'),
                          ),
                        ],
                      ),
                      if (l.id.isNotEmpty) ...[
                        if (widget.finca.isNotEmpty)
                          TextButton.icon(
                            icon: Icon(
                              favoritos.contains(l.id)
                                  ? Icons.star
                                  : Icons.star_outline,
                            ),
                            label: Text(
                              favoritos.contains(l.id)
                                  ? 'Quitar de favoritos'
                                  : 'Marcar favorito',
                            ),
                            onPressed: () => cambiarFavorito(l.id),
                          ),
                        FotoLocal('lugar:${l.id}', 'Foto del lugar'),
                        TextButton(
                          onPressed: () async {
                            if (await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text(
                                      '¿Quitar lugar y foto local?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Cancelar'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Quitar'),
                                      ),
                                    ],
                                  ),
                                ) ==
                                true) {
                              await repo.quitar(l.id);
                              recargar();
                            }
                          },
                          child: const Text('Eliminar lugar'),
                        ),
                      ],
                    ],
                  ),
                ),
            if (d.$2.isEmpty)
              const Text(
                'Guarda tu finca, parcelas, potreros y puntos de agua para consultarlos aquí.',
              ),
          ],
        );
      },
    );
  }
}

class _MapaPantallaCompleta extends StatefulWidget {
  const _MapaPantallaCompleta({
    required this.titulo,
    required this.zonas,
    required this.lugares,
    required this.trabajos,
    required this.vertices,
    required this.capaInicial,
    required this.centroInicial,
    required this.tileProvider,
    this.gpsActual,
    this.gpsPrecisionMetros = 35.0,
  });

  final String titulo;
  final List zonas;
  final List<Lugar> lugares;
  final List<Trabajo> trabajos;
  final List<Coordenada> vertices;
  final CapaMapa capaInicial;
  final LatLng centroInicial;
  final Coordenada? gpsActual;
  final double gpsPrecisionMetros;
  final TileProvider tileProvider;

  @override
  State<_MapaPantallaCompleta> createState() => _MapaPantallaCompletaState();
}

class _MapaPantallaCompletaState extends State<_MapaPantallaCompleta> {
  final _ctrl = MapController();
  late CapaMapa _capa = widget.capaInicial;
  bool _falloTiles = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<Polygon> _poligonos(bool mostrarTiles) {
    const paleta = [
      Color(0xFFC9DFBB),
      Color(0xFFA9D3BB),
      Color(0xFFE2DEB6),
      Color(0xFFB2D3C8),
      Color(0xFFC5E5D7),
    ];
    final out = <Polygon>[];
    for (final (i, f) in widget.zonas.indexed) {
      final nombre = f['properties']?['shapeName']?.toString() ?? '';
      final geom = f['geometry']?['coordinates'];
      if (geom is! List) continue;
      final anillos = <List<LatLng>>[];
      void extraer(dynamic nodo) {
        if (nodo is List && nodo.isNotEmpty) {
          if (nodo.first is List &&
              (nodo.first as List).isNotEmpty &&
              (nodo.first as List).first is num) {
            final pts = <LatLng>[];
            for (final pt in nodo) {
              if (pt is List && pt.length >= 2) {
                pts.add(
                    LatLng((pt[1] as num).toDouble(), (pt[0] as num).toDouble()));
              }
            }
            if (pts.length >= 3) anillos.add(pts);
          } else {
            for (final sub in nodo) {
              extraer(sub);
            }
          }
        }
      }

      extraer(geom);
      for (final (idx, ring) in anillos.indexed) {
        out.add(
          Polygon(
            points: ring,
            color: mostrarTiles
                ? paleta[i % paleta.length].withValues(alpha: 0.14)
                : paleta[i % paleta.length].withValues(alpha: 0.80),
            borderColor: const Color(0xFF16805B),
            borderStrokeWidth: 1.5,
            label: idx == 0 ? nombre : null,
            labelStyle: const TextStyle(
              color: Color(0xFF0F2942),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final mostrarCalles = _capa == CapaMapa.calles;
    final mostrarSatelite = _capa == CapaMapa.satelite;
    final mostrarTiles = mostrarCalles || mostrarSatelite;
    final pols = _poligonos(mostrarTiles);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titulo),
        actions: [
          PopupMenuButton<CapaMapa>(
            tooltip: 'Cambiar capa',
            icon: const Icon(Icons.layers_outlined),
            initialValue: _capa,
            onSelected: (v) => setState(() {
              _capa = v;
              _falloTiles = false;
            }),
            itemBuilder: (_) => const [
              PopupMenuItem(value: CapaMapa.calles, child: Text('Calles')),
              PopupMenuItem(value: CapaMapa.satelite, child: Text('Satélite')),
              PopupMenuItem(
                  value: CapaMapa.limites, child: Text('Sin señal (límites)')),
            ],
          ),
          IconButton(
            tooltip: 'Centrar mapa',
            icon: const Icon(Icons.my_location_rounded),
            onPressed: () => _ctrl.move(
                widget.centroInicial, widget.gpsActual != null ? 15.2 : 11.4),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _ctrl,
            options: MapOptions(
              initialCenter: widget.centroInicial,
              initialZoom: widget.gpsActual != null ? 15.0 : 11.4,
              minZoom: 6,
              maxZoom: 18,
              backgroundColor: const Color(0xFFEAF0F6),
            ),
            children: [
              PolygonLayer(polygons: pols),
              if (mostrarCalles)
                TileLayer(
                  urlTemplate:
                      'https://a.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png',
                  fallbackUrl:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'bo.upds.agroacopio.agroacopio_tarija',
                  tileProvider: widget.tileProvider,
                  maxNativeZoom: 19,
                  errorTileCallback: (_, __, ___) {
                    if (mounted && !_falloTiles) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _falloTiles = true);
                      });
                    }
                  },
                ),
              if (mostrarSatelite)
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'bo.upds.agroacopio.agroacopio_tarija',
                  tileProvider: widget.tileProvider,
                  maxNativeZoom: 18,
                  errorTileCallback: (_, __, ___) {
                    if (mounted && !_falloTiles) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _falloTiles = true);
                      });
                    }
                  },
                ),
              if (widget.gpsActual case final gps?)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: LatLng(gps.lat, gps.lon),
                      radius: widget.gpsPrecisionMetros,
                      useRadiusInMeter: true,
                      color: const Color(0xFF2563EB).withValues(alpha: 0.16),
                      borderColor:
                          const Color(0xFF2563EB).withValues(alpha: 0.45),
                      borderStrokeWidth: 1.4,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  for (final (i, l) in widget.lugares.indexed)
                    Marker(
                      point: LatLng(l.lat, l.lon),
                      width: 42,
                      height: 42,
                      child: GestureDetector(
                        onTap: () => abrirEnGoogleMaps(
                          context,
                          l.lat,
                          l.lon,
                          etiqueta: l.nombre,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F2942),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (widget.gpsActual case final gps?)
                    Marker(
                      point: LatLng(gps.lat, gps.lon),
                      width: 30,
                      height: 30,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                ],
              ),
              SimpleAttributionLayer.singleLink(
                text: mostrarCalles
                    ? '© OpenStreetMap contributors · HOT · GeoBolivia'
                    : mostrarSatelite
                        ? '© Esri · Maxar · GeoBolivia'
                        : 'Límites: GeoBolivia / geoBoundaries (sin señal)',
                backgroundColor: Colors.white.withValues(alpha: 0.88),
                foregroundColor: const Color(0xFF0F2942),
              ),
            ],
          ),
          if (mostrarTiles && _falloTiles)
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2942).withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Sin señal · mostrando límites guardados',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
