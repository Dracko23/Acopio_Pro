import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'package:lactoruta_tarija/presentation/widgets/paisaje_valle.dart';

void main() {
  testWidgets('V9 · dos alternativas con la misma jornada', (t) async {
    t.view.physicalSize = const Size(390, 780);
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

    for (final a in [true, false]) {
      const fondo = Color(0xff102a43), verde = Color(0xff126951);
      await t.pumpWidget(RepaintBoundary(
          key: key,
          child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              home: Scaffold(
                  body: ListView(padding: const EdgeInsets.all(18), children: [
                Text(a ? 'A   /   La jornada' : 'B   /   La libreta',
                    style: const TextStyle(
                        color: verde, fontWeight: FontWeight.bold)),
                const ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Finca Erquis',
                        style: TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold)),
                    subtitle: Text('San Lorenzo · Datos de prueba'),
                    trailing: Icon(Icons.notifications_none_outlined)),
                if (a) ...[
                  Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          color: fondo),
                      clipBehavior: Clip.antiAlias,
                      child: const Column(children: [
                        SizedBox(
                            height: 97,
                            width: double.infinity,
                            child: PaisajeValle(tema: 2)),
                        ListTile(
                            title: Text('Producción de hoy',
                                style: TextStyle(color: Colors.white)),
                            subtitle: Text('30 L',
                                style: TextStyle(
                                    fontSize: 38,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white)),
                            trailing: Text('5 L libres',
                                style: TextStyle(color: Colors.white))),
                        Padding(
                            padding: EdgeInsets.all(18),
                            child: LinearProgressIndicator(
                                value: 25 / 30,
                                minHeight: 8,
                                color: Color(0xff14b8a6))),
                      ])),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.water_drop_outlined),
                      label: const Text('Anotar ordeño')),
                  OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.local_shipping_outlined),
                      label: const Text('Registrar entrega')),
                ] else ...[
                  const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('30 L',
                          style: TextStyle(
                              fontSize: 56, fontWeight: FontWeight.bold))),
                  const Text('Hoy · 5 L disponibles'),
                  for (final x in [
                    '25 L en espera',
                    '0 L aceptados',
                    '5 L disponibles',
                    'Consultar cobros'
                  ])
                    ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(x),
                        leading: const Icon(Icons.circle_outlined),
                        trailing: const Icon(Icons.chevron_right)),
                  FilledButton(
                      onPressed: () {},
                      child: const Text('Registrar una operación'))
                ],
                const ListTile(
                    leading: Icon(Icons.graphic_eq),
                    title: Text('Preguntar a LactoIA'),
                    subtitle: Text('Consulta local')),
                const Text('Actividad de hoy',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const ListTile(
                    title: Text('Ordeño de la mañana'),
                    subtitle: Text('30 L · Registrado en el teléfono'),
                    leading: Icon(Icons.check_circle_outline))
              ])))));
      await t.pumpAndSettle();
      await captura(a ? 'jornada' : 'libreta');
    }
  });
}
