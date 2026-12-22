import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import '../../data/services/captura_campo.dart';
import '../../data/services/herramientas.dart';

Uint8List recortarCentro(Uint8List bytes) {
  final original = img.decodeImage(bytes);
  if (original == null) throw const FormatException();
  final lado =
      original.width < original.height ? original.width : original.height;
  return img.encodeJpg(
      img.copyCrop(original,
          x: (original.width - lado) ~/ 2,
          y: (original.height - lado) ~/ 2,
          width: lado,
          height: lado),
      quality: 86);
}

class CamaraCampo extends StatefulWidget {
  const CamaraCampo({super.key});
  @override
  State<CamaraCampo> createState() => _CamaraCampoState();
}

class _CamaraCampoState extends State<CamaraCampo> {
  bool frente = false, flash = false, ocupada = false;
  int? textura;
  late final AppLifecycleListener ciclo;
  double aspecto = .75;
  bool permiteFlash = false, dos = false, permisoBloqueado = false;
  String? aviso;
  Uint8List? original, vista;
  @override
  void initState() {
    super.initState();
    ciclo = AppLifecycleListener(onPause: () {
      if (mounted && vista == null) {
        setState(() {
          textura = null;
          aviso = 'La cámara se pausó.';
        });
      }
    });
    abrir();
  }

  @override
  void dispose() {
    ciclo.dispose();
    unawaited(Herramientas.detener('cerrarCamara'));
    super.dispose();
  }

  Future<void> abrir() async {
    if (ocupada) return;
    setState(() {
      ocupada = true;
      textura = null;
      aviso = null;
      permisoBloqueado = false;
      vista = null;
      original = null;
      flash = false;
    });
    try {
      final caps = await Herramientas.capacidades();
      if (!mounted) return;
      dos = caps['Cámara frontal'] == true && caps['Cámara trasera'] == true;
      if (caps['Cámara trasera'] == false) frente = true;
      if (!await Herramientas.permiso('camara')) {
        final estado = await Herramientas.permisoEstado('camara');
        permisoBloqueado = estado == 'bloqueado';
        aviso = permisoBloqueado
            ? 'Permiso de cámara bloqueado. Ábrelo en Ajustes para tomar fotos.'
            : 'Sin permiso de cámara. Concede el permiso o vuelve para elegir una imagen.';
        return;
      }
      if (!mounted) return;
      final d = await Herramientas.canal
          .invokeMapMethod<String, dynamic>('abrirCamara', frente);
      if (!mounted) {
        await Herramientas.detener('cerrarCamara');
        return;
      }
      textura = d?['id'] as int?;
      permiteFlash = d?['flash'] == true;
      aspecto = (d?['proporcion'] as num?)?.toDouble() ?? .75;
    } on PlatformException catch (e) {
      permisoBloqueado = e.code == 'permiso_bloqueado';
      aviso = e.message ??
          'No se pudo abrir la cámara integrada. Puedes usar la cámara del teléfono o elegir una foto.';
    } catch (_) {
      aviso =
          'No se pudo abrir la cámara integrada. Puedes usar la cámara del teléfono o elegir una foto.';
    } finally {
      if (mounted) setState(() => ocupada = false);
    }
  }

  Future<void> usarCamaraSistema() async {
    if (ocupada) return;
    setState(() => ocupada = true);
    try {
      await Herramientas.detener('cerrarCamara');
      final bytes = await CapturaCampo.obtener<Uint8List>('foto');
      if (!mounted) return;
      if (bytes != null && bytes.isNotEmpty) {
        setState(() {
          original = vista = bytes;
          aviso = null;
          textura = null;
        });
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        permisoBloqueado = e.code == 'permiso_bloqueado';
        aviso = e.message ?? 'No se pudo abrir la cámara del teléfono.';
      });
    } catch (_) {
      if (mounted) {
        setState(() => aviso = 'No se pudo abrir la cámara del teléfono.');
      }
    } finally {
      if (mounted) setState(() => ocupada = false);
    }
  }

  Future<void> capturar() async {
    if (ocupada) return;
    setState(() => ocupada = true);
    try {
      original = vista = await Herramientas.pedir<Uint8List>('disparar')
          .timeout(const Duration(seconds: 12));
      if (vista == null) aviso = 'Vuelve a tomar la foto.';
    } catch (_) {
      aviso = 'No se pudo capturar. Comprueba el espacio del teléfono.';
    } finally {
      if (mounted) {
        setState(() {
          textura = null;
          ocupada = false;
        });
      }
    }
  }

  Future<void> recortar() async {
    if (vista != original) {
      setState(() => vista = original);
      return;
    }
    setState(() => ocupada = true);
    try {
      vista = await compute(recortarCentro, original!);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Se conserva la foto original.')));
      }
    } finally {
      if (mounted) setState(() => ocupada = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar:
          AppBar(title: Text(vista == null ? 'Tomar foto' : 'Revisar foto')),
      body: SafeArea(
          child: Column(children: [
        Expanded(
            child: Center(
                child: vista != null
                    ? InteractiveViewer(
                        child: Image.memory(vista!, fit: BoxFit.contain))
                    : aviso != null
                        ? Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(aviso!))
                        : textura != null
                            ? AspectRatio(
                                aspectRatio: aspecto,
                                child: Texture(textureId: textura!))
                            : const CircularProgressIndicator())),
        Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (vista != null) ...[
                    IconButton(
                        tooltip: vista == original
                            ? 'Recorte cuadrado'
                            : 'Deshacer recorte',
                        onPressed: ocupada ? null : recortar,
                        icon: Icon(vista == original
                            ? Icons.crop_square
                            : Icons.undo)),
                    OutlinedButton(
                        onPressed: ocupada ? null : abrir,
                        child: const Text('Repetir')),
                    FilledButton(
                        onPressed: ocupada
                            ? null
                            : () => Navigator.pop(context, vista),
                        child: const Text('Usar foto'))
                  ] else if (aviso != null) ...[
                    if (permisoBloqueado)
                      FilledButton.icon(
                          onPressed: Herramientas.abrirAjustes,
                          icon: const Icon(Icons.settings_outlined),
                          label: const Text('Abrir ajustes')),
                    OutlinedButton.icon(
                        onPressed: ocupada ? null : abrir,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar')),
                    if (!permisoBloqueado)
                      TextButton.icon(
                          onPressed: ocupada ? null : usarCamaraSistema,
                          icon: const Icon(Icons.photo_camera_back_outlined),
                          label: const Text('Cámara del sistema')),
                  ]
                  else if (textura != null) ...[
                    if (permiteFlash)
                      IconButton(
                          tooltip: 'Flash',
                          onPressed: ocupada
                              ? null
                              : () async {
                                  try {
                                    await Herramientas.pedir<void>(
                                        'flash', !flash);
                                    if (mounted) setState(() => flash = !flash);
                                  } catch (_) {
                                    if (mounted) {
                                      setState(() => permiteFlash = false);
                                    }
                                  }
                                },
                          icon: Icon(flash ? Icons.flash_on : Icons.flash_off)),
                    FilledButton.icon(
                        onPressed: ocupada ? null : capturar,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Capturar')),
                    if (dos)
                      IconButton(
                          tooltip: 'Cambiar cámara',
                          onPressed: ocupada
                              ? null
                              : () {
                                  frente = !frente;
                                  abrir();
                                },
                          icon: const Icon(Icons.flip_camera_android))
                  ]
                ]))
      ])));
}
