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
import 'package:lactoruta_tarija/data/local/database_seeder.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/cuaderno_repository.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/presentation/bloc/cuaderno_cubit.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/entrega_form_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/productores_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/productor/productor_ordeno_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/productor/productor_pagos_screen.dart';
import 'package:lactoruta_tarija/presentation/widgets/estado_badge.dart';

import '../test/widget/test_app_factory.dart';

void main() {
  testWidgets('V8.2 · Capturas visuales verificadas en laboratorio',
      (tester) async {
    final dir = Platform.environment['LAB_IMAGENES'];
    setTestViewport(tester, const Size(360, 800));
    addTearDown(tester.view.reset);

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

    // 1. ProductoresScreen restringido a Productor A (datos sembrados sintéticos)
    final dbSeeded = AppDatabase.forTesting(NativeDatabase.memory());
    final acopioSeeded = AcopioRepositoryImpl(database: dbSeeded);
    final prodA = (await acopioSeeded.getProductores())
        .firstWhere((p) => p.id == DatabaseSeeder.prodJuanCarlosId);

    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: AcopioBlocModule.provide(
            repository: acopioSeeded,
            child: ProductoresScreen(productorIdRestringido: prodA.id),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await captura('productores_aislado');

    // 2. Ordeño vacío (finca real vacía)
    final dbVacia = AppDatabase.forTesting(NativeDatabase.memory(),
        seedDemoData: false);
    final acopio = AcopioRepositoryImpl(database: dbVacia);
    final gestion = GestionGanaderaRepositoryImpl(database: dbVacia);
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
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider(
            create: (_) => CuadernoCubit(CuadernoRepository(dbVacia)),
            child: GestionGanaderaModule.provide(
              repository: gestion,
              child: const ProductorOrdenoScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await captura('ordeno_vacio');

    // 3. Por cobrar con ciclo completo: 30 -> 25 -> 23/2 -> Bs 115 -> Bs 50 -> Bs 65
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
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: RepositoryProvider.value(
            value: CapturaCampo(dbVacia),
            child: AcopioBlocModule.provide(
              repository: acopio,
              child: GestionGanaderaModule.provide(
                repository: gestion,
                child: const ProductorPagosScreen(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await captura('por_cobrar');

    // 4. Formulario de recepción en 360px, modo oscuro, texto 1.3x y teclado simulado
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.3),
              viewInsets: EdgeInsets.only(bottom: 240),
            ),
            child: RepositoryProvider.value(
              value: CapturaCampo(dbSeeded),
              child: AcopioBlocModule.provide(
                repository: acopioSeeded,
                child: GestionGanaderaModule.provide(
                  repository: GestionGanaderaRepositoryImpl(database: dbSeeded),
                  child: const EntregaFormScreen(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('form_guardar_btn')));
    await tester.pumpAndSettle();
    await captura('entrega_form_360_oscuro_teclado');

    // 5. Comparativa de badges (claro y oscuro)
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Estados V8.2 (claro)',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        EstadoBadge.sync(etiqueta: 'PENDIENTE'),
                        EstadoBadge.sync(etiqueta: 'SINCRONIZADO'),
                        EstadoBadge.operativo(EstadoOperativoEntrega.aceptada),
                        EstadoBadge.operativo(EstadoOperativoEntrega.rechazada),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Theme(
                      data: AppTheme.darkTheme,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.darkTheme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Estados V8.2 (oscuro)',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                EstadoBadge.sync(etiqueta: 'PENDIENTE'),
                                EstadoBadge.sync(etiqueta: 'SINCRONIZADO'),
                                EstadoBadge.operativo(
                                    EstadoOperativoEntrega.aceptada),
                                EstadoBadge.operativo(
                                    EstadoOperativoEntrega.rechazada),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await captura('badges_v82');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await dbSeeded.close();
    await dbVacia.close();
  });
}
