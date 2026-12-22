import 'dart:io';
import '../widgets/borrador_campo.dart';
import 'dart:typed_data';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/medios_campo.dart';
import '../../data/services/jornada_sync.dart';
import '../../data/repositories/red_campo.dart';
import '../widgets/captura_campo.dart';
import '../widgets/paisaje_valle.dart';

class ComunidadCubit extends Cubit<List<FichaRed>> {
  ComunidadCubit(this.repo, this.sync) : super([]) {
    sync.cambiosRed.addListener(cargar);
    cargar();
  }
  final RedCampo repo;
  final JornadaSync sync;
  int version = 0;
  Future<void> cargar() async {
    final v = ++version;
    final lista = await repo.leer();
    if (!isClosed && version == v) emit(lista);
  }

  Future<void> ejecutar(Future<void> Function() paso) async {
    await paso();
    await cargar();
    unawaited(sync.actualizar());
  }

  @override
  Future<void> close() {
    sync.cambiosRed.removeListener(cargar);
    return super.close();
  }
}

Future<bool?> nuevaHistoria(BuildContext c, JornadaSync sync, String municipio,
        {String? inicio}) =>
    showModalBottomSheet<bool>(
        context: c,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 620),
        builder: (_) => _Publicar(sync, municipio, inicio));

class _Publicar extends StatefulWidget {
  const _Publicar(this.sync, this.municipio, this.inicio);
  final JornadaSync sync;
  final String municipio;
  final String? inicio;
  @override
  State<_Publicar> createState() => _PublicarState();
}

class _PublicarState extends State<_Publicar> with BorradorCampo<_Publicar> {
  late final clave =
      'comunidad:${widget.sync.identidad}:${widget.municipio}:${widget.inicio == 'incidencia'}';
  File? clip;
  Future<void> descartar(File? f) async {
    if (f == null) return;
    try {
      if (await f.exists()) await f.delete();
      if (Platform.isLinux && await f.parent.exists()) await f.parent.delete();
    } on FileSystemException {
      /* El sistema también limpia la caché temporal. */
    }
  }

  @override
  Map<String, String> extras() => {'tema': tema};
  @override
  void aplicarExtras(Map<String, String> datos) {
    if (RedCampo.temas.contains(datos['tema'])) tema = datos['tema']!;
  }

  final alias = TextEditingController(),
      texto = TextEditingController(),
      comunidad = TextEditingController();
  late final municipio = TextEditingController(text: widget.municipio),
      departamento = TextEditingController(text: 'Tarija');
  late String tema =
      widget.inicio == 'incidencia' ? 'Caminos afectados' : 'Experiencia';
  String? formato, error;
  bool ocupado = false, compartir = false, ubicacion = false;
  Uint8List? bytes;
  final lat = TextEditingController(), lon = TextEditingController();
  @override
  void initState() {
    super.initState();
    recuperar(clave, {
      'alias': alias,
      'texto': texto,
      'municipio': municipio,
      'comunidad': comunidad,
      'departamento': departamento
    });
    if (['foto', 'video'].contains(widget.inicio)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) adjuntar(widget.inicio!);
      });
    }
  }

  @override
  void dispose() {
    unawaited(descartar(clip));
    for (final t in [
      alias,
      texto,
      comunidad,
      municipio,
      departamento,
      lat,
      lon
    ]) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> adjuntar(String tipo) async {
    setState(() {
      ocupado = true;
      error = null;
    });
    try {
      Uint8List? data;
      File? archivoClip;
      if (tipo == 'foto') {
        data = await capturar<Uint8List>(context, 'foto');
      } else {
        final archivo = Platform.isLinux
            ? true
            : await showModalBottomSheet<bool>(
                context: context,
                builder: (c) => SafeArea(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                      ListTile(
                          leading: const Icon(Icons.videocam_outlined),
                          title: const Text('Grabar video'),
                          onTap: () => Navigator.pop(c, false)),
                      ListTile(
                          leading: const Icon(Icons.video_library_outlined),
                          title: const Text('Elegir video'),
                          onTap: () => Navigator.pop(c, true))
                    ])));
        if (archivo != null) archivoClip = await MediosCampo.video(archivo);
      }
      if (!mounted) {
        await descartar(archivoClip);
        return;
      }
      if (data != null || archivoClip != null) {
        unawaited(descartar(clip));
        clip = archivoClip;
        setState(() {
          formato = tipo;
          bytes = data;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => error = e is FormatException
            ? e.message
            : Platform.isLinux
                ? 'Comprueba que tengas Zenity y FFmpeg. También puedes escribir sin archivo.'
                : 'No se pudo adjuntar el archivo. Prueba con un MP4 corto o una foto.');
      }
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<void> guardar() async {
    if (ocupado) return;
    setState(() {
      ocupado = true;
      error = null;
    });
    try {
      final org = widget.sync.organizacion;
      if (compartir && org == null) {
        throw const FormatException(
            'Vuelve a vincular tu organización o guarda en privado.');
      }
      final x = double.tryParse(lat.text.replaceAll(',', '.')),
          y = double.tryParse(lon.text.replaceAll(',', '.'));
      if (ubicacion &&
          (x == null ||
              y == null ||
              !x.isFinite ||
              !y.isFinite ||
              x.abs() > 90 ||
              y.abs() > 180)) {
        throw const FormatException(
            'Revisa las coordenadas o desmarca la ubicación.');
      }
      await RedCampo(widget.sync.db).crear(
          texto: texto.text,
          alias: alias.text,
          tema: tema,
          municipio: municipio.text,
          comunidad: comunidad.text,
          departamento: departamento.text,
          org: compartir ? org : null,
          archivo: bytes,
          video: clip,
          borrador: clave,
          formato: formato,
          lat: ubicacion ? x : null,
          lon: ubicacion ? y : null);
      unawaited(widget.sync.actualizar());
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          ocupado = false;
          error = e is FormatException
              ? e.message
              : 'No se pudo guardar. Conservamos tu borrador abierto.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext c) {
    Widget campo(TextEditingController ctrl, String label,
            {int lines = 1, int max = 80}) =>
        Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
                controller: ctrl,
                maxLines: lines,
                maxLength: max,
                decoration:
                    InputDecoration(labelText: label, counterText: '')));
    return SafeArea(
        child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                18, 0, 18, 18 + MediaQuery.viewInsetsOf(c).bottom),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Compartir en el campo',
                      style: Theme.of(c).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  aviso,
                  DropdownButtonFormField<String>(
                      key: ValueKey(tema),
                      initialValue: tema,
                      isExpanded: true,
                      decoration:
                          const InputDecoration(labelText: 'Tema o incidencia'),
                      items: [
                        for (final t in RedCampo.temas)
                          DropdownMenuItem(value: t, child: Text(t))
                      ],
                      onChanged: (v) {
                        setState(() => tema = v!);
                        anotar();
                      }),
                  const SizedBox(height: 12),
                  campo(texto, '¿Qué pasó o qué aprendiste?',
                      lines: 3, max: 1500),
                  if (bytes != null || clip != null) ...[
                    if (formato == 'foto')
                      ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.memory(bytes!,
                              height: 210, fit: BoxFit.cover))
                    else
                      ClipCampo((ruta) async {
                        await clip!.copy(ruta);
                      }, key: ObjectKey(clip)),
                    Wrap(alignment: WrapAlignment.spaceBetween, children: [
                      TextButton.icon(
                          onPressed: ocupado ? null : () => adjuntar(formato!),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Repetir')),
                      TextButton.icon(
                          onPressed: ocupado
                              ? null
                              : () => setState(() {
                                    unawaited(descartar(clip));
                                    clip = null;
                                    bytes = null;
                                    formato = null;
                                  }),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Quitar'))
                    ])
                  ] else ...[
                    Wrap(spacing: 8, children: [
                      OutlinedButton.icon(
                          onPressed: ocupado ? null : () => adjuntar('foto'),
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: const Text('Foto')),
                      OutlinedButton.icon(
                          onPressed: ocupado ? null : () => adjuntar('video'),
                          icon: const Icon(Icons.video_call_outlined),
                          label: const Text('Video'))
                    ]),
                    Text(
                        'Máximo ${MediosCampo.segundos} s · ${MediosCampo.limite ~/ 1048576} MB. Solo se conserva el inicio de los videos largos.',
                        style: Theme.of(c).textTheme.bodySmall)
                  ],
                  if (ocupado) const LinearProgressIndicator(),
                  const SizedBox(height: 14),
                  campo(alias, 'Tu alias'),
                  campo(comunidad, 'Comunidad'),
                  ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text('${municipio.text} · ${departamento.text}'),
                      children: [
                        campo(municipio, 'Municipio'),
                        campo(departamento, 'Departamento')
                      ]),
                  CheckboxListTile(
                      value: ubicacion,
                      onChanged: (v) => setState(() => ubicacion = v!),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Añadir zona aproximada'),
                      subtitle:
                          const Text('Se redondea a una décima de grado.')),
                  if (ubicacion) ...[
                    campo(lat, 'Latitud'),
                    campo(lon, 'Longitud')
                  ],
                  SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: compartir,
                      onChanged: widget.sync.organizacion == null
                          ? null
                          : (b) => setState(() => compartir = b),
                      title: Text(compartir
                          ? 'Compartir con ${widget.sync.organizacion}'
                          : 'Solo en este dispositivo'),
                      subtitle: Text(widget.sync.organizacion == null
                          ? 'Vincula tu organización en Mi campo para compartir.'
                          : 'Evita nombres completos, domicilios y datos privados. Comparte solo material autorizado.')),
                  if (error != null)
                    Text(error!,
                        style: TextStyle(color: Theme.of(c).colorScheme.error)),
                  FilledButton(
                      onPressed: ocupado ? null : guardar,
                      child: Text(compartir
                          ? 'Publicar en mi organización'
                          : 'Guardar en privado')),
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Cancelar'))
                ])));
  }
}

class ClipCampo extends StatefulWidget {
  const ClipCampo(this.copiar, {super.key, this.alto = 240});
  final Future<void> Function(String) copiar;
  final double alto;
  @override
  State<ClipCampo> createState() => _ClipState();
}

class _ClipState extends State<ClipCampo> with WidgetsBindingObserver {
  VideoPlayerController? ctrl;
  Directory? dir;
  bool ocupado = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) ctrl?.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final d = dir;
    final v = ctrl;
    unawaited(() async {
      await v?.dispose();
      if (d != null && await d.exists()) await d.delete(recursive: true);
    }());
    super.dispose();
  }

  Future<void> reproducir() async {
    if (ocupado) return;
    setState(() => ocupado = true);
    try {
      if (ctrl != null) {
        final v = ctrl!;
        if (v.value.isPlaying) {
          await v.pause();
        } else {
          await v.play();
        }
        return;
      }
      final carpeta = await Directory.systemTemp.createTemp('lacto-');
      try {
        final f = File('${carpeta.path}/video.mp4');
        await widget.copiar(f.path);
        if (!mounted) return;
        if (Platform.isLinux) {
          final r = await Process.run(
              'vlc', ['--no-one-instance', '--play-and-exit', f.path]);
          if (r.exitCode != 0) throw StateError('Reproductor');
        } else {
          dir = carpeta;
          final v = VideoPlayerController.file(f);
          ctrl = v;
          await v.initialize();
          if (mounted) {
            await v.setLooping(true);
            await v.play();
          }
        }
      } finally {
        if (dir == null && await carpeta.exists()) {
          await carpeta.delete(recursive: true);
        }
      }
    } catch (_) {
      if (mounted) {
        await ctrl?.dispose();
        ctrl = null;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content:
                  Text('No se pudo reproducir. En Linux se necesita VLC.')));
        }
      }
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  @override
  Widget build(BuildContext c) => SizedBox(
      height: widget.alto,
      child: ColoredBox(
          color: LactoColors.azulTinta,
          child: Stack(fit: StackFit.expand, children: [
            if (ctrl?.value.isInitialized == true)
              Center(
                  child: AspectRatio(
                      aspectRatio: ctrl!.value.aspectRatio,
                      child: VideoPlayer(ctrl!)))
            else
              const PaisajeValle(tema: 1),
            Center(
                child: ocupado
                    ? const CircularProgressIndicator()
                    : IconButton.filled(
                        onPressed: reproducir,
                        tooltip: ctrl?.value.isPlaying == true
                            ? 'Pausar'
                            : 'Reproducir video',
                        iconSize: 42,
                        icon: Icon(ctrl?.value.isPlaying == true
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded)))
          ])));
}

class ComunidadCampo extends StatefulWidget {
  const ComunidadCampo(this.municipio, {this.onNoticias, super.key});
  final String municipio;
  final VoidCallback? onNoticias;
  @override
  State<ComunidadCampo> createState() => _ComunidadCampoState();
}

class _ComunidadCampoState extends State<ComunidadCampo> {
  String filtro = 'Recientes', lugar = '';
  bool ahorro = false;
  @override
  void initState() {
    super.initState();
    JornadaSync.ahorro().then((v) {
      if (mounted) setState(() => ahorro = v);
    });
  }

  Future<void> elegirZona(List<FichaRed> todos) async {
    final opciones = <String, String>{'': 'Todas las zonas'};
    for (final f in todos) {
      final m = f.p.municipio.trim(), c = f.p.comunidad.trim();
      opciones['m:$m'] = m;
      if (c.isNotEmpty) opciones['c:$m · $c'] = '$m · $c';
    }
    final n = await buscarEnLista(context, 'Municipio o comunidad', opciones);
    if (mounted && n != null) {
      setState(() {
        lugar = n;
        if (filtro == 'Mi zona') filtro = 'Recientes';
      });
    }
  }

  Future<void> cambiarAhorro() async {
    try {
      final valor = !ahorro;
      await JornadaSync.ahorrar(valor);
      if (mounted) setState(() => ahorro = valor);
    } catch (e) {
      aviso(e);
    }
  }

  ComunidadCubit get cubit => context.read<ComunidadCubit>();
  void aviso(Object e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e is FormatException
              ? e.message
              : 'No se pudo guardar. Revisa los datos.')));
    }
  }

  Future<void> redactar([String? inicio]) async {
    final ok = await nuevaHistoria(context, cubit.sync, widget.municipio,
        inicio: inicio);
    if (ok == true && mounted) {
      await cubit.cargar();
      if (mounted) setState(() => filtro = 'Recientes');
    }
  }

  Future<void> comentarios(FichaRed f) async {
    final autor = TextEditingController(), texto = TextEditingController();
    bool enviando = false;
    await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        constraints: const BoxConstraints(maxWidth: 580),
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, cambiar) => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                    20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Comentarios',
                          style: Theme.of(ctx).textTheme.titleLarge),
                      for (final r in f.p.respuestas)
                        ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(r.autorAlias),
                            subtitle: Text(r.contenido)),
                      if (f.p.respuestas.isEmpty)
                        const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Text('Sé la primera persona en comentar.')),
                      TextField(
                          controller: autor,
                          maxLength: 80,
                          decoration:
                              const InputDecoration(labelText: 'Tu alias')),
                      TextField(
                          controller: texto,
                          maxLength: 600,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                              labelText: 'Escribe un comentario')),
                      FilledButton(
                          onPressed: enviando
                              ? null
                              : () async {
                                  if (autor.text.trim().isEmpty ||
                                      texto.text.trim().length < 4) {
                                    aviso(const FormatException(
                                        'Escribe tu alias y al menos 4 letras.'));
                                    return;
                                  }
                                  cambiar(() => enviando = true);
                                  try {
                                    await cubit.ejecutar(() => cubit.repo
                                        .comentar(f, texto.text, autor.text));
                                    if (ctx.mounted) Navigator.pop(ctx);
                                  } catch (e) {
                                    aviso(e);
                                    if (ctx.mounted) {
                                      cambiar(() => enviando = false);
                                    }
                                  }
                                },
                          child: Text(f.datos['org'] == null
                              ? 'Guardar comentario'
                              : 'Comentar en la organización'))
                    ]))));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    autor.dispose();
    texto.dispose();
  }

  Future<void> decidir(FichaRed f, bool quitar) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: Text(quitar
                    ? '¿Eliminar esta publicación?'
                    : '¿Denunciar y ocultar?'),
                content: Text(quitar
                    ? 'Se quitarán también el archivo y los comentarios.'
                    : f.datos['org'] == null
                        ? 'Se ocultará en este dispositivo.'
                        : 'La administración recibirá el aviso y la publicación se ocultará aquí.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(quitar ? 'Eliminar' : 'Denunciar'))
                ]));
    if (ok == true && mounted) {
      await cubit
          .ejecutar(() => cubit.repo.ocultar(f,
              eliminar: quitar, administrador: cubit.sync.administrador))
          .catchError(aviso);
    }
  }

  @override
  Widget build(BuildContext c) {
    final todos = c.watch<ComunidadCubit>().state;
    final lista = todos
        .where((f) =>
            lugar.isEmpty ||
            lugar == 'm:${f.p.municipio.trim()}' ||
            lugar == 'c:${f.p.municipio.trim()} · ${f.p.comunidad.trim()}')
        .where((f) => switch (filtro) {
              'Videos' => f.datos['formato'] == 'video',
              'Guardados' => f.p.esFavorito,
              'Reportes' => RedCampo.temas.indexOf(f.datos['tema'] ?? '') >= 5,
              'Mi zona' =>
                f.p.municipio.toLowerCase() == widget.municipio.toLowerCase(),
              _ => true
            })
        .toList();
    return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 690),
            child: RefreshIndicator(
                onRefresh: () async {
                  await cubit.sync.actualizar(solicitarComunidad: true);
                  if (mounted) await cubit.cargar();
                },
                child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 90),
                    itemCount: lista.isEmpty ? 2 : lista.length + 1,
                    itemBuilder: (ctx, i) {
                      if (i == 0) {
                        return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(children: [
                                    const Icon(Icons.groups_rounded),
                                    const SizedBox(width: 10),
                                    Expanded(
                                        child: Text('En ${widget.municipio}',
                                            style: Theme.of(c)
                                                .textTheme
                                                .titleLarge
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.bold))),
                                    IconButton(
                                        tooltip:
                                            'Filtrar por municipio o comunidad',
                                        onPressed: () => elegirZona(todos),
                                        icon: const Icon(Icons.tune)),
                                    IconButton(
                                        isSelected: ahorro,
                                        tooltip: ahorro
                                            ? 'Desactivar ahorro de datos'
                                            : 'Activar ahorro de datos',
                                        onPressed: cambiarAhorro,
                                        icon: const Icon(Icons.data_saver_off),
                                        selectedIcon:
                                            const Icon(Icons.data_saver_on))
                                  ])),
                              if (lugar.isNotEmpty)
                                Align(
                                    alignment: Alignment.centerLeft,
                                    child: InputChip(
                                        label: Text(lugar.substring(2),
                                            overflow: TextOverflow.ellipsis),
                                        onDeleted: () =>
                                            setState(() => lugar = ''))),
                              if (ahorro)
                                const Padding(
                                    padding: EdgeInsets.only(bottom: 8),
                                    child: Text(
                                        'Ahorro de datos activo. Desliza hacia abajo para enviar y recibir publicaciones. La jornada se sigue actualizando.')),
                              Card(
                                  child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            if (lista.isEmpty)
                                              FilledButton.icon(
                                                  onPressed: () => redactar(
                                                      filtro == 'Videos'
                                                          ? 'video'
                                                          : null),
                                                  icon: const Icon(Icons.add),
                                                  label: const Text(
                                                      'Crear publicación'))
                                            else
                                              OutlinedButton.icon(
                                                  onPressed: redactar,
                                                  icon: const Icon(
                                                      Icons.edit_outlined),
                                                  label: const Text(
                                                      '¿Qué hay de nuevo en tu campo?')),
                                            Wrap(
                                                alignment:
                                                    WrapAlignment.spaceEvenly,
                                                children: [
                                                  for (final (tipo, label, icon)
                                                      in [
                                                    (
                                                      'foto',
                                                      'Foto',
                                                      Icons.add_a_photo_outlined
                                                    ),
                                                    (
                                                      'video',
                                                      'Video',
                                                      Icons
                                                          .video_camera_back_outlined
                                                    ),
                                                    (
                                                      'incidencia',
                                                      'Reportar',
                                                      Icons.campaign_outlined
                                                    )
                                                  ])
                                                    TextButton.icon(
                                                        onPressed: () =>
                                                            redactar(tipo),
                                                        icon: Icon(icon),
                                                        label: Text(label))
                                                ])
                                          ]))),
                              const SizedBox(height: 10),
                              SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(children: [
                                    for (final t in [
                                      'Recientes',
                                      'Videos',
                                      'Mi zona',
                                      'Reportes',
                                      'Guardados'
                                    ])
                                      Padding(
                                          padding:
                                              const EdgeInsets.only(right: 8),
                                          child: ChoiceChip(
                                              label: Text(t),
                                              selected: t == filtro,
                                              onSelected: (_) => setState(() {
                                                    filtro = t;
                                                    if (t == 'Mi zona') {
                                                      lugar = '';
                                                    }
                                                  })))
                                  ])),
                              const SizedBox(height: 10)
                            ]);
                      }
                      if (lista.isEmpty) {
                        return Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(children: [
                              const SizedBox(
                                  height: 140,
                                  width: double.infinity,
                                  child: PaisajeValle(tema: 2)),
                              Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(children: [
                                    Text(
                                        filtro == 'Recientes'
                                            ? 'Tu comunidad empieza aquí'
                                            : 'Aún no hay publicaciones en este filtro',
                                        style:
                                            Theme.of(c).textTheme.titleLarge),
                                    const SizedBox(height: 8),
                                    const Text(
                                        'Comparte cómo cuidas el ganado, muestra tu cosecha o avisa si un camino está cortado. Los reportes son de la comunidad.'),
                                    if (widget.onNoticias != null) ...[
                                      const SizedBox(height: 12),
                                      FilledButton.tonalIcon(
                                        onPressed: widget.onNoticias,
                                        icon: const Icon(Icons.newspaper_rounded),
                                        label: const Text(
                                            'Ver noticias del sector'),
                                      ),
                                    ],
                                  ]))
                            ]));
                      }
                      final f = lista[i - 1], p = f.p, d = f.datos;
                      final status = d['org'] == null
                          ? 'Privado'
                          : d['pendiente'] == 1
                              ? 'Por enviar'
                              : 'Organización';
                      return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Card(
                              key: ValueKey(p.id),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    ListTile(
                                        leading: CircleAvatar(
                                            child: Text(p.autorAlias.characters
                                                .take(1)
                                                .toString()
                                                .toUpperCase())),
                                        title: Text(p.autorAlias,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        subtitle: Text(
                                            '${p.comunidad} · ${p.municipio}\n${DateFormat('dd/MM HH:mm').format(p.fechaUtc.toLocal())} · $status'),
                                        trailing: PopupMenuButton<bool>(
                                            onSelected: (b) => decidir(f, b),
                                            itemBuilder: (_) => [
                                                  if (d['propio'] == 1 ||
                                                      cubit.sync.administrador)
                                                    const PopupMenuItem(
                                                        value: true,
                                                        child: Text(
                                                            'Eliminar publicación')),
                                                  if (d['propio'] != 1)
                                                    const PopupMenuItem(
                                                        value: false,
                                                        child: Text(
                                                            'Denunciar y ocultar'))
                                                ])),
                                    Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            16, 0, 16, 12),
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(d['tema'] ?? p.titulo,
                                                  style: Theme.of(c)
                                                      .textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w700)),
                                              if (d['denunciada'] == 1 &&
                                                  cubit.sync.administrador)
                                                Text(
                                                    'Denunciada · pendiente de revisión',
                                                    style: TextStyle(
                                                        color: Theme.of(c)
                                                            .colorScheme
                                                            .error)),
                                              if (RedCampo.temas.indexOf(
                                                      d['tema'] ?? '') >=
                                                  5)
                                                const Text(
                                                    'Reporte comunitario sin verificar'),
                                              const SizedBox(height: 6),
                                              Text([
                                                p.problema,
                                                p.solucionPropuesta,
                                                p.resultadoObservado
                                              ]
                                                  .where((x) => x.isNotEmpty)
                                                  .join('\n'))
                                            ])),
                                    if (d['formato'] == 'video')
                                      if ((d['tam'] ?? 0) == 0)
                                        const Text('Video fuera de la caché')
                                      else
                                        ClipCampo(
                                            (ruta) => cubit.repo
                                                .reproducible(p.id, File(ruta)),
                                            key: ValueKey(p.id),
                                            alto: 340)
                                    else if (d['formato'] != null)
                                      FutureBuilder<Uint8List?>(
                                          future: cubit.repo.archivo(p.id),
                                          builder: (_, s) {
                                            final b = s.data;
                                            if (b == null) {
                                              return Text(s.connectionState ==
                                                      ConnectionState.done
                                                  ? 'Archivo fuera de la caché'
                                                  : 'Cargando…');
                                            }

                                            return Image.memory(b,
                                                fit: BoxFit.cover,
                                                height: 290,
                                                cacheWidth: 800,
                                                errorBuilder: (_, a, t) =>
                                                    const Text(
                                                        'Foto no disponible.'));
                                          }),
                                    Wrap(
                                        alignment: WrapAlignment.spaceEvenly,
                                        children: [
                                          TextButton.icon(
                                              onPressed: d['util'] == 1
                                                  ? null
                                                  : () => cubit
                                                      .ejecutar(() =>
                                                          cubit.repo.util(f))
                                                      .catchError(aviso),
                                              icon: Icon(d['util'] == 1
                                                  ? Icons.thumb_up
                                                  : Icons.thumb_up_outlined),
                                              label: Text(
                                                  'Útil ${p.votosUtiles}')),
                                          TextButton.icon(
                                              onPressed: () => comentarios(f),
                                              icon: const Icon(
                                                  Icons.chat_bubble_outline),
                                              label: Text(
                                                  'Comentar ${p.respuestas.length}')),
                                          IconButton(
                                              tooltip: p.esFavorito
                                                  ? 'Quitar de guardados'
                                                  : 'Guardar publicación',
                                              onPressed: () async {
                                                await cubit.repo.base
                                                    .alternarFavoritoPublicacion(
                                                        p.id);
                                                await cubit.cargar();
                                              },
                                              icon: Icon(p.esFavorito
                                                  ? Icons.bookmark
                                                  : Icons.bookmark_border))
                                        ]),
                                    if (p.respuestas.isNotEmpty)
                                      Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              16, 0, 16, 16),
                                          child: Text(
                                              '${p.respuestas.last.autorAlias} · ${p.respuestas.last.contenido}',
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis))
                                  ])));
                    }))));
  }
}
