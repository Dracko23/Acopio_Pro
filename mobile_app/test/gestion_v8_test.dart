import 'dart:convert';
import 'dart:io';
import 'package:lactoruta_tarija/data/repositories/red_campo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/borradores.dart';
import 'package:lactoruta_tarija/data/repositories/equipo_campo.dart';
import 'package:lactoruta_tarija/data/services/clima_service.dart';
import 'package:lactoruta_tarija/data/services/jornada_sync.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/usecases/domain_validation_exception.dart';
import 'widget/test_app_factory.dart';

void main() {
  test('Video local por bloques y recepción desde otra finca conservan bytes',
      () async {
    bool cerrada = false;
    final db = emptyTestDatabase();
    addTearDown(() async {
      if (!cerrada) await db.close();
    });
    final dir = await Directory.systemTemp.createTemp('video-');
    addTearDown(() => dir.delete(recursive: true));
    final original = File('${dir.path}/video'),
        copia = File('${dir.path}/copia');
    final bytes = List.generate(179997, (i) => i % 256);
    await original.writeAsBytes(bytes);
    final r = RedCampo(db);
    final id = await r.crear(
        texto: 'Cosecha de maíz',
        tema: 'Experiencia',
        alias: 'Ana',
        municipio: 'San Lorenzo',
        comunidad: 'Erquis',
        departamento: 'Tarija',
        org: 'sur',
        video: original,
        formato: 'video');
    expect((await r.leer()).single.datos['tam'], bytes.length);
    expect(await r.archivo(id), isNull);
    await r.reproducible(id, copia);
    expect(await copia.readAsBytes(), bytes);
    Map<String, dynamic>? evento;
    await r.intercambiar('sur', (e) async {
      evento ??= e['evento'];
      return {'eventos': []};
    });
    expect(evento!['media'], base64Encode(bytes));
    await db.close();
    cerrada = true;
    final otro = emptyTestDatabase();
    addTearDown(otro.close);
    final s = RedCampo(otro);
    await s.intercambiar(
        'sur',
        (e) async => {
              'eventos': [
                if (e['cursor'] == 0)
                  {'numero': 1, 'valor': evento, 'mio': false}
              ]
            });
    await s.reproducible(id, copia);
    expect(await copia.readAsBytes(), bytes);
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  test('Directorio por finca, duplicados, cambios y recuperación de archivados',
      () async {
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final p = await AcopioRepositoryImpl(database: db).inicializarPrimeraFinca(
        nombreFinca: 'El Valle', municipio: 'San Lorenzo');
    final r = EquipoCampo(db, p), otra = EquipoCampo(db, 'otra');
    final clave = r.clave('Proveedor', null);
    await Borradores(db).guardar(clave, {'nombre': 'Prueba'});
    Future<void> alta(String n) => r.guardar(
        tipo: 'Proveedor', nombre: n, detalle: 'Semillas', telefono: '');
    await alta('La Unión');
    expect(await Borradores(db).leer(clave), isEmpty);
    await expectLater(alta('  la  unión'), throwsFormatException);
    final id = (await r.leer()).single.id;
    await expectLater(otra.activar(id, false), throwsFormatException);
    await r.activar(id, false);
    expect((await r.leer()).single.activo, isFalse);
    await r.activar(id, true);
    await r.guardar(
        id: id,
        tipo: 'Proveedor',
        nombre: 'Unión',
        detalle: 'Forraje',
        telefono: '');
    expect((await r.leer()).single.detalle, 'Forraje');
    expect(await otra.leer(), isEmpty);
  });
  test(
      'El nacimiento exacto se conserva, sin duplicar aretes ni asignar leche a machos',
      () async {
    final db = emptyTestDatabase();
    addTearDown(db.close);
    final p = await AcopioRepositoryImpl(database: db).inicializarPrimeraFinca(
        nombreFinca: 'La Finca', municipio: 'San Lorenzo');
    final g = GestionGanaderaRepositoryImpl(database: db);
    final fecha = DateTime(2024, 3, 14).toUtc();
    Future<AnimalHatoModel> registrar(String codigo, {double? litros}) =>
        g.registrarAnimal(
            productorId: p,
            codigoIdentificacion: codigo,
            nombre: 'Chico',
            raza: 'Criollo',
            fechaNacimientoUtc: fecha,
            nacimientoExacto: true,
            sexo: 'Macho',
            estadoProductivo: EstadoProductivoAnimal.macho,
            produccionIndividualLitros: litros);
    await registrar('B1');
    await expectLater(
        registrar('b1'), throwsA(isA<DomainValidationException>()));
    await expectLater(
        registrar('B2', litros: 3), throwsA(isA<DomainValidationException>()));
    final animal = (await g.getAnimales(productorId: p)).single;
    expect(animal.sexo, 'Macho');
    expect(animal.nacimientoExacto, isTrue);
    expect(animal.fechaNacimientoUtc, fecha);
  });
  test(
      'El ahorro persiste y el historial de consultas no contiene lugares privados',
      () async {
    SharedPreferences.setMockInitialValues({});
    expect(await JornadaSync.ahorro(), isFalse);
    await JornadaSync.ahorrar(true);
    expect(await JornadaSync.ahorro(), isTrue);
    final c = ClimaService(
        client: MockClient((r) async => http.Response(
            jsonEncode({
              'current': {'time': '2026-12-17T08:00', 'temperature_2m': 12},
              'hourly': {'time': []},
              'daily': {'time': []}
            }),
            200)));
    await c.pronostico(-21.52, -64.62, lugar: 'Casa privada');
    final lista = await c.historial();
    expect(lista.single, contains('12 °C'));
    expect(lista.single, isNot(contains('privada')));
    expect(lista.single, isNot(contains('-21')));
  });
}
