import 'dart:io';
import '../screens/camara_campo.dart';
import 'nota_audio.dart';
import '../../data/services/medios_campo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/captura_campo.dart';

Future<T?> capturar<T>(BuildContext context, String metodo) async {
  final archivo = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (metodo == 'gps') ...[
              const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                      'Agregar tu ubicación a esta visita es opcional. Se guardará en las notas.')),
              ListTile(
                  leading: const Icon(Icons.location_off_outlined),
                  title: const Text('Marcar sin ubicación'),
                  onTap: () => Navigator.pop(c, true)),
              ListTile(
                  leading: const Icon(Icons.my_location),
                  title: const Text('Usar ubicación una vez'),
                  onTap: () => Navigator.pop(c, false))
            ] else ...[
              ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Tomar foto'),
                  onTap: () => Navigator.pop(c, false)),
              ListTile(
                  leading: const Icon(Icons.photo_outlined),
                  title: const Text('Elegir imagen'),
                  onTap: () => Navigator.pop(c, true))
            ]
          ])));
  if (archivo == null || !context.mounted) return null;
  if (metodo == 'gps' && archivo) return '' as T;
  try {
    if (Platform.isAndroid &&
        !archivo &&
        ['foto', 'ocr', 'qr'].contains(metodo)) {
      final imagen = await Navigator.push<Uint8List>(
          context, MaterialPageRoute(builder: (_) => const CamaraCampo()));
      if (imagen == null) return null;
      if (metodo == 'foto') return imagen as T;
      return await CapturaCampo.canal.invokeMethod<T>(
          metodo, {'imagen': imagen}).timeout(const Duration(seconds: 30));
    }
    if (Platform.isLinux && metodo == 'foto' && archivo) {
      return (await MediosCampo.fotoLinux()) as T?;
    }
    return await CapturaCampo.obtener<T>(metodo, archivo: archivo);
  } on PlatformException catch (e) {
    if (context.mounted) {
      SnackBarAction? accion;
      if (e.code == 'permiso_bloqueado') {
        accion = const SnackBarAction(
            label: 'Abrir ajustes', onPressed: CapturaCampo.abrirAjustes);
      } else if (e.code == 'ubicacion_apagada') {
        accion = const SnackBarAction(
            label: 'Abrir ubicación', onPressed: CapturaCampo.abrirUbicacion);
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.message ??
              'Captura no disponible. Puedes continuar de forma manual.'),
          action: accion));
    }
    return null;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Captura no disponible. Puedes continuar de forma manual.')));
    }
    return null;
  }
}

Future<void> leerCodigo(BuildContext context, TextEditingController referencia,
    {TextEditingController? monto, bool ocr = false}) async {
  final texto = await capturar<String>(context, ocr ? 'ocr' : 'qr');
  if (texto == null || !context.mounted) return;
  final datos = CapturaCampo.sugerir(texto);
  final ref = ocr ? datos.referencia : texto;
  final usar = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
              title: const Text('Revisa la lectura'),
              content: SingleChildScrollView(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    SelectableText(texto),
                    if (ocr) ...[
                      const Divider(),
                      Text(
                          'Monto sugerido  ·  ${datos.monto ?? "Escribe el monto"}'),
                      Text('Recibo  ·  ${ref ?? "Escribe el número"}')
                    ],
                    const SizedBox(height: 10),
                    const Text('Comprueba los datos antes de guardar.')
                  ])),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Cancelar')),
                FilledButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Usar lectura'))
              ]));
  if (usar != true || !context.mounted) return;
  if (ref != null && ref.length <= 120) referencia.text = ref;
  if (ocr && monto != null) monto.text = datos.monto ?? '';
}

class FotoLocal extends StatefulWidget {
  const FotoLocal(this.clave, this.titulo, {super.key});
  final String clave, titulo;
  @override
  State<FotoLocal> createState() => _FotoLocalState();
}

class _FotoLocalState extends State<FotoLocal> {
  late Future<Uint8List?> carga;
  @override
  void initState() {
    super.initState();
    leer();
  }

  @override
  void didUpdateWidget(FotoLocal old) {
    super.didUpdateWidget(old);
    if (old.clave != widget.clave) leer();
  }

  void leer() {
    carga = context.read<CapturaCampo>().foto(widget.clave);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
      future: carga,
      builder: (context, snapshot) {
        final bytes = snapshot.connectionState == ConnectionState.done
            ? snapshot.data
            : null;
        return Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
          if (Platform.isAndroid)
            NotaAudio(
                key: ValueKey('audio/${widget.clave}'), clave: widget.clave),
          if (bytes != null)
            IconButton(
                tooltip: 'Ampliar foto',
                icon: Image.memory(bytes,
                    width: 58, height: 52, cacheWidth: 130, fit: BoxFit.cover),
                onPressed: () => showDialog<void>(
                    context: context,
                    builder: (c) => Dialog(
                        child: InteractiveViewer(child: Image.memory(bytes))))),
          TextButton.icon(
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text('Adjuntar foto · ${widget.titulo}'),
              onPressed: () async {
                final foto = await capturar<Uint8List>(context, 'foto');
                if (!context.mounted || foto == null) return;
                if (bytes != null) {
                  final ok = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                              title: const Text('¿Reemplazar la foto?'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(c),
                                    child: const Text('Cancelar')),
                                FilledButton(
                                    onPressed: () => Navigator.pop(c, true),
                                    child: const Text('Reemplazar'))
                              ]));
                  if (ok != true || !context.mounted) return;
                }
                try {
                  await context
                      .read<CapturaCampo>()
                      .guardar(widget.clave, foto);
                  if (mounted) setState(leer);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content:
                            Text('No se guardó la imagen. Prueba otra foto.')));
                  }
                }
              })
        ]);
      });
}
