import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'paisaje_valle.dart';
import '../../domain/usecases/lacto_ia.dart';

const metas = [
  'Produzco leche',
  'Recolecto leche',
  'Administro un centro de acopio',
  'Elaboro productos lácteos',
  'Tengo una finca agrícola o ganadera',
  'Estoy comenzando un emprendimiento',
  'Quiero aprender'
];

class VistaV9 extends InheritedWidget {
  const VistaV9(
      {super.key,
      required this.meta,
      required this.avanzado,
      required this.exterior,
      required this.vibrar,
      required this.cambiar,
      required super.child});
  final int meta;
  final bool avanzado, exterior, vibrar;
  final Future<void> Function(int, bool, bool, bool) cambiar;
  static VistaV9? de(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<VistaV9>();
  @override
  bool updateShouldNotify(VistaV9 old) =>
      meta != old.meta ||
      avanzado != old.avanzado ||
      exterior != old.exterior ||
      vibrar != old.vibrar;
}

class AjustesVista extends StatefulWidget {
  const AjustesVista({super.key, required this.child});
  final Widget child;
  @override
  State<AjustesVista> createState() => _AjustesState();
}

class _AjustesState extends State<AjustesVista> {
  int meta = 0;
  bool avanzado = false, exterior = false, vibrar = false;
  static const key = 'lacto.v9.vista';
  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    try {
      final x = (await SharedPreferences.getInstance()).getStringList(key);
      if (mounted && x != null && x.length == 4) {
        setState(() {
          meta = (int.tryParse(x[0]) ?? 0).clamp(0, 6);
          avanzado = x[1] == '1';
          exterior = x[2] == '1';
          vibrar = x[3] == '1';
        });
      }
    } catch (_) {/* Se conserva el modo sencillo. */}
  }

  Future<void> guardar(int m, bool a, bool e, bool v) async {
    final p = await SharedPreferences.getInstance();
    if (!await p.setStringList(
        key, ['$m', a ? '1' : '0', e ? '1' : '0', v ? '1' : '0'])) {
      throw const FormatException('No se pudieron conservar los ajustes.');
    }
    if (mounted) {
      setState(() {
        meta = m;
        avanzado = a;
        exterior = e;
        vibrar = v;
      });
    }
    if (v) await HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final alto = exterior || MediaQuery.highContrastOf(context);
    final b = Theme.of(context), dark = b.brightness == Brightness.dark;
    final tinta = dark ? Colors.white : Colors.black;
    final base = dark ? Colors.black : Colors.white;
    final t = alto
        ? b.copyWith(
            scaffoldBackgroundColor: base,
            colorScheme: b.colorScheme.copyWith(
                surface: base,
                onSurface: tinta,
                onSurfaceVariant: tinta,
                outline: tinta,
                primary:
                    dark ? const Color(0xff70ffe0) : const Color(0xff004234)),
            textTheme: b.textTheme.apply(bodyColor: tinta, displayColor: tinta),
            cardTheme: b.cardTheme.copyWith(
                color: base,
                shape: RoundedRectangleBorder(
                    side: BorderSide(color: tinta, width: 1.7),
                    borderRadius: BorderRadius.circular(16))),
            inputDecorationTheme: b.inputDecorationTheme.copyWith(
                enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: tinta, width: 2))))
        : b;
    return VistaV9(
        meta: meta,
        avanzado: avanzado,
        exterior: exterior,
        vibrar: vibrar,
        cambiar: guardar,
        child: Theme(data: t, child: widget.child));
  }
}

Widget objetivoVista(int meta, ValueChanged<int> cambiar) =>
    DropdownButtonFormField<int>(
        key: const Key('v9_objetivo'),
        initialValue: meta,
        isExpanded: true,
        decoration: const InputDecoration(
            labelText: '¿Qué quieres hacer con LactoRuta?'),
        items: [
          for (final (i, n) in metas.indexed)
            DropdownMenuItem(
                value: i,
                child: Text(n, maxLines: 2, overflow: TextOverflow.ellipsis))
        ],
        onChanged: (n) {
          if (n != null) cambiar(n);
        });
Future<void> opcionesVista(BuildContext context) async {
  final vista = VistaV9.de(context)!;
  var m = vista.meta, a = vista.avanzado, e = vista.exterior, v = vista.vibrar;
  await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (c) => StatefulBuilder(
          builder: (c, cambio) => SafeArea(
                  child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      children: [
                    Text('Personaliza tu jornada',
                        style: Theme.of(c).textTheme.headlineSmall),
                    const SizedBox(height: 16),
                    objetivoVista(m, (n) => cambio(() => m = n)),
                    const Text(
                        'Solo cambia los accesos de esta pantalla. Los permisos dependen de tu cuenta.'),
                    SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: a,
                        onChanged: (x) => cambio(() => a = x),
                        title: Text(a ? 'Modo avanzado' : 'Modo sencillo'),
                        subtitle: const Text(
                            'Mostrar indicadores y comparaciones en Hoy')),
                    SwitchListTile(
                        key: const Key('v9_contraste'),
                        contentPadding: EdgeInsets.zero,
                        value: e,
                        onChanged: (x) => cambio(() => e = x),
                        title: const Text('Alto contraste para exteriores')),
                    SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: v,
                        onChanged: (x) => cambio(() => v = x),
                        title: const Text('Vibración al elegir acciones')),
                    FilledButton(
                        onPressed: () async {
                          try {
                            await vista.cambiar(m, a, e, v);
                            if (c.mounted) Navigator.pop(c);
                          } catch (_) {
                            if (c.mounted) {
                              ScaffoldMessenger.of(c).showSnackBar(const SnackBar(
                                  content: Text(
                                      'No se pudo guardar. Revisa el espacio disponible.')));
                            }
                          }
                        },
                        child: const Text('Guardar preferencias'))
                  ]))));
}

class ResumenJornada extends StatelessWidget {
  const ResumenJornada(
      {super.key,
      required this.titulo,
      required this.cantidad,
      required this.datos,
      required this.fraccion,
      required this.etiqueta,
      required this.onPanel});
  final String titulo, etiqueta;
  final double cantidad, fraccion;
  final List<(String, double)> datos;
  final VoidCallback onPanel;
  @override
  Widget build(BuildContext context) {
    final exterior = VistaV9.de(context)?.exterior == true;
    return Material(
        color: exterior ? Colors.black : const Color(0xff102a43),
        shape: RoundedRectangleBorder(
            side:
                BorderSide(color: exterior ? Colors.white : Colors.transparent),
            borderRadius: BorderRadius.circular(23)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onPanel,
            child: Semantics(
                button: true,
                label: 'Ver indicadores de esta finca',
                child: DefaultTextStyle.merge(
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Stack(children: [
                            if (!exterior)
                              const Positioned.fill(
                                  child: PaisajeValle(tema: 2)),
                            Positioned.fill(
                                child: DecoratedBox(
                                    decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [
                              Colors.black.withValues(alpha: .86),
                              Colors.black.withValues(alpha: .73),
                              Colors.black.withValues(alpha: .14)
                            ], stops: const [
                              0,
                              .51,
                              1
                            ])))),
                            Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(18, 16, 14, 16),
                                child: Row(children: [
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                        Text(titulo),
                                        Text(litros(cantidad),
                                            style: const TextStyle(
                                                fontSize: 37,
                                                fontWeight: FontWeight.w900,
                                                height: 1.22,
                                                letterSpacing: -1.1))
                                      ])),
                                  const CircleAvatar(
                                      backgroundColor: Color(0xff102a43),
                                      foregroundColor: Colors.white,
                                      child: Icon(Icons.insights_rounded))
                                ]))
                          ]),
                          Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 12, 16, 14),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    LayoutBuilder(builder: (c, b) {
                                      final ancho = b.maxWidth,
                                          grande = MediaQuery.textScalerOf(c)
                                                  .scale(14) >
                                              17;
                                      final cols = grande || ancho < 260
                                          ? 1
                                          : datos.length == 4 && ancho < 400
                                              ? 2
                                              : datos.length;
                                      return Wrap(runSpacing: 8, children: [
                                        for (final d in datos)
                                          SizedBox(
                                              width: ancho / cols,
                                              child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(d.$1,
                                                        style: const TextStyle(
                                                            fontSize: 12,
                                                            color: Color(
                                                                0xffdceaf4))),
                                                    Text(litros(d.$2),
                                                        style: const TextStyle(
                                                            fontSize: 18,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold))
                                                  ]))
                                      ]);
                                    }),
                                    const SizedBox(height: 10),
                                    ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: LinearProgressIndicator(
                                            value: fraccion.clamp(0, 1),
                                            minHeight: 6,
                                            color: const Color(0xff39dfc3),
                                            backgroundColor:
                                                const Color(0xff425c72),
                                            semanticsLabel: etiqueta)),
                                    const SizedBox(height: 6),
                                    Text(etiqueta,
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.white))
                                  ]))
                        ])))));
  }
}
