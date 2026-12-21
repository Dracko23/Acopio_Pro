import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/cartografia.dart';
import '../../data/services/territorio.dart';

class MapaDetallado extends StatefulWidget {
  const MapaDetallado({super.key, required this.zona, required this.lugares});
  final int zona;
  final List<Lugar> lugares;
  @override
  State<MapaDetallado> createState() => _MapaDetalladoState();
}

class _MapaDetalladoState extends State<MapaDetallado> {
  final enlace = TextEditingController(), huella = TextEditingController();
  Cartografia? mapa;
  FichaMapa? info;
  bool leyendo = true, descargando = false;
  int nivel = 0;
  Offset centro = Offset.zero;
  double? avance;
  String mensaje = '';
  @override
  void initState() {
    super.initState();
    abrir();
  }

  @override
  void dispose() {
    mapa?.pausar();
    mapa?.cerrar();
    enlace.dispose();
    huella.dispose();
    super.dispose();
  }

  Future<void> abrir() async {
    try {
      final dir = await getApplicationSupportDirectory();
      if (!mounted) return;
      final m =
          mapa ??= Cartografia(Directory('${dir.path}/mapas'), widget.zona);
      final cola = await m.pendiente();
      if (!mounted) return;
      if (cola != null) {
        enlace.text = cola.first;
        huella.text = cola.last;
        mensaje =
            'Hay una descarga pendiente. Puedes continuar sin perder lo descargado.';
      }
      info = await m.abrir();
      if (!mounted) {
        m.cerrar();
        return;
      }
      if (info != null) centrar();
    } catch (_) {
      mensaje =
          'No se pudo abrir el mapa. Revisa el espacio o descarga otra copia.';
    } finally {
      if (mounted) setState(() => leyendo = false);
    }
  }

  void centrar() {
    nivel = info!.desde;
    final pos = pixelMapa((lat: info!.lat, lon: info!.lon), nivel);
    centro = Offset(pos.$1, pos.$2);
  }

  Future<void> descargar() async {
    if (descargando || mapa == null) return;
    FocusScope.of(context).unfocus();
    setState(() {
      descargando = true;
      mensaje = 'Consultando tamaño…';
      avance = null;
    });
    final cliente = http.Client();
    try {
      final hecho = await mapa!.descargar(
          enlace.text.trim(), huella.text.trim(), cliente, (n, total) {
        if (!mounted) return;
        if (avance != null && (n / total - avance!).abs() < .005 && n < total) {
          return;
        }
        setState(() {
          avance = n / total;
          mensaje = n == total
              ? 'Verificando el paquete…'
              : '${(100 * avance!).floor()} % de ${(total / 1048576).toStringAsFixed(1)} MiB';
        });
      });
      if (!mounted) return;
      if (hecho) {
        mensaje = 'Mapa disponible sin conexión.';
        await abrir();
      } else {
        mensaje = 'En pausa. Toca Continuar para reanudar.';
      }
    } on FormatException catch (e) {
      mensaje = e.message;
    } on FileSystemException {
      mensaje = 'No se pudo guardar. Comprueba el espacio disponible.';
    } catch (_) {
      mensaje =
          'Descarga interrumpida. Revisa tu conexión o el archivo e intenta continuar.';
    } finally {
      cliente.close();
      if (mounted) setState(() => descargando = false);
    }
  }

  Future<void> quitar(bool copia) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: Text(copia
                    ? '¿Quitar mapa descargado?'
                    : '¿Descartar la descarga pendiente?'),
                content: const Text(
                    'Tus lugares, recorridos y parcelas se conservan.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Volver')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Quitar'))
                ]));
    if (ok != true || !mounted) return;
    setState(() => leyendo = true);
    try {
      if (copia) {
        await mapa!.quitar();
        info = null;
      } else {
        await mapa!.cancelar();
        enlace.clear();
        huella.clear();
      }
      mensaje = copia ? 'Se quitó el mapa.' : 'Descarga cancelada.';
    } catch (_) {
      mensaje = 'No se pudo quitar. Revisa el almacenamiento.';
    } finally {
      if (mounted) setState(() => leyendo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = info;
    return Scaffold(
        appBar: AppBar(title: Text(zonas[widget.zona])),
        body: SafeArea(
            child: leyendo
                ? const Center(child: CircularProgressIndicator())
                : ListView(padding: const EdgeInsets.all(16), children: [
                    Text('Mapa detallado',
                        style: Theme.of(context).textTheme.headlineSmall),
                    if (f != null) ...[
                      Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            IconButton(
                                tooltip: 'Alejar',
                                onPressed: nivel <= f.desde
                                    ? null
                                    : () => setState(() {
                                          nivel--;
                                          centro = centro / 2;
                                        }),
                                icon: const Icon(Icons.remove)),
                            Text('Nivel $nivel'),
                            IconButton(
                                tooltip: 'Acercar',
                                onPressed: nivel >= f.hasta
                                    ? null
                                    : () => setState(() {
                                          nivel++;
                                          centro = centro * 2;
                                        }),
                                icon: const Icon(Icons.add)),
                            TextButton(
                                onPressed: () => setState(centrar),
                                child: const Text('Centrar')),
                          ]),
                      SizedBox(
                          height: 330,
                          child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: ColoredBox(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                                  child: LayoutBuilder(builder: (context, b) {
                                    final origen = centro -
                                        Offset(b.maxWidth / 2, b.maxHeight / 2);
                                    final tope = (256 << nivel).toDouble();
                                    final capas = <Widget>[];
                                    for (var x = (origen.dx / 256).floor();
                                        x * 256 < origen.dx + b.maxWidth;
                                        x++) {
                                      for (var y = (origen.dy / 256).floor();
                                          y * 256 < origen.dy + b.maxHeight;
                                          y++) {
                                        final tile = mapa!.tesela(nivel, x, y);
                                        if (tile != null) {
                                          capas.add(Positioned(
                                              left: x * 256 - origen.dx,
                                              top: y * 256 - origen.dy,
                                              width: 256,
                                              height: 256,
                                              child: Image.memory(tile,
                                                  cacheWidth: 256,
                                                  cacheHeight: 256,
                                                  fit: BoxFit.fill,
                                                  excludeFromSemantics: true,
                                                  errorBuilder: (_, e, s) =>
                                                      const Center(
                                                          child: Text(
                                                              'Sin imagen')))));
                                        }
                                      }
                                    }
                                    for (final l in widget.lugares) {
                                      final p = pixelMapa(
                                          (lat: l.lat, lon: l.lon), nivel);
                                      capas.add(Positioned(
                                          left: p.$1 - origen.dx - 16,
                                          top: p.$2 - origen.dy - 32,
                                          child: Tooltip(
                                              message: l.nombre,
                                              child: const Icon(
                                                  Icons.location_on,
                                                  size: 32,
                                                  color: LactoColors.rojoAlerta))));
                                    }
                                    return GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onPanUpdate: (d) => setState(() {
                                              final n = centro - d.delta;
                                              centro = Offset(
                                                  n.dx.clamp(0, tope),
                                                  n.dy.clamp(0, tope));
                                            }),
                                        child: Stack(
                                            fit: StackFit.expand,
                                            children: capas.isEmpty
                                                ? [
                                                    const Center(
                                                        child: Text(
                                                            'Sin cobertura en esta zona'))
                                                  ]
                                                : capas));
                                  })))),
                      SelectableText(f.fuente),
                      TextButton.icon(
                          onPressed: descargando ? null : () => quitar(true),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Quitar mapa del teléfono')),
                    ],
                    if (mensaje.isNotEmpty)
                      Semantics(
                          liveRegion: true,
                          child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(mensaje))),
                    if (descargando) ...[
                      LinearProgressIndicator(value: avance),
                      TextButton.icon(
                          onPressed: mapa!.pausar,
                          icon: const Icon(Icons.pause),
                          label: const Text('Pausar descarga'))
                    ],
                    if (mapa != null)
                      ExpansionTile(
                          initiallyExpanded:
                              f == null || enlace.text.isNotEmpty,
                          tilePadding: EdgeInsets.zero,
                          title: Text(f == null
                              ? 'Descargar mi región'
                              : 'Actualizar mapa'),
                          children: [
                            const Text(
                                'Pide a tu organización un paquete autorizado para esta zona y su huella de verificación. Usa Wi-Fi. El archivo puede ocupar hasta 512 MiB.'),
                            const SizedBox(height: 12),
                            TextField(
                                controller: enlace,
                                enabled: !descargando,
                                keyboardType: TextInputType.url,
                                decoration: const InputDecoration(
                                    labelText: 'Enlace público del mapa',
                                    hintText: 'https://…/zona.mbtiles')),
                            const SizedBox(height: 12),
                            TextField(
                                controller: huella,
                                enabled: !descargando,
                                autocorrect: false,
                                decoration: const InputDecoration(
                                    labelText: 'Huella SHA-256')),
                            Wrap(children: [
                              FilledButton.icon(
                                  onPressed: descargando ? null : descargar,
                                  icon: const Icon(Icons.download),
                                  label: const Text('Descargar o continuar')),
                              TextButton(
                                  onPressed:
                                      descargando ? null : () => quitar(false),
                                  child: const Text('Cancelar descarga'))
                            ])
                          ])
                  ])));
  }
}
