import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lactoruta_tarija/data/services/clima_service.dart';
import 'package:lactoruta_tarija/data/services/noticias_agro_service.dart';
import 'dart:ui' as ui;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db =
      AppDatabase.forTesting(NativeDatabase.memory(), seedDemoData: false);
  final id = await AcopioRepositoryImpl(database: db).inicializarPrimeraFinca(
      nombreFinca: 'Finca de laboratorio', municipio: 'San Lorenzo');
  // Laboratorio aislado, nunca escribe las preferencias del usuario.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    'lactoruta.setup.complete.v1': true,
    'lactoruta.setup.finca.v1': 'Finca de laboratorio',
    'lactoruta.setup.municipio.v1': 'San Lorenzo',
    'lactoruta.setup.productor.v1': id
  });
  final g = GestionGanaderaRepositoryImpl(database: db);
  for (final (i, n) in [30, 28, 18, 24, 31, 32, 26].indexed) {
    final o = await g.registrarOrdeno(
        productorId: id,
        fechaUtc: DateTime.now().toUtc().subtract(Duration(days: i)),
        turno: TurnoOrdeno.manana,
        litros: n.toDouble(),
        vacasEnOrdeno: 0,
        destino: DestinoOrdeno.porAsignar);
    if (i == 0) {
      await g.registrarDeclaracionEntrega(
          productorId: id,
          fechaHoraUtc: DateTime.now().toUtc(),
          litros: 25,
          origenOrdenoId: o.id);
    }
  }
  final key = GlobalKey();
  final sinRed = MockClient((_) async => http.Response('', 503));
  runApp(RepaintBoundary(
      key: key,
      child: LactoRutaApp(
          database: db,
          climaService: ClimaService(client: sinRed),
          noticiasService: NoticiasAgroService(client: sinRed))));
  final dir = Platform.environment['LACTO_CAPTURA'];
  if (dir != null) {
    await Future<void>.delayed(const Duration(seconds: 3));
    await WidgetsBinding.instance.endOfFrame;
    final image =
        await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File(dir.replaceFirst("antes.png", "despues.png"))
        .writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  }
}
