import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/repositories/trabajo_campo.dart';
import '../../data/services/herramientas.dart';

class TrabajoCampo extends StatefulWidget {
  const TrabajoCampo(this.repo, {super.key});
  final TrabajoRepository repo;
  @override
  State<TrabajoCampo> createState() => _TrabajoState();
}

class _TrabajoState extends State<TrabajoCampo> {
  late final AppLifecycleListener ciclo;
  final reloj = Stopwatch();
  final ruta = <PuntoCampo>[];
  Map<String, bool> capacidades = {};
  Map<String, num> datos = {};
  List<Trabajo> historial = [];
  String? id, mensaje, accionGps;
  Timer? timer;
  bool sensores = false, leyendo = false, iniciando = false, cerrando = false;
  double metros = 0;
  int tramo = 0;
  Future<void> cola = Future.value();
  @override
  void initState() {
    super.initState();
    ciclo = AppLifecycleListener(onInactive: pausar, onPause: pausar);
    preparar();
  }

  Future<void> preparar() async {
    final caps = await Herramientas.capacidades();
    final guardado = await widget.repo.historial();
    if (!mounted) return;
    setState(() {
      capacidades = caps;
      historial = guardado;
    });
    await leer();
  }

  @override
  void dispose() {
    ciclo.dispose();
    timer?.cancel();
    reloj.stop();
    unawaited(Herramientas.detener('detener'));
    super.dispose();
  }

  void pausar() {
    if (!mounted || (!sensores && !reloj.isRunning)) return;
    timer?.cancel();
    reloj.stop();
    unawaited(Herramientas.detener('detener'));
    setState(() {
      sensores = false;
      datos = {};
    });
    if (ruta.isNotEmpty && !cerrando) guardar(false);
  }

  Future<void> leer() async {
    if (!mounted || leyendo || capacidades.isEmpty) return;
    leyendo = true;
    try {
      final p =
          await Herramientas.canal.invokeMapMethod<String, num>('muestra') ??
              {};
      if (!mounted) return;
      datos = p;
      final lat = p['lat'],
          lon = p['lon'],
          ms = p['hora'],
          precision = p['precision'];
      if (reloj.isRunning &&
          lat != null &&
          lon != null &&
          ms != null &&
          precision != null &&
          precision <= 50 &&
          (ruta.isEmpty || ms > ruta.last.ms)) {
        final pos = (lat: lat.toDouble(), lon: lon.toDouble());
        final d = ruta.isEmpty || ruta.last.tramo != tramo
            ? 0.0
            : distanciaCampo(ruta.last.pos, pos);
        if (ruta.isEmpty || ruta.last.tramo != tramo || d >= 3) {
          if (ruta.length >= 6000) {
            pausar();
            mensaje = 'Finaliza el recorrido antes de empezar otro.';
          } else {
            metros += d;
            ruta.add((pos: pos, tramo: tramo, ms: ms.toInt()));
            guardar(false);
          }
        }
      }
      setState(() {});
    } catch (_) {
      if (mounted) {
        pausar();
        setState(() => mensaje =
            'No se pudo leer el sensor. Puedes marcar un punto en el mapa.');
      }
    } finally {
      leyendo = false;
    }
  }

  void escuchar() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => leer());
  }

  Future<void> iniciar() async {
    if (iniciando || cerrando) return;
    setState(() => iniciando = true);
    try {
      final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
                  scrollable: true,
                  title: const Text('¿Guardar este recorrido?'),
                  content: const Text(
                      'Usaremos el GPS mientras mantengas abierta esta pantalla. La ruta queda en esta finca, solo en el teléfono. Puedes detenerla cuando quieras.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Cancelar')),
                    FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Usar GPS'))
                  ]));
      if (ok != true || !mounted) return;
      if (!await Herramientas.permiso('gps')) {
        final estado = await Herramientas.permisoEstado('gps');
        accionGps = estado == 'bloqueado' ? 'ajustes' : null;
        mensaje = estado == 'bloqueado'
            ? 'Permiso de ubicación bloqueado. Ábrelo en Ajustes o usa el mapa manual.'
            : 'GPS sin permiso preciso. Usa el mapa manual.';
        return;
      }
      if (!mounted) return;
      await Herramientas.pedir<void>('iniciar');
      if (!mounted) {
        await Herramientas.detener('detener');
        return;
      }
      mensaje = null;
      accionGps = null;
      tramo++;
      id ??= const Uuid().v4();
      reloj.start();
      escuchar();
    } on PlatformException catch (e) {
      if (e.code == 'ubicacion_apagada') {
        accionGps = 'ubicacion';
        mensaje = 'Activa la ubicación del teléfono o usa el mapa manual.';
      } else if (e.code == 'permiso_bloqueado') {
        accionGps = 'ajustes';
        mensaje = 'Permiso de ubicación bloqueado. Ábrelo en Ajustes.';
      } else {
        accionGps = null;
        mensaje = e.message ?? 'Activa el GPS o usa el mapa manual.';
      }
    } catch (_) {
      accionGps = null;
      mensaje = 'Activa el GPS o usa el mapa manual.';
    } finally {
      if (mounted) setState(() => iniciando = false);
    }
  }

  Future<void> guardar(bool cerrar) {
    final clave = id;
    if (clave == null || ruta.isEmpty) return Future.value();
    final copia = List<PuntoCampo>.of(ruta);
    final t = reloj.elapsed.inSeconds;
    return cola = cola.then((_) async {
      try {
        await widget.repo.guardar(
            id: clave,
            nombre:
                'Recorrido ${DateFormat('dd/MM HH:mm').format(DateTime.fromMillisecondsSinceEpoch(copia.first.ms))}',
            tipo: 'ruta',
            puntos: copia,
            segundos: t,
            cerrar: cerrar);
        if (cerrar && mounted) {
          id = null;
          ruta.clear();
          metros = 0;
          reloj.reset();
          tramo = 0;
          mensaje = 'Recorrido guardado en el teléfono.';
          await preparar();
        }
      } catch (_) {
        if (mounted) {
          reloj.stop();
          timer?.cancel();
          sensores = false;
          unawaited(Herramientas.detener('detener'));
          setState(() => mensaje =
              'No se pudo guardar. Comprueba el espacio e intenta finalizar otra vez.');
        }
      }
    });
  }

  Future<void> finalizar() async {
    if (cerrando) return;
    cerrando = true;
    pausar();
    if (ruta.isEmpty) {
      id = null;
      reloj.reset();
      mensaje = 'Sin puntos GPS válidos. No se guardó una ruta vacía.';
    } else {
      await guardar(true);
    }
    if (mounted) setState(() => cerrando = false);
  }

  Future<void> exportar(Trabajo t) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Exportar GeoJSON'),
                content: const Text(
                    'El archivo incluye coordenadas exactas. Guárdalo en una carpeta privada.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Exportar'))
                ]));
    if (ok != true || !mounted) return;
    try {
      final texto = exportarTrabajo(t);
      if (Platform.isAndroid) {
        mensaje = await Herramientas.pedir<bool>('exportar', texto) == true
            ? 'Archivo guardado.'
            : 'No se guardó el archivo.';
      } else {
        final dir = await getDownloadsDirectory() ??
            await getApplicationDocumentsDirectory();
        await File('${dir.path}/campo-${const Uuid().v4()}.geojson')
            .writeAsString(texto, flush: true);
        mensaje = 'Archivo GeoJSON guardado en ${dir.path}.';
      }
    } catch (_) {
      mensaje = 'No se pudo exportar el archivo.';
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final activo = reloj.isRunning;
    String n(String k, [int dec = 1]) => datos[k]?.toStringAsFixed(dec) ?? '—';
    final brujula = capacidades['Acelerómetro'] == true &&
        capacidades['Magnetómetro'] == true;
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (mensaje != null)
        Card(
            child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mensaje!, semanticsLabel: mensaje),
                      if (accionGps == 'ajustes')
                        TextButton.icon(
                            onPressed: Herramientas.abrirAjustes,
                            icon: const Icon(Icons.settings_outlined),
                            label: const Text('Abrir ajustes')),
                      if (accionGps == 'ubicacion')
                        TextButton.icon(
                            onPressed: Herramientas.abrirUbicacion,
                            icon: const Icon(Icons.location_on_outlined),
                            label: const Text('Abrir ubicación')),
                    ]))),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                        '${metros.toStringAsFixed(0)} m · ${reloj.elapsed.toString().split('.').first}',
                        style: Theme.of(context).textTheme.headlineSmall),
                    Text(
                        '${ruta.length} puntos · Batería ${n("bateria", 0)} %'),
                    if (activo) ...[
                      const Divider(),
                      if (datos['lat'] == null)
                        const Text('Buscando señal de GPS…')
                      else ...[
                        Text(
                            '${n("lat", 5)}, ${n("lon", 5)} · Precisión ±${n("precision")} m'),
                        Text(
                            'Altitud estimada ${n("altitud")} m · ${n("velocidad")} km/h'),
                        Text('Rumbo GPS en movimiento · ${n("rumbo", 0)}°'),
                        if ((datos['precision'] ?? 51) > 50)
                          const Text(
                              'Se espera una precisión de 50 m o mejor para guardar el punto.')
                      ]
                    ],
                    const SizedBox(height: 12),
                    if (capacidades['GPS'] == true)
                      FilledButton.icon(
                          onPressed: iniciando || cerrando
                              ? null
                              : activo
                                  ? pausar
                                  : iniciar,
                          icon: Icon(activo ? Icons.pause : Icons.my_location),
                          label: Text(activo
                              ? 'Pausar'
                              : id == null
                                  ? 'Iniciar recorrido'
                                  : 'Reanudar'))
                    else
                      const Text(
                          'GPS no disponible. Usa Mapa de campo para marcar lugares manualmente.'),
                    if (id != null)
                      OutlinedButton(
                          onPressed: cerrando ? null : finalizar,
                          child: const Text('Finalizar recorrido'))
                  ]))),
      if (capacidades['Acelerómetro'] == true) ...[
        SwitchListTile(
            title: Text(
                brujula ? 'Inclinación y brújula' : 'Inclinación aproximada'),
            value: sensores,
            onChanged: (on) async {
              if (!on) {
                await Herramientas.detener('noOrientar');
                if (!reloj.isRunning) timer?.cancel();
                if (mounted) setState(() => sensores = false);
                return;
              }
              try {
                await Herramientas.pedir<void>('orientar');
                if (mounted) {
                  setState(() => sensores = true);
                  escuchar();
                } else {
                  await Herramientas.detener('detener');
                }
              } catch (_) {
                if (mounted) {
                  setState(() => mensaje = 'El sensor no está disponible.');
                }
              }
            }),
        if (sensores)
          Text(
              'Inclinación desde la horizontal · ${n("angulo")}°${brujula ? "\nOrientación magnética · ${n('orientacion', 0)}°" : ""}\nReferencia aproximada. Sin calibración profesional.')
      ],
      ExpansionTile(title: const Text('Funciones de este teléfono'), children: [
        if (capacidades.isEmpty) const Text('Sin información del equipo.'),
        for (final e in capacidades.entries)
          ListTile(
              title: Text(e.key),
              trailing: Text(e.value ? 'Disponible' : 'Ausente'))
      ]),
      const SizedBox(height: 16),
      Text('Recorridos y parcelas',
          style: Theme.of(context).textTheme.titleLarge),
      if (historial.isEmpty)
        const Text('Aquí podrás consultar tus puntos guardados sin conexión.'),
      for (final t in historial.where((e) => e.id != id))
        ListTile(
            title: Text(t.nombre),
            subtitle: Text(
                '${t.puntos.length} puntos · ${t.metros.toStringAsFixed(1)} ${t.tipo == "parcela" ? "m²" : "m"}${!t.cerrado ? " · Interrumpido" : ""}'),
            trailing: IconButton(
                tooltip: 'Exportar GeoJSON',
                onPressed: () => exportar(t),
                icon: const Icon(Icons.file_download_outlined)))
    ]);
  }
}
