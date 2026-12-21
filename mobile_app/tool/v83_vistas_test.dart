import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/core/di/acopio_bloc_module.dart';
import 'package:lactoruta_tarija/core/di/gestion_ganadera_module.dart';
import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/control_calidad_form_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/entrega_form_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/productores_screen.dart';

import '../test/widget/test_app_factory.dart';

void main() {
  testWidgets('V8.3 · Capturas responsivas y de denegación por defecto',
      (tester) async {
    final dir = Platform.environment['LAB_IMAGENES'];
    if (dir != null) {
      await tester.runAsync(() async {
        await Directory(dir).create(recursive: true);
        for (final (name, path) in [
          ('Roboto', 'assets/fonts/NotoSans-Regular.ttf'),
          ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
        ]) {
          await (FontLoader(name)..addFont(rootBundle.load(path))).load();
        }
      });
    }

    final key = GlobalKey();
    Future<void> captura(String nombre) async {
      expect(tester.takeException(), isNull, reason: nombre);
      if (dir == null) return;
      await tester.runAsync(() async {
        final img = await (key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage();
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('$dir/$nombre.png')
            .writeAsBytes(data!.buffer.asUint8List());
        img.dispose();
      });
    }

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final acopio = AcopioRepositoryImpl(database: db);
    final gestion = GestionGanaderaRepositoryImpl(database: db);
    final entrega = (await acopio.getEntregasConCalidad()).first;

    Future<void> renderEntrega(
      String nombre,
      Size size,
      double scale,
      bool dark,
      double keyboard,
    ) async {
      setTestViewport(tester, size);
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
            home: MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(scale),
                viewInsets: EdgeInsets.only(bottom: keyboard),
              ),
              child: RepositoryProvider.value(
                value: CapturaCampo(db),
                child: AcopioBlocModule.provide(
                  repository: acopio,
                  child: GestionGanaderaModule.provide(
                    repository: gestion,
                    child: const EntregaFormScreen(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('form_temp_field')));
      await tester.pumpAndSettle();
      await captura(nombre);
    }

    await renderEntrega('entrega_320_1_5x_claro', const Size(320, 640), 1.5, false, 0);
    await renderEntrega('entrega_360_1_3x_oscuro_teclado', const Size(360, 800), 1.3, true, 240);
    await renderEntrega('entrega_768_1_0x_claro', const Size(768, 1024), 1.0, false, 0);

    // Control de calidad a 360px 1.5x claro
    setTestViewport(tester, const Size(360, 800));
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.5),
            ),
            child: AcopioBlocModule.provide(
              repository: acopio,
              child: ControlCalidadFormScreen(entrega: entrega),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await captura('control_calidad_360_1_5x_claro');

    // ProductoresScreen con productorIdRestringido vacío (denegación por defecto)
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: AcopioBlocModule.provide(
            repository: acopio,
            child: const ProductoresScreen(productorIdRestringido: ''),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await captura('denegado_sin_finca');

    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
