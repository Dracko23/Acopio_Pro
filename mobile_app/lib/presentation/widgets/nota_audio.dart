import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/captura_campo.dart';
import '../../data/services/herramientas.dart';

class NotaAudio extends StatelessWidget {
  const NotaAudio({super.key, required this.clave});
  final String clave;
  @override
  Widget build(BuildContext context) => TextButton.icon(
      icon: const Icon(Icons.mic_none_outlined),
      label: const Text('Nota de voz'),
      onPressed: () => showModalBottomSheet<void>(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _Grabacion(clave, context.read<CapturaCampo>())));
}

class _Grabacion extends StatefulWidget {
  const _Grabacion(this.clave, this.repo);
  final String clave;
  final CapturaCampo repo;
  @override
  State<_Grabacion> createState() => _GrabacionState();
}

class _GrabacionState extends State<_Grabacion> {
  bool grabando = false, ocupada = true, escuchando = false, permisoBloqueado = false;
  late final AppLifecycleListener ciclo;
  Uint8List? guardado, temporal;
  String? error;
  Timer? timer;
  int restante = 45;
  @override
  void initState() {
    super.initState();
    ciclo = AppLifecycleListener(onPause: () {
      if (mounted && (grabando || escuchando)) {
        timer?.cancel();
        setState(() {
          grabando = escuchando = false;
          error = 'Se detuvo el audio al salir de la aplicación.';
        });
      }
    });
    ejecutar(() async {
      guardado = await widget.repo.audio(widget.clave);
    });
  }

  @override
  void dispose() {
    ciclo.dispose();
    timer?.cancel();
    unawaited(Herramientas.detener('silencio'));
    super.dispose();
  }

  Future<void> ejecutar(Future<void> Function() paso) async {
    setState(() {
      ocupada = true;
      error = null;
      permisoBloqueado = false;
    });
    try {
      await paso();
    } on PlatformException catch (e) {
      permisoBloqueado = e.code == 'permiso_bloqueado';
      error = e.message ??
          'No se pudo usar el micrófono. Revisa los permisos y el espacio libre.';
    } catch (_) {
      error =
          'No se pudo usar el audio. Revisa los permisos y el espacio libre. Puedes escribir tu nota.';
    } finally {
      if (mounted) setState(() => ocupada = false);
    }
  }

  Future<void> detener() async {
    timer?.cancel();
    grabando = false;
    temporal = await Herramientas.pedir<Uint8List>('terminar');
  }

  Future<void> grabar() async {
    if (!await Herramientas.permiso('audio')) {
      final estado = await Herramientas.permisoEstado('audio');
      permisoBloqueado = estado == 'bloqueado';
      error = permisoBloqueado
          ? 'Permiso de micrófono bloqueado. Ábrelo en Ajustes para grabar notas de voz.'
          : 'Micrófono sin permiso. Concede acceso o continúa sin grabar.';
      return;
    }
    if (!mounted) return;
    await Herramientas.pedir<void>('grabar');
    if (!mounted) {
      await Herramientas.detener('silencio');
      return;
    }
    grabando = true;
    restante = 45;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (mounted) setState(() => restante--);
      if (restante <= 0) {
        t.cancel();
        ejecutar(detener);
      }
    });
  }

  Future<void> escuchar() async {
    timer?.cancel();
    if (escuchando) {
      await Herramientas.detener('silencio');
      escuchando = false;
      return;
    }
    final ms = await Herramientas.pedir<int>('escuchar', temporal ?? guardado);
    escuchando = true;
    timer = Timer(Duration(milliseconds: ms ?? 45000), () {
      if (mounted) setState(() => escuchando = false);
    });
  }

  Future<bool> confirmar(String titulo) async =>
      await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(title: Text(titulo), actions: [
                TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Cancelar')),
                FilledButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Confirmar'))
              ])) ??
      false;
  @override
  Widget build(BuildContext context) => SafeArea(
      child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Nota de voz local (sin internet)',
                style: Theme.of(context).textTheme.titleLarge),
            const Text(
                'Grabación de audio 100 % offline (hasta 45 segundos). Se guarda únicamente en este teléfono; no requiere servicio de dictado ni conexión.'),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
              if (permisoBloqueado)
                Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                        onPressed: Herramientas.abrirAjustes,
                        icon: const Icon(Icons.settings_outlined),
                        label: const Text('Abrir ajustes'))),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
                onPressed: ocupada || escuchando
                    ? null
                    : () => ejecutar(grabando ? detener : grabar),
                icon: Icon(grabando ? Icons.stop : Icons.mic),
                label: Text(grabando
                    ? 'Detener · quedan $restante s'
                    : temporal != null
                        ? 'Repetir'
                        : 'Grabar')),
            if (!grabando && (temporal ?? guardado) != null)
              OutlinedButton.icon(
                  onPressed: ocupada ? null : () => ejecutar(escuchar),
                  icon: Icon(escuchando ? Icons.stop : Icons.play_arrow),
                  label: Text(escuchando ? 'Detener audio' : 'Escuchar')),
            if (temporal != null && !grabando)
              FilledButton(
                  onPressed: ocupada || escuchando
                      ? null
                      : () => ejecutar(() async {
                            if (guardado != null &&
                                !await confirmar(
                                    '¿Reemplazar la nota anterior?')) {
                              return;
                            }
                            await widget.repo
                                .guardarAudio(widget.clave, temporal!);
                            if (context.mounted) Navigator.pop(context);
                          }),
                  child: const Text('Guardar nota de voz')),
            if (guardado != null && !grabando)
              TextButton(
                  onPressed: ocupada || escuchando
                      ? null
                      : () => ejecutar(() async {
                            if (await confirmar(
                                '¿Eliminar la grabación guardada?')) {
                              await widget.repo.quitarAudio(widget.clave);
                              guardado = null;
                            }
                          }),
                  child: const Text('Eliminar grabación'))
          ])));
}
