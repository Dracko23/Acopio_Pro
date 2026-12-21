import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';

import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';

import '../test/widget/test_app_factory.dart';

void main() {
  testWidgets('Vistas de la jornada en una finca aislada', (t) async {
    final dir = Platform.environment['LAB_IMAGENES'];

    setTestViewport(t, const Size(360, 800));
    addTearDown(t.view.reset);
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final id = await AcopioRepositoryImpl(database: db).inicializarPrimeraFinca(
        nombreFinca: 'Finca Erquis', municipio: 'San Lorenzo');
    final g = GestionGanaderaRepositoryImpl(database: db);
    await g.registrarAnimal(
        productorId: id,
        codigoIdentificacion: 'TJ-07',
        nombre: 'Luna',
        raza: 'Criolla',
        fechaNacimientoUtc: DateTime.utc(2021),
        estadoProductivo: EstadoProductivoAnimal.enOrdeno);
    final now = DateTime.now().toUtc();
    final o = await g.registrarOrdeno(
        productorId: id,
        fechaUtc: now,
        turno: TurnoOrdeno.manana,
        litros: 30,
        vacasEnOrdeno: 2,
        destino: DestinoOrdeno.porAsignar);
    await g.registrarDeclaracionEntrega(
        productorId: id, fechaHoraUtc: now, litros: 25, origenOrdenoId: o.id);
    // Base de laboratorio con preferencias aisladas.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      ...testSharedPreferences,
      'lactoruta.setup.finca.v1': 'Finca Erquis',
      'lactoruta.setup.productor.v1': id
    });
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

    await t.pumpWidget(RepaintBoundary(key: key, child: testLactoRutaApp(db)));
    await t.pumpAndSettle();
    await captura('hoy');

    Future<void> ir(Finder f) async {
      await t.ensureVisible(f.last);
      await t.pumpAndSettle();
      await t.tap(f.last);
      await t.pumpAndSettle();
    }

    await ir(find.text('Registrar'));
    await captura('registrar');
    await t.tapAt(const Offset(12, 10));
    await t.pumpAndSettle();
    await ir(find.text('Anotar ordeño'));
    await captura('ordeno');
    await t.tapAt(const Offset(12, 10));
    await t.pumpAndSettle();
    await ir(find.text('Registrar entrega de leche'));
    await captura('declaracion');
    await t.pageBack();
    await t.pumpAndSettle();
    await ir(find.text('Mi campo'));
    await captura('campo');
    await ir(find.text('Ganado'));
    await captura('ganado');
    await ir(find.text('Nuevo animal'));
    await captura('animal');
    await t.tapAt(const Offset(12, 10));
    await t.pumpAndSettle();
    await ir(find.text('Identificar animal'));
    await captura('identificar');
    await t.tapAt(const Offset(12, 10));
    await t.pumpAndSettle();
    await ir(find.byTooltip('Volver'));
    await ir(find.text('Mapa de campo'));
    for (var i = 0;
        i < 20 && find.text('Abriendo mapa…').evaluate().isNotEmpty;
        i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 150)));
      await t.pumpAndSettle();
    }
    await captura('mapa');
    await ir(find.text('Negocio'));
    await captura('negocio');
    await ir(find.text('Dinero'));
    await ir(find.text('Balance'));
    await ir(find.text('Proveedores y personal'));
    await captura('directorio');
    await ir(find.text('Proveedor'));
    await captura('proveedor');
    await t.tapAt(const Offset(12, 10));
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    await ir(find.text('Comunidad'));
    await captura('comunidad');
  });
}
