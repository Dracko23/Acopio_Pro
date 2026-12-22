import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/bitacora_v9.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/domain/usecases/lacto_ia.dart';
import 'package:lactoruta_tarija/presentation/screens/avisos_v9.dart';
import 'package:lactoruta_tarija/presentation/screens/lacto_ia_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/panel_v9.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/widget/test_app_factory.dart';

void main() {
  testWidgets('V9.0 · Capturas después y matriz responsiva 7 tamaños',
      (t) async {
    final dir = Platform.environment['LAB_IMAGENES'];
    if (dir != null) {
      await t.runAsync(() async {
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
      expect(t.takeException(), isNull, reason: nombre);
      if (dir == null) {
        return;
      }
      await t.runAsync(() async {
        final img = await (key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage();
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('$dir/$nombre.png').writeAsBytes(data!.buffer.asUint8List());
        img.dispose();
      });
    }

    final db =
        AppDatabase.forTesting(NativeDatabase.memory(), seedDemoData: false);
    final acopio = AcopioRepositoryImpl(database: db);
    final gestion = GestionGanaderaRepositoryImpl(database: db);
    final fincaId = await acopio.inicializarPrimeraFinca(
        nombreFinca: 'Finca Erquis', municipio: 'San Lorenzo');
    await gestion.guardarConfiguracionPerfil(
      perfil: PerfilUsuario.productor,
      modo: ModoOperacion.real,
      productorActivoId: fincaId,
    );
    final now = DateTime.now().toUtc();
    final o = await gestion.registrarOrdeno(
      productorId: fincaId,
      fechaUtc: now,
      turno: TurnoOrdeno.manana,
      litros: 30,
      vacasEnOrdeno: 3,
      destino: DestinoOrdeno.porAsignar,
    );
    final d = await gestion.registrarDeclaracionEntrega(
      productorId: fincaId,
      fechaHoraUtc: now,
      litros: 25,
      origenOrdenoId: o.id,
      compradorNombre: 'Centro Valle',
      precioPactadoBs: 5,
    );
    final j = (await db.select(db.jornadas).get()).single;
    final eId = await acopio.crearEntrega(
      jornadaId: j.id,
      productorId: fincaId,
      recolectorId: j.recolectorId,
      codigoLoteTrazabilidad: 'LR-V90-001',
      cantidadLitros: 25,
      tipoEnvase: 'Acero',
      estadoOperativo: EstadoOperativoEntrega.aceptada,
      observaciones: '',
      temperaturaCelsius: 4,
      pruebaAlcoholAprobada: true,
      densidad: 1.031,
      declaracionId: d.id,
      litrosRechazados: 2,
      motivoRechazo: 'Derrame parcial en recepción',
    );
    final liq = await gestion.crearLiquidacionEntrega(
      entregaId: eId,
      productorId: fincaId,
      compradorId: '',
      nombreComprador: 'Centro Valle',
      fechaEntregaUtc: now,
      litros: 23,
      precioPactadoBs: 5,
    );
    await gestion.registrarMovimientoPago(
      liquidacionId: liq.id,
      montoBs: 50,
      metodoPago: 'Efectivo',
      referenciaComprobante: 'V90-COMP-50',
      perfilSolicitante: PerfilUsuario.productor,
    );
    await gestion.registrarGasto(
      productorId: fincaId,
      fechaUtc: now,
      categoria: CategoriaGastoGanadero.forraje,
      descripcion: 'Alfalfa local',
      montoBs: 40,
    );

    final resumen = ResumenFinca(
      finca: fincaId,
      ahora: DateTime.now(),
      produccion: await gestion.getRegistrosOrdeno(),
      recepciones: await acopio.getEntregasConCalidad(),
      declaraciones: await gestion.getDeclaracionesEntrega(),
      cuentas: await gestion.getLiquidaciones(),
      costos: await gestion.getGastos(),
      hato: await gestion.getAnimales(),
    );

    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      ...testSharedPreferences,
      'lactoruta.setup.finca.v1': 'Finca Erquis',
      'lactoruta.setup.productor.v1': fincaId,
    });

    // 1. Matriz de 7 tamaños sobre Hoy (app real V9.0)
    for (final size in const [
      Size(320, 640),
      Size(360, 800),
      Size(390, 844),
      Size(412, 915),
      Size(768, 1024),
      Size(1366, 768),
      Size(1440, 900),
    ]) {
      setTestViewport(t, size);
      await t
          .pumpWidget(RepaintBoundary(key: key, child: testLactoRutaApp(db)));
      await t.pumpAndSettle();
      if (size == const Size(320, 640)) {
        await captura('hoy_320_640');
      } else if (size == const Size(360, 800)) {
        await captura('hoy');
      } else if (size == const Size(1440, 900)) {
        await captura('hoy_1440_panel');
      } else {
        expect(t.takeException(), isNull, reason: 'Hoy $size');
      }
    }

    // 2. Hoy oscuro en 360x800
    setTestViewport(t, const Size(360, 800));
    final libro = BitacoraV9(db, fincaId);
    await libro.anotar((
      pregunta: '¿Cuánto produje hoy?',
      respuesta: LactoIA.interpretar('¿Cuánto produje hoy?', resumen).texto,
      hora: DateTime.now(),
    ));
    await libro.evaluar(
        ReglaCampo.jornada(resumen, revisarClima: true), DateTime.now());

    // 3. LactoIAScreen
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: LactoIAScreen(
            libro: libro,
            consultar: (q, _) => LactoIA.interpretar(q, resumen),
            vigente: () => true,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await captura('lacto_ia');

    // 4. PanelV9 (Indicadores)
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: PanelV9(resumen),
        ),
      ),
    );
    await t.pumpAndSettle();
    await captura('panel_indicadores');

    // 5. PanelV9 oscuro
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: PanelV9(resumen),
        ),
      ),
    );
    await t.pumpAndSettle();
    await captura('panel_indicadores_oscuro');

    // 6. CentroAvisos
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: CentroAvisos(libro),
        ),
      ),
    );
    await t.pumpAndSettle();
    await captura('avisos_v9');

    // 7. SimuladorCampo ("Quiero comenzar")
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: SimuladorCampo(ambito: fincaId),
        ),
      ),
    );
    await t.pumpAndSettle();
    await captura('simulador');

    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
    await db.close();
  });
}
