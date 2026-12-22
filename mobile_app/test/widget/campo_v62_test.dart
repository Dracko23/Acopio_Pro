import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/presentation/widgets/captura_campo.dart';
import 'test_app_factory.dart';

void main() {
  testWidgets(
      'Recepción parcial desde Ruta y liquidación de la finca en 412 px',
      (t) async {
    setTestViewport(t, const Size(412, 915));
    addTearDown(t.view.reset);
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final id = await AcopioRepositoryImpl(database: db).inicializarPrimeraFinca(
        nombreFinca: 'El Valle', municipio: 'San Lorenzo');
    final g = GestionGanaderaRepositoryImpl(database: db);
    await g.registrarDeclaracionEntrega(
        productorId: id,
        fechaHoraUtc: DateTime.now().toUtc(),
        litros: 25,
        compradorNombre: 'Los Álamos',
        precioPactadoBs: 5);
    SharedPreferences.setMockInitialValues({
      ...testSharedPreferences,
      'lactoruta.setup.productor.v1': id,
      'lactoruta.setup.operacion.v1': 'centroAcopio'
    });
    await t.pumpWidget(testLactoRutaApp(db));
    await t.pumpAndSettle();
    Finder key(String k) => find.byKey(Key(k));
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f.last);
      await t.pumpAndSettle();
      await t.tap(f.last);
      await t.pumpAndSettle();
    }

    Future<void> entrar(String k, String text) async {
      await t.ensureVisible(key(k));
      await t.enterText(key(k), text);
      await t.pumpAndSettle();
    }

    await tap(find.text('Recibir leche'));
    await tap(find.text('Sin declaración previa'));
    await tap(find.textContaining('Los Álamos'));
    await entrar('form_temp_field', '4');
    await entrar('form_densidad_field', '1.031');
    await tap(key('form_alcohol_result'));
    await tap(find.text('Aprobada'));
    await tap(key('form_estado_operativo_dropdown'));
    await tap(find.text('Aceptada'));
    await entrar('rechazo_parcial', '2');
    await entrar('form_motivo_field', 'Envase dañado');
    await tap(key('form_guardar_btn'));
    await tap(find.text('Guardar entrega'));
    expect((await g.getDeclaracionesEntrega()).single.pendiente, isFalse);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(find.text('Negocio'));
    await tap(find.text('Dinero'));
    await tap(find.text('Cobros'));
    await tap(key('fab_nueva_liquidacion'));
    await tap(find.text('Confirmar Bs 115.00'));
    expect((await g.getLiquidaciones()).single.saldoPendienteBs, 115);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await tap(find.text('Anotar pago'));
    await entrar('pago_monto_field', '50');
    await entrar('pago_comprobante_field', 'R-03');
    await tap(key('btn_confirmar_pago'));
    expect((await g.getLiquidaciones()).single.saldoPendienteBs, 65);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
  });

  testWidgets(
      'OCR requiere confirmación, cancelación y permisos no cambian importes',
      (t) async {
    final ref = TextEditingController(text: 'original'),
        bs = TextEditingController(text: '2');
    final mock = t.binding.defaultBinaryMessenger;
    mock.setMockMethodCallHandler(CapturaCampo.canal, (c) async {
      if (c.method == 'qr') {
        throw PlatformException(code: 'denied', message: 'Permiso denegado');
      }
      return 'Recibo: A-13\nTotal Bs 50,25';
    });
    addTearDown(() => mock.setMockMethodCallHandler(CapturaCampo.canal, null));
    await t.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Builder(
                builder: (context) => Column(children: [
                      FilledButton(
                          onPressed: () =>
                              leerCodigo(context, ref, ocr: true, monto: bs),
                          child: const Text('OCR')),
                      FilledButton(
                          onPressed: () => leerCodigo(context, ref),
                          child: const Text('QR'))
                    ])))));
    Future<void> tocar(String label) async {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }

    await tocar('OCR');
    await tocar('Tomar foto');
    expect(bs.text, '2');
    await tocar('Cancelar');
    expect(ref.text, 'original');
    await tocar('QR');
    await tocar('Elegir imagen');
    expect(find.text('Permiso denegado'), findsOneWidget);
    await tocar('OCR');
    await tocar('Tomar foto');
    await tocar('Usar lectura');
    expect(bs.text, '50.25');
    expect(ref.text, 'A-13');
    ref.dispose();
    bs.dispose();
  });
  testWidgets('Hoy accesible, alertas y navegación de finca a acopio en 360 px',
      (t) async {
    final dir = Platform.environment['LAB_IMAGENES'];
    final sem = t.ensureSemantics();
    setTestViewport(t, const Size(360, 800));
    addTearDown(t.view.reset);
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final id = await AcopioRepositoryImpl(database: db).inicializarPrimeraFinca(
        nombreFinca: 'Finca Erquis', municipio: 'San Lorenzo');
    final g = GestionGanaderaRepositoryImpl(database: db);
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
    Future<void> oscuro(String nombre) async {
      t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await t.pumpAndSettle();
      await captura('noche_$nombre');
      t.platformDispatcher.clearPlatformBrightnessTestValue();
      await t.pumpAndSettle();
    }

    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    await oscuro('hoy');
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    sem.dispose();
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpAndSettle();
    await captura('ampliada');
    t.platformDispatcher.clearTextScaleFactorTestValue();
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Centro de alertas'));
    await t.pumpAndSettle();
    expect(find.text('Entregas sin confirmar'), findsOneWidget);
    await captura('alertas');
    await t.tapAt(const Offset(15, 15));
    await t.pumpAndSettle();
    Future<void> abrir(String s) async {
      final f = find.text(s).last;
      if (Scrollable.maybeOf(t.element(f)) != null) {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
      }
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await abrir('Negocio');
    await captura('finca');
    await oscuro('finca');
    await abrir('Acopio');
    await captura('ruta');
    await oscuro('ruta');
    await abrir('Recepciones');
    await captura('acopio');
    await t.tap(find.byKey(const Key('entregas_add_fab')));
    await t.pumpAndSettle();
    await captura('recibir');
    expect(find.text('Entrega del productor'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await abrir('Comunidad');
    await captura('comunidad');
    await abrir('Crear publicación');
    await captura('publicar');
    await t.enterText(
        find.byType(TextField).at(0), 'Prueba de campo en laboratorio');
    await t.enterText(find.byType(TextField).at(1), 'Productor de prueba');
    await t.enterText(find.byType(TextField).at(2), 'Laboratorio');
    Future<void> pulsar(String label) async {
      final f = find.text(label).last;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await pulsar('Guardar en privado');
    expect(find.text('Prueba de campo en laboratorio'), findsOneWidget);
    await pulsar('Comentar 0');
    await t.enterText(find.byType(TextField).last, 'Gracias por compartir');
    await t.enterText(find.byType(TextField).first, 'Usuario de prueba');
    await pulsar('Guardar comentario');
    await captura('comentarios');
    expect(find.text('Comentar 1'), findsOneWidget);
    await abrir('Mi campo');
    await abrir('Mapa de campo');
    for (var intento = 0;
        intento < 60 && find.text('Abriendo mapa…').evaluate().isNotEmpty;
        intento++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
    await t.pumpAndSettle();
    final nuevoLugar = find.text('Nuevo lugar');
    if (nuevoLugar.evaluate().isEmpty) {
      await t.drag(find.byType(ListView).first, const Offset(0, -260));
      await t.pumpAndSettle();
    }
    expect(nuevoLugar, findsOneWidget,
        reason: find
            .byType(Text)
            .evaluate()
            .map((e) => (e.widget as Text).data)
            .join('/'));
    await captura('mapa');
    for (var intento = 0;
        intento < 5 && find.textContaining('Base incluida').evaluate().isEmpty;
        intento++) {
      await t.drag(find.byType(ListView).first, const Offset(0, -260));
      await t.pumpAndSettle();
    }
    expect(find.textContaining('Base incluida'), findsOneWidget);
    await t.tap(find.byTooltip('Volver'));
    await t.pumpAndSettle();
    await abrir('Tiempo y pronóstico');
    await captura('tiempo');
    await t.tap(find.byTooltip('Volver'));
    await t.pumpAndSettle();
    await abrir('Noticias y comunidad');
    if (dir != null) {
      final ctx = t.element(find.byType(Image).first);
      await t.runAsync(() =>
          precacheImage(t.widget<Image>(find.byType(Image).first).image, ctx));
      await t.pumpAndSettle();
    }
    await captura('feed');
    await oscuro('feed');
    final marcar = find.byTooltip('Guardar noticia');
    await t.ensureVisible(marcar);
    await t.pumpAndSettle();
    await t.tap(marcar);
    await t.pumpAndSettle();
    await abrir('Guardadas');
    expect(find.byTooltip('Quitar de guardadas'), findsOneWidget);
    expect(find.text('Producción lechera en Tarija'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
  });
}
