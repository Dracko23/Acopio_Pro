import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/services/noticias_agro_service.dart';
import '../../../domain/models/noticia_agro_model.dart';
import '../ecosistema/comunidad_rural_screen.dart';

class NoticiasAgroScreen extends StatefulWidget {
  const NoticiasAgroScreen(
      {super.key, this.conectado = true, required this.service});

  final bool conectado;
  final NoticiasAgroService service;

  @override
  State<NoticiasAgroScreen> createState() => _NoticiasAgroScreenState();
}

class _NoticiasAgroScreenState extends State<NoticiasAgroScreen> {
  NoticiasAgroResultado? _resultado;
  String? _errorCarga;
  bool _cargando = true;
  bool _comunidad = false;
  NoticiasAgroResultado? guardado;
  String filtro = "";
  String tema = 'Todas';
  bool guardando = false;
  List<NoticiaAgroModel> marcadas = [];
  static const temas = {
    'Todas': '',
    'Guardadas': '',
    'Tarija': r'tarij|chapac',
    'Bolivia':
        r'bolivi|tarij|cochabamba|santa cruz|beni|oruro|potos[ií]|la paz|chuquisaca|pando',
    'Producción lechera': r'leche|l[aá]cteo|orde[nñ]o',
    'Ganadería': r'ganad|vaca|bovin|terner|hato|pecuari',
    'Quesería': r'queso|queser|cuajad',
    'Capacitación': r'taller|curso|capacit|formaci[oó]n|jornada t[eé]cnica',
  };

  @override
  void didUpdateWidget(NoticiasAgroScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.conectado && widget.conectado) {
      _cargar();
    }
  }

  Future<void> marcar(NoticiaAgroModel noticia) async {
    if (guardando) return;
    setState(() => guardando = true);
    try {
      final lista = await widget.service.marcar(noticia);
      if (mounted) setState(() => marcadas = lista);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e is NoticiasAgroServiceException
                ? e.message
                : 'No se pudo cambiar la selección.')));
      }
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  Widget portada(NoticiaAgroModel noticia, int orden) {
    final titulo = noticia.titulo.toLowerCase();
    final queso = RegExp(temas['Quesería']!).hasMatch(titulo);
    if (!queso &&
        !RegExp('${temas['Producción lechera']}|${temas['Ganadería']}')
            .hasMatch(titulo)) {
      final tipo = RegExp('sequ|clima|agua|lluv|helad').hasMatch(titulo)
          ? 0
          : RegExp('precio|econom|mercado|export').hasMatch(titulo)
              ? 1
              : RegExp('maíz|soya|siembra|cultivo').hasMatch(titulo)
                  ? 2
                  : 3 + orden % 2;
      final (color, icono, temaNota) = [
        (const Color(0xff145578), Icons.thunderstorm_outlined, 'Clima y agua'),
        (const Color(0xff883d23), Icons.query_stats, 'Mercados'),
        (const Color(0xff286344), Icons.grass, 'Cultivos'),
        (const Color(0xff504577), Icons.groups_rounded, 'Comunidad rural'),
        (const Color(0xff1b5660), Icons.agriculture_rounded, 'Producción')
      ][tipo];
      return DecoratedBox(
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [color, Color.lerp(color, Colors.black, .35)!])),
          child: Stack(children: [
            Positioned(
                right: -15,
                bottom: -35,
                child: Icon(icono, size: 188, color: Colors.white24)),
            Positioned(
                left: 18,
                top: 18,
                child: Icon(icono, color: Colors.white, size: 48)),
            Positioned(
                left: 18,
                bottom: 18,
                right: 10,
                child: Text(temaNota,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18)))
          ]));
    }
    return Stack(fit: StackFit.expand, children: [
      Image.asset('assets/campo/${queso ? 'queso' : 'hato'}.jpg',
          fit: BoxFit.cover, cacheWidth: 600, excludeFromSemantics: true),
      const Align(
          alignment: Alignment.bottomLeft,
          child: ColoredBox(
              color: Colors.black87,
              child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  child: Text('Foto ilustrativa',
                      style: TextStyle(color: Colors.white, fontSize: 11)))))
    ]);
  }

  @override
  void initState() {
    super.initState();
    widget.service.favoritas().then((v) {
      if (mounted) setState(() => marcadas = v);
    });
    widget.service.guardadas().then((v) {
      if (mounted && v != null) setState(() => guardado = v);
    });
    _cargar();
  }

  Future<void> _cargar() async {
    if (mounted) {
      setState(() {
        _cargando = true;
        _errorCarga = null;
      });
    }
    try {
      final data = await widget.service.cargarNoticias();
      if (!mounted) return;
      setState(() {
        _resultado = data;
        _errorCarga = null;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCarga = e is NoticiasAgroServiceException
            ? e.message
            : e.toString();
        _cargando = false;
      });
    }
  }

  void _actualizar() {
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    if (_comunidad) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Comunidad rural'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => _comunidad = false),
          ),
        ),
        body: const ComunidadRuralScreen(),
      );
    }
    final favoritos = tema == 'Guardadas';
    final result = favoritos
        ? NoticiasAgroResultado(
            noticias: marcadas, actualizadoUtc: null, desdeCache: true)
        : _resultado ?? guardado;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Noticias Agro',
                        style: TextStyle(
                            fontSize: 21, fontWeight: FontWeight.w800)),
                    Text('Actualidad para el campo boliviano',
                        style: Theme.of(context).textTheme.bodyMedium),
                  ]),
            ),
            IconButton.filledTonal(
              tooltip: 'Actualizar noticias',
              onPressed: _cargando ? null : _actualizar,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ]),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => setState(() => _comunidad = true),
            icon: const Icon(Icons.groups_2_outlined),
            label: const Text('Publicaciones de la comunidad local'),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final t in temas.keys)
                  Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                          label: Text(t),
                          selected: tema == t,
                          onSelected: (_) => setState(() => tema = t)))
              ])),
          const SizedBox(height: 10),
          if (_cargando && result == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorCarga != null && result == null)
            _sinNoticias(_errorCarga!)
          else if (result != null) ...[
            Text(
              favoritos
                  ? 'Títulos y fuentes guardados en este dispositivo'
                  : result.desdeCache
                      ? 'Sin señal · mostrando lo último guardado'
                      : 'Actualizado ${DateFormat('dd/MM · HH:mm').format((result.actualizadoUtc ?? DateTime.now()).toLocal())}',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
                decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Buscar por tema o medio'),
                onChanged: (v) =>
                    setState(() => filtro = v.trim().toLowerCase())),
            const SizedBox(height: 14),
            LayoutBuilder(builder: (context, c) {
              final ancho =
                  c.maxWidth >= 720 ? (c.maxWidth - 14) / 2 : c.maxWidth;
              final patron = RegExp(temas[tema]!);
              final lista = result.noticias.where((n) {
                final texto = '${n.titulo} ${n.fuente}'.toLowerCase();
                return patron.hasMatch(texto) && texto.contains(filtro);
              });
              if (lista.isEmpty) {
                return Text(favoritos && marcadas.isEmpty
                    ? 'Toca el marcador de una noticia para guardarla aquí.'
                    : 'No encontramos noticias para esa búsqueda.');
              }
              return Wrap(spacing: 14, children: [
                for (final (orden, item) in lista.indexed)
                  SizedBox(width: ancho, child: _noticiaCard(item, orden))
              ]);
            }),
          ],
        ],
      ),
    );
  }

  Widget _sinNoticias(String error) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(color: context.tono(LactoColors.borde)),
            borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.wifi_off_rounded, color: context.tono(LactoColors.piedra)),
          const SizedBox(height: 8),
          const Text('Aún no hay noticias guardadas',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Conéctate a internet y toca “Reintentar carga”.'),
          const SizedBox(height: 8),
          Text(error,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 12, color: context.tono(LactoColors.piedra))),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('btn_reintentar_noticias'),
            onPressed: _actualizar,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reintentar carga'),
          ),
        ]),
      );

  Widget _noticiaCard(NoticiaAgroModel item, int orden) => Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: context.tono(LactoColors.borde)),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
          onTap: () async {
            try {
              if (await launchUrl(Uri.parse(item.url),
                  mode: LaunchMode.externalApplication)) {
                return;
              }
            } catch (_) {}
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text(
                      'No se pudo abrir la fuente. Comprueba la conexión.')));
            }
          },
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(height: 146, child: portada(item, orden)),
            Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          [
                            item.fuente,
                            if (item.publicadaUtc != null)
                              DateFormat('dd/MM/yyyy')
                                  .format(item.publicadaUtc!.toLocal())
                          ].join(' · '),
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text(item.titulo,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      Row(children: [
                        const Icon(Icons.open_in_new_rounded, size: 18),
                        const SizedBox(width: 8),
                        const Expanded(child: Text('Leer en la fuente')),
                        IconButton(
                            isSelected: marcadas.any((n) => n.url == item.url),
                            tooltip: marcadas.any((n) => n.url == item.url)
                                ? 'Quitar de guardadas'
                                : 'Guardar noticia',
                            onPressed: guardando ? null : () => marcar(item),
                            selectedIcon: const Icon(Icons.bookmark_rounded),
                            icon: const Icon(Icons.bookmark_border_rounded))
                      ])
                    ]))
          ])));
}
