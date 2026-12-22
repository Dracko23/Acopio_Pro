import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lactoruta_tarija/core/di/acopio_bloc_module.dart';
import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/bitacora_v9.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/domain/usecases/lacto_ia.dart';
import 'package:lactoruta_tarija/presentation/bloc/acopio/acopio_event.dart';
import 'package:lactoruta_tarija/presentation/bloc/ganaderia/gestion_ganadera_bloc.dart';
import 'package:lactoruta_tarija/presentation/screens/lacto_ia_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/mapa_campo.dart';
import 'package:lactoruta_tarija/presentation/screens/productor/productor_pagos_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Capturas reales RC2 (Cobros Bs 342, LactoIA, Mapa)', (t) async {
    await initializeDateFormatting('es', null);
    await t.runAsync(() async {
      for (final (name, path) in [
        ('Roboto', 'assets/fonts/NotoSans-Regular.ttf'),
        if (AppTheme.fontFamily != 'Roboto')
          (AppTheme.fontFamily, 'assets/fonts/NotoSans-Regular.ttf'),
        ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ]) {
        await (FontLoader(name)..addFont(rootBundle.load(path))).load();
      }
    });
    final outDir = Directory('../docs/capturas/rc2/despues')
      ..createSync(recursive: true);

    final db =
        AppDatabase.forTesting(NativeDatabase.memory(), seedDemoData: false);
    addTearDown(db.close);
    final a = AcopioRepositoryImpl(database: db);
    final g = GestionGanaderaRepositoryImpl(database: db);
    final p1 = await a.inicializarPrimeraFinca(
        nombreFinca: 'Finca Erquis Lab', municipio: 'San Lorenzo');
    await g.guardarConfiguracionPerfil(
      perfil: PerfilUsuario.productor,
      modo: ModoOperacion.real,
      productorActivoId: p1,
    );
    final j = (await db.select(db.jornadas).get()).single;
    final eid = await a.crearEntrega(
      jornadaId: j.id,
      productorId: p1,
      recolectorId: j.recolectorId,
      codigoLoteTrazabilidad: 'LR-RC2-CAP',
      cantidadLitros: 90,
      tipoEnvase: 'Acero',
      estadoOperativo: EstadoOperativoEntrega.aceptada,
      observaciones: '',
      temperaturaCelsius: 4.0,
      pruebaAlcoholAprobada: true,
      densidad: 1.031,
    );
    await g.crearLiquidacionEntrega(
      entregaId: eid,
      productorId: p1,
      compradorId: '',
      nombreComprador: 'EBA San Lorenzo',
      fechaEntregaUtc: DateTime.now().toUtc(),
      litros: 90,
      precioPactadoBs: 3.80,
    );

    final acopioBloc = AcopioBlocModule.createBloc(a)
      ..add(const CargarAcopioEvent());
    final ganBloc = GestionGanaderaBloc(repository: g)
      ..add(const CargarGestionGanaderaEvent());
    addTearDown(acopioBloc.close);
    addTearDown(ganBloc.close);

    final key = GlobalKey();
    Future<void> capturarPng(String nombre) async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await t.runAsync(() async {
        final img = await boundary.toImage(pixelRatio: 2.0);
        try {
          return await img.toByteData(format: ui.ImageByteFormat.png);
        } finally {
          img.dispose();
        }
      });
      if (bytes == null) {
        throw StateError('No se pudo codificar $nombre.png');
      }
      File('${outDir.path}/$nombre.png')
          .writeAsBytesSync(bytes.buffer.asUint8List());
    }

    Future<void> guardar(String nombre, Size size, Widget child) async {
      await t.binding.setSurfaceSize(size);
      await t.pumpWidget(
        RepaintBoundary(
          key: key,
          child: RepositoryProvider.value(
            value: CapturaCampo(db),
            child: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: acopioBloc),
                BlocProvider.value(value: ganBloc),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                home: child,
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await capturarPng(nombre);
    }

    await guardar(
        'cobros_342', const Size(412, 915), const ProductorPagosScreen());

    final cuentas = await g.getLiquidaciones(productorId: p1);
    final resumen = ResumenFinca(
      finca: p1,
      ahora: DateTime.now().add(const Duration(minutes: 1)),
      cuentas: cuentas,
    );
    await guardar(
      'lacto_ia_342',
      const Size(412, 915),
      LactoIAScreen(
        libro: BitacoraV9(db, p1),
        recomendaciones: const [
          (
            titulo: 'Saldo pendiente de cobro',
            mensaje: 'Tienes Bs 342,00 en liquidaciones confirmadas sin pago.',
            fuente: 'Registros locales de tu finca',
          ),
        ],
        consultar: (q, ctx) =>
            LactoIA.interpretar(q, resumen, contextoAnterior: ctx),
        vigente: () => true,
      ),
    );
    await t.enterText(
        find.byKey(const Key('consulta_ia')), '¿Cuánto me deben?');
    await t.tap(find.byTooltip('Enviar'));
    await t.pumpAndSettle();
    await capturarPng('lacto_ia_342_respuesta');

    await t.binding.setSurfaceSize(const Size(412, 915));
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: RepositoryProvider.value(
          value: CapturaCampo(db),
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: acopioBloc),
              BlocProvider.value(value: ganBloc),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              home: Scaffold(
                appBar: AppBar(title: const Text('Mapa de campo')),
                body: MapaCampo(finca: p1),
              ),
            ),
          ),
        ),
      ),
    );
    for (var intento = 0;
        intento < 60 && find.text('Abriendo mapa…').evaluate().isNotEmpty;
        intento++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
    await t.pumpAndSettle();
    await capturarPng('mapa_rc2');
    await t.binding.setSurfaceSize(null);
    expect(t.takeException(), isNull);
  });
}
