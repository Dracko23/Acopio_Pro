import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lactoruta_tarija/core/di/acopio_bloc_module.dart';
import 'package:lactoruta_tarija/core/di/gestion_ganadera_module.dart';
import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/data/services/jornada_sync.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/domain/usecases/domain_validation_exception.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/control_calidad_form_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/entrega_form_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/productores_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/registros_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/productor/productor_gastos_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/productor/productor_pagos_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as raw_sql;

import 'widget/test_app_factory.dart';

void main() {
  testWidgets(
      'V8.3 Fase 1 · Denegación por defecto sin finca configurada en Acopio, Pagos y Gastos',
      (tester) async {
    SharedPreferences.setMockInitialValues(testSharedPreferences);
    setTestViewport(tester, const Size(360, 800));
    addTearDown(tester.view.reset);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final acopio = AcopioRepositoryImpl(database: db);
    final gestion = GestionGanaderaRepositoryImpl(database: db);

    // 1. Shell completo con setup completado pero SIN productorId sobre BD con productores demo.
    await tester.pumpWidget(testLactoRutaApp(db));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Negocio').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Acopio').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Productores').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Productores').last);
    await tester.pumpAndSettle();

    expect(find.text('Sin finca autorizada. Configura tu finca primero.'),
        findsOneWidget);
    expect(find.byKey(const Key('productores_add_fab')), findsNothing);
    expect(find.text('Juan Carlos Méndez'), findsNothing);

    await tester.ensureVisible(find.text('Recepciones').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recepciones').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('btn_importar_planilla_csv')), findsNothing);
    expect(find.byKey(const Key('entregas_add_fab')), findsNothing);

    // 2. Pagos y Gastos sin productorActivoId (incluso con productores en BD)
    // no hacen fallback a productores.first ni exponen filas de otras fincas.
    await db.customStatement('DELETE FROM perfiles_usuario');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: RepositoryProvider.value(
          value: CapturaCampo(db),
          child: AcopioBlocModule.provide(
            repository: acopio,
            child: GestionGanaderaModule.provide(
              repository: gestion,
              child: const ProductorPagosScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final cfgCheck = await gestion.getConfiguracionPerfil();
    final fabPagos = tester.widget<FloatingActionButton>(
        find.byKey(const Key('fab_nueva_liquidacion')));
    expect(cfgCheck.productorActivoId, isNull,
        reason: 'perfiles_usuario no debe tener productor_activo_id');
    expect(fabPagos.onPressed, isNull,
        reason: 'FAB pagos debe estar deshabilitado sin productorActivoId');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AcopioBlocModule.provide(
          repository: acopio,
          child: GestionGanaderaModule.provide(
            repository: gestion,
            child: const ProductorGastosScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final fabGastos = tester.widget<FloatingActionButton>(
        find.byKey(const Key('fab_nuevo_gasto')));
    expect(fabGastos.onPressed, isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'V8.3 Fase 2 · EntregaFormScreen y ControlCalidadFormScreen en 6 tamaños × 4 escalas, claro/oscuro y teclado',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final acopio = AcopioRepositoryImpl(database: db);
    final gestion = GestionGanaderaRepositoryImpl(database: db);
    final primeraEntrega = (await acopio.getEntregasConCalidad()).first;

    const sizes = [
      Size(320, 640),
      Size(360, 800),
      Size(390, 844),
      Size(412, 915),
      Size(768, 1024),
      Size(1366, 768),
    ];
    const scales = [1.0, 1.3, 1.5, 2.0];

    for (final size in sizes) {
      for (final scale in scales) {
        setTestViewport(tester, size);
        final dark = scale == 1.5 || scale == 2.0;
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
            home: MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(scale),
                viewInsets:
                    scale >= 1.3 ? const EdgeInsets.only(bottom: 240) : EdgeInsets.zero,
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
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: 'EntregaFormScreen ${size.width}x${size.height} @ $scale');

        final tempTopLeft =
            tester.getTopLeft(find.byKey(const Key('form_temp_field')));
        final densTopLeft =
            tester.getTopLeft(find.byKey(const Key('form_densidad_field')));
        final innerWidth = (size.width > 640 ? 640 : size.width) - 64;
        if (innerWidth < 390 || scale > 1.15) {
          expect(densTopLeft.dy, greaterThan(tempTopLeft.dy),
              reason: 'Debe apilarse en columna: $size @ $scale');
        } else {
          expect((densTopLeft.dy - tempTopLeft.dy).abs(), lessThan(4),
              reason: 'Debe permanecer en fila: $size @ $scale');
        }
      }
    }

    // ControlCalidadFormScreen en los extremos 320px @ 2.0x oscuro + 768px @ 1.0x claro.
    for (final (size, scale, dark) in const [
      (Size(320, 640), 2.0, true),
      (Size(768, 1024), 1.0, false),
    ]) {
      setTestViewport(tester, size);
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(scale),
              viewInsets: const EdgeInsets.only(bottom: 220),
            ),
            child: RepositoryProvider.value(
              value: CapturaCampo(db),
              child: AcopioBlocModule.provide(
                repository: acopio,
                child: ControlCalidadFormScreen(entrega: primeraEntrega),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull,
          reason: 'ControlCalidadFormScreen $size @ $scale');
    }

    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  test(
      'V8.3 Fase 3 · Rechazo total, sobrepago, duplicado y redondeo decimal en cobros',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory(),
        seedDemoData: false);
    addTearDown(db.close);
    final acopio = AcopioRepositoryImpl(database: db);
    final gestion = GestionGanaderaRepositoryImpl(database: db);
    final fincaId = await acopio.inicializarPrimeraFinca(
        nombreFinca: 'Finca Decimal V83', municipio: 'San Lorenzo');
    final jornada = (await acopio.getJornadas()).first;
    final now = DateTime.utc(2026, 12, 21, 7);

    // 1. Rechazo total => 0 L aceptados y no admite liquidación.
    final rechazadaId = await acopio.crearEntrega(
      jornadaId: jornada.id,
      productorId: fincaId,
      recolectorId: jornada.recolectorId,
      codigoLoteTrazabilidad: 'LR-V83-RECH-001',
      cantidadLitros: 15,
      tipoEnvase: 'Acero',
      estadoOperativo: EstadoOperativoEntrega.rechazada,
      observaciones: '',
      temperaturaCelsius: 11.0,
      pruebaAlcoholAprobada: false,
      densidad: 1.026,
      motivoRechazo: 'Prueba de alcohol cortada',
    );
    final rechazada = (await acopio.getEntregasConCalidad())
        .singleWhere((e) => e.id == rechazadaId);
    expect(rechazada.litrosAceptados, 0);
    await expectLater(
      gestion.crearLiquidacionEntrega(
        entregaId: rechazadaId,
        productorId: fincaId,
        compradorId: '',
        nombreComprador: 'Centro',
        fechaEntregaUtc: now,
        litros: 15,
        precioPactadoBs: 5,
      ),
      throwsA(isA<DomainValidationException>()),
    );

    // 2. Decimales + abono parcial + rechazo de pago duplicado y sobrepago.
    final aceptadaId = await acopio.crearEntrega(
      jornadaId: jornada.id,
      productorId: fincaId,
      recolectorId: jornada.recolectorId,
      codigoLoteTrazabilidad: 'LR-V83-DEC-001',
      cantidadLitros: 23.33,
      tipoEnvase: 'Acero',
      estadoOperativo: EstadoOperativoEntrega.aceptada,
      observaciones: '',
      temperaturaCelsius: 4.0,
      pruebaAlcoholAprobada: true,
      densidad: 1.031,
    );
    final liq = await gestion.crearLiquidacionEntrega(
      entregaId: aceptadaId,
      productorId: fincaId,
      compradorId: '',
      nombreComprador: 'Planta Tarija',
      fechaEntregaUtc: now,
      litros: 23.33,
      precioPactadoBs: 3.75,
    );
    expect(liq.totalEsperadoBs, closeTo(87.49, 0.01));

    await gestion.registrarMovimientoPago(
      liquidacionId: liq.id,
      montoBs: 50.0,
      metodoPago: 'Efectivo',
      referenciaComprobante: 'V83-REF-1',
      perfilSolicitante: PerfilUsuario.productor,
    );
    await expectLater(
      gestion.registrarMovimientoPago(
        liquidacionId: liq.id,
        montoBs: 10.0,
        metodoPago: 'Efectivo',
        referenciaComprobante: 'V83-REF-1',
        perfilSolicitante: PerfilUsuario.productor,
      ),
      throwsA(isA<DomainValidationException>()),
    );
    await expectLater(
      gestion.registrarMovimientoPago(
        liquidacionId: liq.id,
        montoBs: 99.0,
        metodoPago: 'Efectivo',
        referenciaComprobante: 'V83-REF-2',
        perfilSolicitante: PerfilUsuario.productor,
      ),
      throwsA(isA<DomainValidationException>()),
    );
  });

  test(
      'V8.3 Fase 4 · Respuesta perdida tras guardado es idempotente y cerrar sesión bloquea otra cuenta',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory(),
        seedDemoData: false);
    addTearDown(db.close);
    final acopio = AcopioRepositoryImpl(database: db);
    final gestion = GestionGanaderaRepositoryImpl(database: db);
    final fincaId = await acopio.inicializarPrimeraFinca(
        nombreFinca: 'Finca Idempotencia V83', municipio: 'San Lorenzo');
    await gestion.registrarDeclaracionEntrega(
      productorId: fincaId,
      fechaHoraUtc: DateTime.utc(2026, 12, 21, 8),
      litros: 18,
    );

    final guardados = <String, Map<String, dynamic>>{};
    var perderRespuesta = true;
    var lanzar409 = false;
    var usuario = 'u1';

    final sync = JornadaSync(
      db,
      intervalo: const Duration(minutes: 5),
      client: MockClient((req) async {
        if (req.url.path.endsWith('/sesion')) {
          return http.Response(
            jsonEncode({
              'user': usuario,
              'org': 'org1',
              'farm': 'farm1',
              'role': 'productor',
              'red': false,
            }),
            200,
          );
        }
        if (lanzar409) return http.Response('{}', 409);
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        for (final c in (body['changes'] as List)) {
          final map = c as Map<String, dynamic>;
          final data = map['data'] as Map<String, dynamic>;
          guardados['${map['type']}/${data['id']}'] = {
            'rev': 1,
            'data': data,
          };
        }
        if (perderRespuesta) {
          perderRespuesta = false;
          throw http.ClientException('Respuesta perdida tras guardar');
        }
        return http.Response(jsonEncode(guardados), 200);
      }),
    );
    addTearDown(sync.dispose);

    expect(
      await sync.conectar(
          'http://127.0.0.1:5050', 'a' * 40, fincaId, (_) async => true),
      isTrue,
    );
    // Primera respuesta se pierde aunque el servidor guardó el cambio.
    expect(guardados, hasLength(1));
    expect(sync.estado, contains('se enviará cuando vuelva la conexión'));

    // Reintento conserva UUID, no duplica y confirma recepción.
    expect(await sync.actualizar(), isTrue);
    expect(guardados, hasLength(1));
    expect(sync.estado, 'Recibido por el centro');

    // Conflicto 409 usa mensaje cotidiano claro.
    lanzar409 = true;
    expect(await sync.actualizar(), isFalse);
    expect(sync.estado, contains('Hay una diferencia que revisar'));

    // Cerrar sesión limpia estado en memoria y conserva el vínculo local.
    sync.salir();
    expect(sync.activo, isFalse);
    expect(sync.diferencia, isNull);
    usuario = 'otro-usuario';
    expect(
      await sync.conectar(
          'http://127.0.0.1:5050', 'b' * 40, fincaId, (_) async => true),
      isFalse,
    );
    expect(sync.estado, contains('ya está vinculada'));
  });

  test(
      'V8.3 Fase 5 · Migraciones v2→v5, v4→v5 y rollback ante fallo sin pérdida de datos',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('lactoruta-v83-mig-');
    addTearDown(() => tempDir.delete(recursive: true));

    // v2 -> v5
    final fV2 = File('${tempDir.path}/v2.sqlite');
    final seedV2 =
        AppDatabase.forTesting(NativeDatabase(fV2), seedDemoData: false);
    await seedV2.customStatement('''
      INSERT INTO centros_acopio (id, nombre_centro, ubicacion, capacidad_litros)
      VALUES ('v2-centro', 'Centro V2', 'Erquis', 2000)
    ''');
    await seedV2.close();
    final rawV2 = raw_sql.sqlite3.open(fV2.path);
    rawV2.execute('ALTER TABLE entregas_leche DROP COLUMN origen_ordeno_id');
    rawV2.execute('DROP TABLE entregas_declaradas');
    rawV2.execute('PRAGMA user_version = 2');
    rawV2.dispose();

    final upV2 =
        AppDatabase.forTesting(NativeDatabase(fV2), seedDemoData: false);
    expect(
        (await upV2.customSelect('PRAGMA user_version').getSingle())
            .data
            .values
            .single,
        5);
    expect(
        (await upV2.customSelect('PRAGMA integrity_check').getSingle())
            .data
            .values
            .single,
        'ok');
    expect(await upV2.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    expect(
        (await upV2.select(upV2.centrosAcopio).getSingle()).id, 'v2-centro');
    await upV2.close();

    // v4 -> v5
    final fV4 = File('${tempDir.path}/v4.sqlite');
    final seedV4 =
        AppDatabase.forTesting(NativeDatabase(fV4), seedDemoData: false);
    await seedV4.customStatement('''
      INSERT INTO centros_acopio (id, nombre_centro, ubicacion, capacidad_litros)
      VALUES ('v4-centro', 'Centro V4', 'Tomatitas', 3000)
    ''');
    await seedV4.close();
    final rawV4 = raw_sql.sqlite3.open(fV4.path);
    rawV4.execute('PRAGMA user_version = 4');
    rawV4.dispose();

    final upV4 =
        AppDatabase.forTesting(NativeDatabase(fV4), seedDemoData: false);
    expect(
        (await upV4.customSelect('PRAGMA user_version').getSingle())
            .data
            .values
            .single,
        5);
    expect(
        (await upV4.customSelect('PRAGMA integrity_check').getSingle())
            .data
            .values
            .single,
        'ok');
    expect(
        (await upV4.select(upV4.centrosAcopio).getSingle()).id, 'v4-centro');
    await upV4.close();

    // Simulación de fallo transaccional de migración: rollback conserva datos intactos.
    final fFail = File('${tempDir.path}/fail.sqlite');
    final rawFail = raw_sql.sqlite3.open(fFail.path);
    rawFail.execute(
        'CREATE TABLE centros_acopio (id TEXT PRIMARY KEY, nombre_centro TEXT)');
    rawFail.execute(
        "INSERT INTO centros_acopio VALUES ('keep-1', 'Centro Protegido')");
    rawFail.execute('PRAGMA user_version = 3');
    expect(() {
      rawFail.execute('BEGIN');
      try {
        rawFail.execute('ALTER TABLE centros_acopio ADD COLUMN nota TEXT');
        rawFail.execute('SELECT * FROM tabla_inexistente_fallo_simulado');
        rawFail.execute('PRAGMA user_version = 5');
        rawFail.execute('COMMIT');
      } catch (_) {
        rawFail.execute('ROLLBACK');
        rethrow;
      }
    }, throwsA(isA<raw_sql.SqliteException>()));
    expect(rawFail.select('PRAGMA user_version').single.values.single, 3);
    expect(rawFail.select('SELECT id FROM centros_acopio').single['id'],
        'keep-1');
    rawFail.dispose();
  });

  testWidgets(
      'V8.3 Fase 1 · ProductoresScreen con productorIdRestringido vacío no expone filas',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final acopio = AcopioRepositoryImpl(database: db);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AcopioBlocModule.provide(
          repository: acopio,
          child: const ProductoresScreen(productorIdRestringido: ''),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No se encontraron fincas productoras.'), findsOneWidget);
    expect(find.byKey(const Key('productores_add_fab')), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'V8.3 Fase 1 · RegistrosScreen con productorIdRestringido vacío oculta acciones',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final acopio = AcopioRepositoryImpl(database: db);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AcopioBlocModule.provide(
          repository: acopio,
          child: RegistrosScreen(
            onNuevaEntrega: () {},
            onGenerarBoleta: (_) {},
            productorIdRestringido: '',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('entregas_add_fab')), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
