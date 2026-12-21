import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'package:lactoruta_tarija/presentation/widgets/paisaje_valle.dart';

void main() {
  testWidgets('Tres conceptos de jornada', (t) async {
    t.view.physicalSize = const Size(360, 480);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final dir = Platform.environment['LAB_IMAGENES'];
    final key = GlobalKey();
    if (dir != null) {
      await t.runAsync(() async {
        for (final (name, path) in [
          ('Roboto', 'assets/fonts/NotoSans-Regular.ttf'),
          ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf')
        ]) {
          await (FontLoader(name)..addFont(rootBundle.load(path))).load();
        }
      });
    }
    Future<void> captura(String nombre) async {
      expect(t.takeException(), isNull, reason: nombre);
      if (dir == null) return;
      await t.runAsync(() async {
        final img = await (key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage();
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('$dir/$nombre.png').writeAsBytes(data!.buffer.asUint8List());
        img.dispose();
      });
    }

    for (final i in [0, 1, 2]) {
      final tono = [
        const Color(0xff105342),
        const Color(0xff24395b),
        const Color(0xff853f28)
      ][i];
      await t.pumpWidget(RepaintBoundary(
          key: key,
          child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                  body: ListView(padding: const EdgeInsets.all(16), children: [
                Text(
                    [
                      'A   /   Valle verde',
                      'B   /   Libreta azul',
                      'C   /   Tierra y sol'
                    ][i],
                    style: TextStyle(color: tono, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text('Finca Erquis',
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const Text('San Lorenzo · Productor'),
                const SizedBox(height: 12),
                ClipRRect(
                    borderRadius: BorderRadius.circular(i == 1 ? 6 : 20),
                    child: Stack(children: [
                      Positioned.fill(
                          child: i == 0
                              ? Image.asset('assets/campo/hato.jpg',
                                  fit: BoxFit.cover)
                              : i == 1
                                  ? ColoredBox(color: tono)
                                  : const PaisajeValle()),
                      Positioned.fill(
                          child: DecoratedBox(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [
                        tono,
                        tono.withValues(alpha: .84),
                        tono.withValues(alpha: .03)
                      ], stops: const [
                        0,
                        .4,
                        1
                      ])))),
                      const Padding(
                          padding: EdgeInsets.all(18),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Producción de hoy',
                                    style: TextStyle(color: Colors.white)),
                                Text('30,0 L',
                                    style: TextStyle(
                                        fontSize: 38,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white))
                              ])),
                    ])),
                const SizedBox(height: 8),
                if (i == 1)
                  for (final item in [
                    'Anotar ordeño',
                    'Declarar entrega',
                    'Ver mis cobros'
                  ])
                    ListTile(
                        tileColor: Colors.white,
                        title: Text(item),
                        trailing: const Icon(Icons.east))
                else ...[
                  Row(children: [
                    for (final v in ['25 L pendientes', '5 L disponibles'])
                      Expanded(
                          child: Card(
                              child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Text(v))))
                  ]),
                  const SizedBox(height: 12),
                  if (i == 0)
                    FilledButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.add),
                        label: const Text('Anotar ordeño')),
                  Row(children: [
                    for (final v in i == 0
                        ? ['Entrega', 'Ganado', 'Cobros']
                        : ['Ordeño', 'Ganado', 'Entrega'])
                      Expanded(
                          child: TextButton(onPressed: () {}, child: Text(v)))
                  ])
                ]
              ])))));
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await t.pumpAndSettle();
      await captura('concepto_$i');
    }
  });
}
