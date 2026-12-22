import 'dart:io';
import 'trabajo_campo.dart';
import 'dart:convert';
import 'cartografia.dart';
import 'suelo_campo.dart';
import '../../data/repositories/suelo_campo.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart' show DateFormat;
import '../../data/services/captura_campo.dart';
import '../../data/services/territorio.dart';
import '../../data/repositories/trabajo_campo.dart';
import '../widgets/captura_campo.dart';

class MapaCampo extends StatefulWidget {
  const MapaCampo({super.key, this.finca = ''});
  final String finca;
  @override
  State<MapaCampo> createState() => _MapaState();
}

class _MapaState extends State<MapaCampo> {
  late final repo = Territorio(context.read<CapturaCampo>().db);
  int zona = 0;
  bool medir = false;
  List<Coordenada> vertices = [];
  List<Trabajo> trabajos = [];
  TrabajoRepository get memoria => TrabajoRepository(repo.db, widget.finca);
  SueloRepository get suelo => SueloRepository(repo.db, widget.finca);
  bool soloFavoritos = false;
  Set<String> favoritos = {};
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
            const SnackBar(content: Text('No se pudo cambiar el favorito.')));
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
                    decoration: const InputDecoration(
                        labelText: 'Nombre de la parcela'),
                    onChanged: (v) => nombre = v),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Guardar'))
                ]));
    if (ok != true || !mounted) return;
    try {
      final hora = DateTime.now().millisecondsSinceEpoch;
      await memoria.guardar(
          tipo: 'parcela',
          nombre: nombre,
          puntos: [for (final v in vertices) (pos: v, tramo: 0, ms: hora)]);
      if (mounted) {
        medir = false;
        vertices = [];
        recargar();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Revisa el nombre, las esquinas y el espacio disponible.')));
      }
    }
  }

  late final espacio = repo.espacio();
  final vista = TransformationController();
  late Future<(List, List<Lugar>, String)> datos;
  double? progreso;
  http.Client? descarga;
  @override
  void initState() {
    super.initState();
    datos = leer();
  }

  @override
  void dispose() {
    descarga?.close();
    descarga = null;
    vista.dispose();
    super.dispose();
  }

  Future<(List, List<Lugar>, String)> leer() async {
    final z = zona, finca = widget.finca;
    final fila = await repo.paquete(z);
    final lista = await memoria.historial();
    final estrellas = await suelo.favoritos();
    if (mounted && finca == widget.finca && z == zona) {
      trabajos = lista;
      favoritos = estrellas;
      if (favoritos.isEmpty) soloFavoritos = false;
    }
    final raw = fila?.data['datos'] as String? ?? await repo.incluida(z);
    return (
      jsonDecode(raw) as List,
      await repo.lugares(todos: true),
      '${fila == null ? 'Base incluida' : 'Descarga del ${DateFormat('dd/MM').format(DateTime.fromMillisecondsSinceEpoch(fila.data['fecha']))}'} · ${raw.length ~/ 1024} KB'
    );
  }

  void recargar() {
    if (mounted) setState(() => datos = leer());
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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Se conserva el mapa previo. Revisa la conexión.')));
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

  Future<void> crear([Coordenada? coords]) async {
    final x = TextEditingController(text: coords?.lat.toStringAsFixed(6)),
        y = TextEditingController(text: coords?.lon.toStringAsFixed(6)),
        nombre = TextEditingController();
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
                    18, 0, 18, 24 + MediaQuery.viewInsetsOf(ctx).bottom),
                child: Form(
                    key: key,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Lugar privado',
                              style: Theme.of(ctx).textTheme.titleLarge),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                              initialValue: tipo,
                              items: [
                                for (final t in tiposLugar)
                                  DropdownMenuItem(value: t, child: Text(t))
                              ],
                              onChanged: (v) => tipo = v!),
                          const SizedBox(height: 10),
                          TextFormField(
                              controller: nombre,
                              decoration: const InputDecoration(
                                  labelText: 'Nombre del lugar'),
                              validator: (v) => v!.trim().isEmpty
                                  ? 'Escribe un nombre'
                                  : null),
                          for (final (t, max, label) in [
                            (x, 90, 'Latitud'),
                            (y, 180, 'Longitud')
                          ])
                            Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: TextFormField(
                                    controller: t,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            signed: true, decimal: true),
                                    decoration:
                                        InputDecoration(labelText: label),
                                    validator: (v) => (double.tryParse(
                                                        v!.replaceAll(',', '.'))
                                                    ?.abs() ??
                                                999) <=
                                            max
                                        ? null
                                        : 'Coordenada inválida')),
                          TextButton.icon(
                              onPressed: () async {
                                final p = posicion(
                                    await capturar<String>(ctx, 'gps') ?? '');
                                if (p != null && ctx.mounted) {
                                  x.text = '${p.lat}';
                                  y.text = '${p.lon}';
                                }
                              },
                              icon: const Icon(Icons.my_location),
                              label: const Text(
                                  'Mi ubicación · usar GPS una vez')),
                          FilledButton(
                              onPressed: guardando
                                  ? null
                                  : () async {
                                      if (!key.currentState!.validate()) return;
                                      actualizar(() => guardando = true);
                                      await repo.guardar(nombre.text, tipo, (
                                        lat: double.parse(
                                            x.text.replaceAll(',', '.')),
                                        lon: double.parse(
                                            y.text.replaceAll(',', '.'))
                                      ));
                                      if (ctx.mounted) Navigator.pop(ctx);
                                    },
                              child: const Text('Guardar lugar'))
                        ])))));
    recargar();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: datos,
      builder: (c, s) {
        final d = s.data;
        if (d == null) {
          return Center(
              child:
                  Text(s.hasError ? 'Mapa no disponible' : 'Abriendo mapa…'));
        }
        return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              DropdownButtonFormField<int>(
                  initialValue: zona,
                  decoration:
                      const InputDecoration(labelText: 'Zona de Tarija'),
                  items: [
                    for (final (i, z) in zonas.indexed)
                      DropdownMenuItem(value: i, child: Text(z))
                  ],
                  onChanged: progreso != null
                      ? null
                      : (n) {
                          zona = n!;
                          vertices = [];
                          medir = false;
                          vista.value = Matrix4.identity();
                          recargar();
                        }),
              const SizedBox(height: 12),
              Wrap(spacing: 10, children: [
                if (Platform.isAndroid)
                  OutlinedButton.icon(
                      onPressed: medir
                          ? null
                          : () async {
                              final punto = posicion(
                                  await capturar<String>(context, 'gps') ?? '');
                              if (!mounted) return;
                              if (punto != null) {
                                await crear(punto);
                              } else if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Ubicación no disponible. Revisa el GPS y los permisos o marca un punto.')));
                              }
                            },
                      icon: const Icon(Icons.my_location),
                      label: const Text('Mi ubicación'))
                else
                  const Text(
                      'El GPS requiere Android. En este equipo puedes marcar un punto a mano.'),
              ]),
              ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                      height: (MediaQuery.sizeOf(context).height * .40)
                          .clamp(230.0, 520.0),
                      child: LayoutBuilder(builder: (_, b) {
                        final pinta =
                            _Plano(d.$1, d.$2, b.biggest, trabajos, vertices);
                        return InteractiveViewer(
                            transformationController: vista,
                            maxScale: 24,
                            child: GestureDetector(
                                onTapUp: !medir
                                    ? null
                                    : (p) => setState(() => vertices = [
                                          ...vertices,
                                          pinta.invertir(p.localPosition)
                                        ]),
                                onLongPressStart: medir
                                    ? null
                                    : (p) =>
                                        crear(pinta.invertir(p.localPosition)),
                                child: CustomPaint(
                                    size: b.biggest, painter: pinta)));
                      }))),
              const SizedBox(height: 8),
              if (medir) ...[
                const Text(
                    'Toca las esquinas en orden, sin cruzar los lados. Amplía con dos dedos. La superficie es aproximada y no tiene valor catastral.'),
                Text(
                    '${vertices.length} puntos · ${superficieCampo(vertices).toStringAsFixed(1)} m² · ${(superficieCampo(vertices) / 10000).toStringAsFixed(3)} ha'),
                Wrap(children: [
                  TextButton(
                      onPressed: vertices.isEmpty
                          ? null
                          : () => setState(() => vertices =
                              vertices.sublist(0, vertices.length - 1)),
                      child: const Text('Deshacer')),
                  FilledButton(
                      onPressed: vertices.length < 3 ? null : guardarParcela,
                      child: const Text('Guardar parcela'))
                ])
              ] else
                const Text(
                    'Para guardar tu finca, elige Nuevo lugar o mantén pulsado el mapa. Límites orientativos · GeoBolivia y geoBoundaries 2015.'),
              Wrap(spacing: 10, children: [
                if (widget.finca.isNotEmpty)
                  TextButton.icon(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => Scaffold(
                                  appBar: AppBar(
                                      title: const Text('Trabajo de campo')),
                                  body: TrabajoCampo(memoria)))),
                      icon: const Icon(Icons.route_outlined),
                      label: const Text('Iniciar recorrido')),
                FilledButton.icon(
                    onPressed: medir ? null : crear,
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: const Text('Nuevo lugar')),
                TextButton(
                    onPressed: () => vista.value = Matrix4.identity(),
                    child: const Text('Centrar mapa')),
                OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => _MapaPantallaCompleta(
                                  titulo: zonas[zona],
                                  zonas: d.$1,
                                  lugares: d.$2,
                                  trabajos: trabajos,
                                  vertices: vertices,
                                ))),
                    icon: const Icon(Icons.fullscreen),
                    label: const Text('Pantalla completa')),
                OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                MapaDetallado(zona: zona, lugares: d.$2))),
                    icon: const Icon(Icons.layers_outlined),
                    label: const Text('Mapa detallado')),
                if (widget.finca.isNotEmpty)
                  OutlinedButton.icon(
                      onPressed: () => setState(() {
                            medir = !medir;
                            vertices = [];
                          }),
                      icon: const Icon(Icons.square_foot),
                      label:
                          Text(medir ? 'Cancelar medición' : 'Añadir parcela'))
              ]),
              const SizedBox(height: 8),
              const Wrap(spacing: 8, runSpacing: 6, children: [
                Chip(
                    avatar: Icon(Icons.layers_outlined, size: 16),
                    label: Text('Límites municipales incluidos')),
                Chip(
                    avatar: Icon(Icons.map_outlined, size: 16),
                    label: Text('Mapa detallado opcional')),
                Chip(
                    avatar: Icon(Icons.my_location, size: 16),
                    label: Text('GPS real opcional')),
                Chip(
                    avatar: Icon(Icons.place_outlined, size: 16),
                    label: Text('Punto manual')),
                Chip(
                    avatar: Icon(Icons.info_outline, size: 16),
                    label: Text('Vial detallado no incluido')),
              ]),
              if (widget.finca.isNotEmpty)
                Card(
                    child: ListTile(
                        leading: const Icon(Icons.grass_outlined),
                        title: const Text('Suelo y agua'),
                        subtitle: const Text(
                            'Parcelas, pasturas y resultados de laboratorio'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => SueloCampo(suelo, [
                                      for (final t in trabajos)
                                        if (t.tipo == 'parcela' && t.cerrado) t
                                    ]))))),
              ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text('Mapa sin conexión'),
                  subtitle: FutureBuilder<String>(
                      future: espacio,
                      builder: (_, sn) =>
                          Text([d.$3, if (sn.hasData) sn.data!].join(' · '))),
                  children: [
                    const Text(
                        'Descarga de unos 4,4 MB. Se guarda solo la zona elegida. Los trazos unen visitas registradas y no indican caminos.'),
                    if (progreso != null)
                      LinearProgressIndicator(value: progreso),
                    Wrap(children: [
                      if (progreso == null) ...[
                        TextButton(
                            onPressed: descargar,
                            child: Text(d.$3.startsWith('Base')
                                ? 'Descargar zona'
                                : 'Actualizar zona')),
                        if (!d.$3.startsWith('Base'))
                          TextButton(
                              onPressed: () async {
                                await repo.borrar(zona);
                                recargar();
                              },
                              child: const Text('Borrar descarga'))
                      ] else
                        TextButton(
                            onPressed: () {
                              descarga?.close();
                              setState(() {
                                descarga = null;
                                progreso = null;
                              });
                            },
                            child: const Text('Cancelar'))
                    ])
                  ]),
              if (favoritos.isNotEmpty)
                Align(
                    alignment: Alignment.centerLeft,
                    child: FilterChip(
                        avatar: const Icon(Icons.star, size: 18),
                        label: Text('Solo favoritos (${favoritos.length})'),
                        selected: soloFavoritos,
                        onSelected: (v) => setState(() => soloFavoritos = v))),
              for (final (i, l) in d.$2.indexed)
                if (!soloFavoritos || favoritos.contains(l.id))
                  Card(
                      key: ValueKey(l.id.isNotEmpty ? l.id : 'punto-$i'),
                      child: ExpansionTile(
                          leading: CircleAvatar(child: Text('${i + 1}')),
                          title: Text(l.nombre),
                          subtitle: Text(favoritos.contains(l.id)
                              ? '${l.tipo} · Favorito'
                              : l.tipo),
                          children: [
                            Text(
                                '${l.lat.toStringAsFixed(5)}, ${l.lon.toStringAsFixed(5)}'),
                            if (l.id.isNotEmpty) ...[
                              if (widget.finca.isNotEmpty)
                                TextButton.icon(
                                    icon: Icon(favoritos.contains(l.id)
                                        ? Icons.star
                                        : Icons.star_outline),
                                    label: Text(favoritos.contains(l.id)
                                        ? 'Quitar de favoritos'
                                        : 'Marcar favorito'),
                                    onPressed: () => cambiarFavorito(l.id)),
                              FotoLocal('lugar:${l.id}', 'Foto del lugar'),
                              TextButton(
                                  onPressed: () async {
                                    if (await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                                    title: const Text(
                                                        '¿Quitar lugar y foto local?'),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                  ctx, false),
                                                          child: const Text(
                                                              'Cancelar')),
                                                      TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                  ctx, true),
                                                          child: const Text(
                                                              'Quitar'))
                                                    ])) ==
                                        true) {
                                      await repo.quitar(l.id);
                                      recargar();
                                    }
                                  },
                                  child: const Text('Eliminar lugar'))
                            ]
                          ])),
              if (d.$2.isEmpty)
                const Text(
                    'Guarda tu finca, parcelas, potreros y puntos de agua para consultarlos aquí.'),
            ]);
      });
}

class _MapaPantallaCompleta extends StatefulWidget {
  const _MapaPantallaCompleta({
    required this.titulo,
    required this.zonas,
    required this.lugares,
    required this.trabajos,
    required this.vertices,
  });
  final String titulo;
  final List zonas;
  final List<Lugar> lugares;
  final List<Trabajo> trabajos;
  final List<Coordenada> vertices;

  @override
  State<_MapaPantallaCompleta> createState() => _MapaPantallaCompletaState();
}

class _MapaPantallaCompletaState extends State<_MapaPantallaCompleta> {
  final _vista = TransformationController();

  @override
  void dispose() {
    _vista.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(widget.titulo),
          actions: [
            IconButton(
              tooltip: 'Centrar mapa',
              icon: const Icon(Icons.center_focus_strong),
              onPressed: () => _vista.value = Matrix4.identity(),
            ),
          ],
        ),
        body: LayoutBuilder(builder: (_, b) {
          final pinta = _Plano(
            widget.zonas,
            widget.lugares,
            b.biggest,
            widget.trabajos,
            widget.vertices,
          );
          return InteractiveViewer(
            transformationController: _vista,
            maxScale: 24,
            child: CustomPaint(size: b.biggest, painter: pinta),
          );
        }),
      );
}

class _Plano extends CustomPainter {
  final List<Trabajo> trabajos;
  final List<Coordenada> vertices;
  _Plano(this.zonas, this.lugares, Size size, this.trabajos, this.vertices) {
    final bounds =
        paths.map((p) => p.getBounds()).reduce((a, b) => a.expandToInclude(b));
    k = math.min(
        (size.width - 28) / bounds.width, (size.height - 28) / bounds.height);
    base = size.center(Offset.zero) - bounds.center * k;
  }
  final List zonas;
  final List<Lugar> lugares;
  late final double k;
  late final Offset base;
  late final paths = [
    for (final f in zonas) crear(f['geometry']['coordinates'])
  ];
  Path crear(dynamic datos) {
    final path = Path();
    void agregar(dynamic r) {
      if (r.first.first is num) {
        path.addPolygon(
            [for (final p in r) Offset(p[0] * .93, -p[1].toDouble())], true);
      } else {
        for (final lista in r) {
          agregar(lista);
        }
      }
    }

    agregar(datos);
    return path;
  }

  Coordenada invertir(Offset local) =>
      (lat: -(local.dy - base.dy) / k, lon: (local.dx - base.dx) / k / .93);
  void texto(Canvas c, Offset pos, String contenido, Color color) {
    final t = TextPainter(
        text: TextSpan(
            text: contenido,
            style: TextStyle(
                fontFamily: "Roboto",
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr)
      ..layout();
    t.paint(c, pos - Offset(t.width / 2, t.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xffeff1df), BlendMode.src);
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(k);
    for (final (i, path) in paths.indexed) {
      canvas.drawPath(
          path,
          Paint()
            ..color = const [
              Color(0xffc9dfbb),
              Color(0xffa9d3bb),
              Color(0xffe2deb6),
              Color(0xffb2d3c8),
              Color(0xffc5e5d7)
            ][i % 5]);
      canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0xff628f70)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1 / k);
    }
    canvas.restore();
    for (final (i, p) in paths.indexed) {
      texto(canvas, base + p.getBounds().center * k,
          zonas[i]['properties']['shapeName'], const Color(0xff173c2d));
    }
    Offset punto(Coordenada p) => base + Offset(p.lon * .93, -p.lat) * k;
    void trazo(List<Coordenada> lista, bool cerrar, Color color) {
      if (lista.isEmpty) return;
      final linea = Path()..addPolygon(lista.map(punto).toList(), cerrar);
      if (cerrar) {
        canvas.drawPath(linea, Paint()..color = color.withValues(alpha: .25));
      }
      canvas.drawPath(
          linea,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = color);
      if (identical(lista, vertices) || lista.length == 1) {
        for (final p in lista) {
          canvas.drawCircle(punto(p), 4, Paint()..color = color);
        }
      }
    }

    for (final t in trabajos) {
      final segmentos = <int, List<Coordenada>>{};
      for (final p in t.puntos) {
        segmentos.putIfAbsent(p.tramo, () => []).add(p.pos);
      }
      for (final l in segmentos.values) {
        trazo(
            l,
            t.tipo == 'parcela',
            t.tipo == 'parcela'
                ? const Color(0xff853c12)
                : const Color(0xff20598f));
      }
    }
    trazo(vertices, vertices.length >= 3, const Color(0xff902254));
    Offset? anterior;
    for (final (i, l) in lugares.indexed) {
      final pos = base + Offset(l.lon * .93, -l.lat) * k;
      if (l.tipo == 'Visita') {
        if (anterior != null) {
          canvas.drawLine(
              anterior,
              pos,
              Paint()
                ..color = Colors.brown
                ..strokeWidth = 2);
        }
        anterior = pos;
      }
      canvas.drawCircle(
          pos,
          11,
          Paint()
            ..color =
                l.id == '' ? const Color(0xffa53d1e) : const Color(0xff154737));
      texto(canvas, pos, '${i + 1}', Colors.white);
    }
  }

  @override
  bool shouldRepaint(_Plano old) =>
      old.vertices != vertices ||
      old.trabajos != trabajos ||
      old.zonas != zonas ||
      old.lugares != lugares ||
      old.k != k;
}
