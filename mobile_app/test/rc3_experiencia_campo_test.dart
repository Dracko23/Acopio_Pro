import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lactoruta_tarija/core/di/acopio_bloc_module.dart';
import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/presentation/bloc/acopio/acopio_event.dart';
import 'package:lactoruta_tarija/presentation/bloc/ganaderia/gestion_ganadera_bloc.dart';
import 'package:lactoruta_tarija/presentation/screens/productor/productor_pagos_screen.dart';
import 'package:lactoruta_tarija/presentation/widgets/inicio_demoday.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('RC3 · Cobros distingue Por confirmar Bs 342.00 vs Bs 0.00 confirmado',
      (t) async {
    await initializeDateFormatting('es', null);
    final db = AppDatabase.forTesting(NativeDatabase.memory(), seedDemoData: false);
    addTearDown(db.close);
    final a = AcopioRepositoryImpl(database: db);
    final g = GestionGanaderaRepositoryImpl(database: db);
    final p1 = await a.inicializarPrimeraFinca(
        nombreFinca: 'Finca RC3', municipio: 'San Lorenzo');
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
      codigoLoteTrazabilidad: 'LR-RC3-PEND',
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
      estadoInicial: EstadoLiquidacion.pendienteLiquidacion,
    );
    final ab = AcopioBlocModule.createBloc(a)..add(const CargarAcopioEvent());
    final gb = GestionGanaderaBloc(repository: g)
      ..add(const CargarGestionGanaderaEvent());
    addTearDown(ab.close);
    addTearDown(gb.close);

    await t.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: ab),
          BlocProvider.value(value: gb),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const ProductorPagosScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();

    expect(find.text('Bs 0.00'), findsOneWidget);
    expect(find.textContaining('Por confirmar: Bs 342.00'), findsOneWidget);
    expect(find.text('Anotar pago'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('RC3 · LactoIAFlotante se pulsa, arrastra y minimiza sin desbordes',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    var abierto = 0;
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Stack(children: [
            const SizedBox.expand(),
            LactoIAFlotante(() => abierto++),
          ]),
        ),
      ),
    );
    await t.pumpAndSettle();
    final b = find.byKey(const Key('lacto_ia_floating_bubble'));
    expect(b, findsOneWidget);
    await t.tap(b);
    expect(abierto, 1);
    await t.drag(b, const Offset(-60, -80));
    await t.pumpAndSettle();
    await t.longPress(b);
    await t.pumpAndSettle();
    expect(t.getSize(b).width, 44);
    expect(t.takeException(), isNull);
  });
}
