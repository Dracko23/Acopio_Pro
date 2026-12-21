import 'dart:io';

import 'package:drift/drift.dart' show Variable;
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
import 'package:lactoruta_tarija/data/local/database_seeder.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/cuaderno_repository.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/data/services/jornada_sync.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/presentation/bloc/cuaderno_cubit.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/productores_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/productor/productor_ordeno_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/productor/productor_pagos_screen.dart';
import 'package:lactoruta_tarija/presentation/widgets/estado_badge.dart';
import 'package:sqlite3/sqlite3.dart' as raw_sql;

void main() {
  test(
      'V8.2 · Estado sanitario nunca afirma "Libre de mastitis" sin evaluación CMT fechada',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final acopio = AcopioRepositoryImpl(database: db);
    final gestion = GestionGanaderaRepositoryImpl(database: db);

    // Simular registro heredado con texto antiguo sin evento CMT real en María Elena.
    await db.customUpdate(
      "UPDATE hatos_fincas SET estado_sanitario = 'Sano · Libre de Mastitis' WHERE productor_id = ?",
      variables: [Variable.withString(DatabaseSeeder.prodMariaElenaId)],
    );

    final sinEvidencia = (await acopio.getProductores())
        .firstWhere((p) => p.id == DatabaseSeeder.prodMariaElenaId);
    expect(sinEvidencia.estadoSanitarioHato, 'Sin evaluación registrada');

    // Registrar un animal y un control CMT real con fecha para María Elena.
    final animal = await gestion.registrarAnimal(
      productorId: DatabaseSeeder.prodMariaElenaId,
      codigoIdentificacion: 'CMT-01',
      nombre: 'Paloma',
      raza: 'Holstein',
      fechaNacimientoUtc: DateTime.utc(2022, 5, 1),
      estadoProductivo: EstadoProductivoAnimal.enOrdeno,
    );
    await gestion.registrarEventoSanitario(
      animalId: animal.id,
      productorId: DatabaseSeeder.prodMariaElenaId,
      tipo: TipoEventoSanitario.mastitisCmt,
      fechaUtc: DateTime.utc(2026, 12, 18, 12),
      descripcion: 'Control CMT 4 cuartos negativo',
      realizado: true,
    );

    final conEvidencia = (await acopio.getProductores())
        .firstWhere((p) => p.id == DatabaseSeeder.prodMariaElenaId);
    expect(conEvidencia.estadoSanitarioHato,
        startsWith('Control CMT registrado · 18/12/2026'));
  });

  testWidgets(
      'V8.2 · ProductoresScreen restringido a Productor A oculta saldos y búsqueda de Productor B',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final acopio = AcopioRepositoryImpl(database: db);
    final productores = await acopio.getProductores();
    final prodA =
        productores.firstWhere((p) => p.id == DatabaseSeeder.prodJuanCarlosId);
    final prodB =
        productores.firstWhere((p) => p.id != DatabaseSeeder.prodJuanCarlosId);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AcopioBlocModule.provide(
          repository: acopio,
          child: ProductoresScreen(productorIdRestringido: prodA.id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(prodA.nombreCompleto), findsOneWidget);
    expect(find.text(prodB.nombreCompleto), findsNothing);
    expect(find.byKey(const Key('productores_add_fab')), findsNothing);
    expect(find.text('Solo datos autorizados de tu finca'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('productores_search_field')),
      prodB.nombreCompleto,
    );
    await tester.pumpAndSettle();
    // El único widget con ese texto es el propio TextField; no aparece ninguna tarjeta.
    expect(
      find.descendant(
        of: find.byType(ListView),
        matching: find.text(prodB.nombreCompleto),
      ),
      findsNothing,
    );
    expect(find.text('No se encontraron fincas productoras.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'V8.2 · Ordeño vacío incluye botón "Registrar ordeño" y Por cobrar muestra período/origen/desglose',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory(),
        seedDemoData: false);
    addTearDown(db.close);
    final acopio = AcopioRepositoryImpl(database: db);
    final gestion = GestionGanaderaRepositoryImpl(database: db);
    final fincaId = await acopio.inicializarPrimeraFinca(
      nombreFinca: 'Finca Sintética V82',
      municipio: 'San Lorenzo',
    );
    await gestion.guardarConfiguracionPerfil(
      perfil: PerfilUsuario.productor,
      modo: ModoOperacion.real,
      productorActivoId: fincaId,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider(
          create: (_) => CuadernoCubit(CuadernoRepository(db)),
          child: GestionGanaderaModule.provide(
            repository: gestion,
            child: const ProductorOrdenoScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_ordeno_vacio_registrar')), findsOneWidget);
    expect(find.text('Registrar ordeño'), findsOneWidget);

    // Flujo real completo: 30 L ordeñados -> 25 declarados -> 23 aceptados / 2 rechazados -> Bs 115 -> pago Bs 50 -> saldo Bs 65
    final jornada = (await acopio.getJornadas()).first;
    final ordeno = await gestion.registrarOrdeno(
      productorId: fincaId,
      fechaUtc: DateTime.utc(2026, 12, 20, 6),
      turno: TurnoOrdeno.manana,
      litros: 30,
      vacasEnOrdeno: 3,
      destino: DestinoOrdeno.porAsignar,
    );
    final declaracion = await gestion.registrarDeclaracionEntrega(
      productorId: fincaId,
      origenOrdenoId: ordeno.id,
      fechaHoraUtc: DateTime.utc(2026, 12, 20, 7),
      litros: 25,
      compradorNombre: 'PIL Tarija',
      precioPactadoBs: 5.0,
    );
    final recepcionId = await acopio.crearEntrega(
      jornadaId: jornada.id,
      productorId: fincaId,
      recolectorId: jornada.recolectorId,
      codigoLoteTrazabilidad: 'LR-V82-20261220-001',
      cantidadLitros: 25,
      tipoEnvase: 'Acero',
      estadoOperativo: EstadoOperativoEntrega.aceptada,
      observaciones: '',
      temperaturaCelsius: 4.0,
      pruebaAlcoholAprobada: true,
      densidad: 1.031,
      declaracionId: declaracion.id,
      litrosRechazados: 2,
      motivoRechazo: 'Derrame parcial en recepción',
    );
    final liq = await gestion.crearLiquidacionEntrega(
      entregaId: recepcionId,
      productorId: fincaId,
      compradorId: '',
      nombreComprador: 'PIL Tarija',
      fechaEntregaUtc: DateTime.utc(2026, 12, 20, 12),
      litros: 23,
      precioPactadoBs: 5.0,
    );
    await gestion.registrarMovimientoPago(
      liquidacionId: liq.id,
      montoBs: 50,
      metodoPago: 'Efectivo',
      referenciaComprobante: 'REC-V82-50',
      perfilSolicitante: PerfilUsuario.productor,
    );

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

    expect(find.text('Bs 65.00'), findsOneWidget);
    expect(find.textContaining('Período:'), findsOneWidget);
    expect(find.textContaining('excluye declaraciones pendientes'),
        findsOneWidget);
    expect(find.text('Liquidado: Bs 115.00'), findsOneWidget);
    expect(find.text('Cobrado: Bs 50.00'), findsOneWidget);

    // Badges diferenciados y color esmeralda para Aceptada
    final badgeSyncOk = EstadoBadge.sync(etiqueta: 'SINCRONIZADO');
    final badgeSyncPend = EstadoBadge.sync(etiqueta: 'PENDIENTE');
    final badgeAceptada = EstadoBadge.operativo(EstadoOperativoEntrega.aceptada);
    expect(badgeSyncOk.texto, 'Recibido por el centro');
    expect(badgeSyncPend.texto, 'Guardado en el teléfono');
    expect(badgeAceptada.colorTexto, LactoColors.verdeFuncional);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  test('V8.2 · JornadaSync aplica espera progresiva y reinicia tras éxito',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory(),
        seedDemoData: false);
    addTearDown(db.close);
    var fallar = true;
    final sync = JornadaSync(
      db,
      intervalo: const Duration(seconds: 10),
      client: MockClient((req) async {
        if (req.url.path.endsWith('/sesion')) {
          return http.Response(
            '{"user":"u1","org":"org1","farm":"f1","role":"productor","red":false}',
            200,
          );
        }
        if (fallar) throw http.ClientException('API caída');
        return http.Response('{}', 200);
      }),
    );
    addTearDown(sync.dispose);

    final conectado = await sync.conectar(
      'http://127.0.0.1:5050',
      'a' * 40,
      'prod-1',
      (_) async => true,
    );
    expect(conectado, isTrue);
    expect(sync.fallosConsecutivos, 1);
    expect(sync.calcularEsperaReintento(), const Duration(seconds: 10));

    await sync.actualizar();
    expect(sync.fallosConsecutivos, 2);
    expect(sync.calcularEsperaReintento(), const Duration(seconds: 20));

    await sync.actualizar();
    expect(sync.fallosConsecutivos, 3);
    expect(sync.calcularEsperaReintento(), const Duration(seconds: 40));

    // Recuperación real del servidor -> vuelve a 0 y espera base.
    fallar = false;
    final ok = await sync.actualizar();
    expect(ok, isTrue);
    expect(sync.fallosConsecutivos, 0);
    expect(sync.calcularEsperaReintento(), const Duration(seconds: 10));
  });

  test(
      'V8.2 · Apertura repetida, integrity_check y foreign_key_check v5 en disco temporal',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('lactoruta-v82-mig-');
    addTearDown(() => tempDir.delete(recursive: true));
    final dbFile = File('${tempDir.path}/lab.sqlite');

    var db = AppDatabase.forTesting(NativeDatabase(dbFile), seedDemoData: false);
    final acopio = AcopioRepositoryImpl(database: db);
    await acopio.inicializarPrimeraFinca(
      nombreFinca: 'Finca Migración Lab',
      municipio: 'Cercado',
    );
    await db.close();

    db = AppDatabase.forTesting(NativeDatabase(dbFile), seedDemoData: false);
    addTearDown(db.close);
    final ver = (await db.customSelect('PRAGMA user_version').getSingle())
        .data
        .values
        .single;
    final integrity =
        (await db.customSelect('PRAGMA integrity_check').getSingle())
            .data
            .values
            .single;
    final fkIssues = await db.customSelect('PRAGMA foreign_key_check').get();
    final raw =
        raw_sql.sqlite3.open(dbFile.path, mode: raw_sql.OpenMode.readOnly);
    final defaultSalud = raw
        .select('SELECT estado_sanitario FROM hatos_fincas LIMIT 1')
        .single['estado_sanitario'];
    raw.dispose();

    expect(ver, 5);
    expect(integrity, 'ok');
    expect(fkIssues, isEmpty);
    expect(defaultSalud, 'Sin evaluación registrada');
  });
}
