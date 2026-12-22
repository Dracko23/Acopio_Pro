import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lactoruta_tarija/data/services/busqueda_lugar_service.dart';
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/data/services/clima_service.dart';
import 'package:lactoruta_tarija/data/services/comprobante_pdf_service.dart';
import 'package:lactoruta_tarija/data/services/noticias_agro_service.dart';
import 'package:lactoruta_tarija/data/services/territorio.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/usecases/ganaderia/ficha_campo.dart';
import 'package:lactoruta_tarija/domain/usecases/lacto_ia.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/noticias_agro_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/mapa_campo.dart';
import 'package:lactoruta_tarija/presentation/screens/tiempo_campo.dart';
import 'package:lactoruta_tarija/presentation/widgets/inicio_demoday.dart';
import 'package:lactoruta_tarija/presentation/widgets/qr_animal_widgets.dart';
import 'widget/test_app_factory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  AnimalHatoModel crearAnimal({
    required String id,
    required String finca,
    required String arete,
    required String nombre,
  }) =>
      AnimalHatoModel(
        id: id,
        productorId: finca,
        codigoIdentificacion: arete,
        nombre: nombre,
        raza: 'Holstein',
        fechaNacimientoUtc: DateTime.utc(2022, 5, 10),
        estadoProductivo: EstadoProductivoAnimal.enOrdeno,
        produccionIndividualLitros: 18.5,
      );

  group('QR de animales: formato estable, parseo y PDF', () {
    test('genera y parsea lr7/a/, lactoruta://animal/, arete y JSON', () {
      const id = 'ani-101';
      expect(CodigoQrLactoRuta.paraAnimal(id), 'lr7/a/ani-101');
      expect(CodigoQrLactoRuta.uriAnimal(id), 'lactoruta://animal/ani-101');

      expect(CodigoQrLactoRuta.parsear('lr7/a/$id'),
          (tipo: 'animal', id: id));
      expect(CodigoQrLactoRuta.parsear('lactoruta://animal/$id'),
          (tipo: 'animal', id: id));
      expect(CodigoQrLactoRuta.parsear('lactoruta://arete/SL-001'),
          (tipo: 'arete', id: 'SL-001'));
      expect(CodigoQrLactoRuta.parsear('{"tipo":"animal","id":"$id"}'),
          (tipo: 'animal', id: id));
      expect(CodigoQrLactoRuta.parsear('lr7/r/ent-5'),
          (tipo: 'recepcion', id: 'ent-5'));
      expect(CodigoQrLactoRuta.parsear('lr7/l/lot-9'),
          (tipo: 'lote', id: 'lot-9'));
      expect(CodigoQrLactoRuta.parsear('lr7/x/invalido'), isNull);
      expect(CodigoQrLactoRuta.parsear(''), isNull);
    });

    test('identificarArete aísla por finca y acepta todos los formatos QR', () {
      final vacaA = crearAnimal(
        id: 'ani-a',
        finca: 'finca-1',
        arete: 'SL-001',
        nombre: 'Estrella',
      );
      final vacaOtra = crearAnimal(
        id: 'ani-b',
        finca: 'finca-2',
        arete: 'SL-002',
        nombre: 'Canela',
      );
      final hato = [vacaA, vacaOtra];

      expect(identificarArete(hato, 'finca-1', 'lr7/a/ani-a'), vacaA);
      expect(identificarArete(hato, 'finca-1', 'lactoruta://animal/ani-a'),
          vacaA);
      expect(identificarArete(hato, 'finca-1', 'lactoruta://arete/sl-001'),
          vacaA);
      expect(
          identificarArete(hato, 'finca-1', '{"tipo":"animal","id":"ani-a"}'),
          vacaA);
      expect(identificarArete(hato, 'finca-1', 'SL-001'), vacaA);

      // Otra finca o tipo no-animal nunca coincide.
      expect(identificarArete(hato, 'finca-1', 'lr7/a/ani-b'), isNull);
      expect(identificarArete(hato, 'finca-1', 'lactoruta://animal/ani-b'),
          isNull);
      expect(identificarArete(hato, 'finca-1', 'lr7/r/ani-a'), isNull);
    });

    test('genera etiqueta PDF individual y hoja de QR del hato válidas',
        () async {
      final pdfService = ComprobantePdfService();
      final animales = [
        crearAnimal(
            id: 'a1', finca: 'f1', arete: 'SL-01', nombre: 'Estrella'),
        crearAnimal(
            id: 'a2', finca: 'f1', arete: 'SL-02', nombre: 'Paloma'),
      ];

      final etiqueta =
          await pdfService.arete(animales.first, nombreFinca: 'Finca Erquis');
      expect(etiqueta.length, greaterThan(1000));
      expect(String.fromCharCodes(etiqueta.take(5)), '%PDF-');

      final hoja = await pdfService.hojaQrHato(animales,
          nombreFinca: 'Finca Erquis');
      expect(hoja.length, greaterThan(1000));
      expect(String.fromCharCodes(hoja.take(5)), '%PDF-');
    });

    testWidgets('modal QR muestra código y escáner permite ingreso manual',
        (t) async {
      final animal = crearAnimal(
        id: 'ani-77',
        finca: 'f1',
        arete: 'TJ-77',
        nombre: 'Manchada',
      );
      String? escaneado;

      await t.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                FilledButton(
                  onPressed: () => mostrarModalQrAnimal(
                    context,
                    animal: animal,
                    nombreFinca: 'Finca Erquis',
                    hatoCompleto: [animal],
                  ),
                  child: const Text('Abrir QR'),
                ),
                FilledButton(
                  onPressed: () async {
                    escaneado = await Navigator.of(context).push<String>(
                      MaterialPageRoute<String>(
                        builder: (_) => const EscanerQrScreen(),
                      ),
                    );
                  },
                  child: const Text('Abrir Escáner'),
                ),
              ],
            ),
          ),
        ),
      ));

      await t.tap(find.text('Abrir QR'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('qr_animal_visual')), findsOneWidget);
      expect(find.text('Arete: TJ-77'), findsOneWidget);
      expect(find.text('Exportar etiqueta PDF'), findsOneWidget);
      Navigator.of(t.element(find.text('Exportar etiqueta PDF'))).pop();
      await t.pumpAndSettle();

      await t.tap(find.text('Abrir Escáner'));
      await t.pumpAndSettle();
      await t.enterText(
          find.byKey(const Key('input_qr_manual')), 'lr7/a/ani-77');
      await t.tap(find.byKey(const Key('btn_buscar_qr_manual')));
      await t.pumpAndSettle();
      expect(escaneado, 'lr7/a/ani-77');
    });
  });

  group('Resiliencia de red, clima, noticias y mapa/GPS', () {
    test('ClimaService diferencia SocketException, Timeout y HTTP no-200',
        () async {
      SharedPreferences.setMockInitialValues({});
      final sinRed = ClimaService(
        client: MockClient((_) async => throw const SocketException('offline')),
      );
      await expectLater(
        sinRed.pronostico(-21.417, -64.750),
        throwsA(isA<ClimaServiceException>().having(
          (e) => e.message,
          'message',
          contains('Sin conexión'),
        )),
      );

      final lento = ClimaService(
        client: MockClient((_) async => throw TimeoutException('timeout')),
      );
      await expectLater(
        lento.pronostico(-21.417, -64.750),
        throwsA(isA<ClimaServiceException>().having(
          (e) => e.message,
          'message',
          contains('tiempo agotado'),
        )),
      );

      final httpErr = ClimaService(
        client: MockClient((_) async => http.Response('err', 503)),
      );
      await expectLater(
        httpErr.pronostico(-21.417, -64.750),
        throwsA(isA<ClimaServiceException>().having(
          (e) => e.message,
          'message',
          contains('503'),
        )),
      );
    });

    testWidgets(
        'TiempoCampo y NoticiasAgroScreen muestran botón Reintentar carga ante error',
        (t) async {
      SharedPreferences.setMockInitialValues({});
      final db = emptyTestDatabase();
      addTearDown(db.close);

      final clima = ClimaService(
        client: MockClient((_) async => throw const SocketException('no net')),
      );
      await t.pumpWidget(RepositoryProvider<CapturaCampo>.value(
        value: CapturaCampo(db),
        child: MaterialApp(
          home: Scaffold(body: TiempoCampo(clima, 'San Lorenzo')),
        ),
      ));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('btn_reintentar_clima')), findsOneWidget);
      expect(find.text('Reintentar carga'), findsOneWidget);

      final noticias = NoticiasAgroService(
        client: MockClient((_) async => throw const SocketException('no net')),
      );
      await t.pumpWidget(MaterialApp(
        home: NoticiasAgroScreen(service: noticias, conectado: false),
      ));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('btn_reintentar_noticias')), findsOneWidget);
      await t.tap(find.byKey(const Key('btn_reintentar_noticias')));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'MapaCampo cambia zona sin crash setState-Future y permite fijar lugar manualmente',
        (t) async {
      final db = emptyTestDatabase();
      addTearDown(db.close);

      await t.pumpWidget(RepositoryProvider<CapturaCampo>.value(
        value: CapturaCampo(db),
        child: const MaterialApp(
          home: Scaffold(body: MapaCampo(finca: 'finca-1')),
        ),
      ));
      for (var i = 0;
          i < 40 && find.text('Abriendo mapa…').evaluate().isNotEmpty;
          i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump();
      }
      await t.pumpAndSettle();

      // Regresión: cambiar zona llamaba setState(() => datos = leer()) lanzando excepción.
      await t.tap(find.text('Valle Central').first);
      await t.pumpAndSettle();
      await t.tap(find.text('Sur').last);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);

      // Tocar el botón Nuevo lugar abre el formulario manual sin depender de GPS.
      final btnNuevo = find.text('Nuevo lugar');
      await t.ensureVisible(btnNuevo);
      await t.tap(btnNuevo);
      await t.pumpAndSettle();
      expect(find.text('Lugar privado'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    test('uriGoogleMaps genera geo: en Android y fallback web en Linux', () {
      final androidUri = uriGoogleMaps(
        -21.5355,
        -64.7296,
        etiqueta: 'Finca Erquis',
        esAndroid: true,
      );
      expect(androidUri.scheme, 'geo');
      expect(androidUri.toString(),
          contains('-21.535500,-64.729600?q=-21.535500,-64.729600(Finca%20Erquis)'));

      final linuxUri = uriGoogleMaps(
        -21.5355,
        -64.7296,
        etiqueta: 'Finca Erquis',
        esAndroid: false,
      );
      expect(linuxUri.scheme, 'https');
      expect(linuxUri.host, 'www.google.com');
      expect(linuxUri.queryParameters['api'], '1');
      expect(linuxUri.queryParameters['query'], '-21.535500,-64.729600');
    });

    testWidgets(
        'MapaCampo cambia entre Calles OSM, Solo límites y MBTiles sin crashear offline y ofrece Abrir en Google Maps',
        (t) async {
      final db = emptyTestDatabase();
      addTearDown(db.close);
      await Territorio(db).guardar(
        'Finca San Lorenzo',
        'Finca',
        (lat: -21.4167, lon: -64.7500),
      );

      await t.pumpWidget(RepositoryProvider<CapturaCampo>.value(
        value: CapturaCampo(db),
        child: const MaterialApp(
          home: Scaffold(body: MapaCampo(finca: 'finca-1')),
        ),
      ));
      for (var i = 0;
          i < 40 && find.text('Abriendo mapa…').evaluate().isNotEmpty;
          i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump();
      }
      await t.pumpAndSettle();

      // Verifica atribución OSM en modo Calles sin crashear aunque el HttpClient de test bloquee red.
      expect(find.byKey(const Key('capa_calles')), findsOneWidget);
      expect(find.byKey(const Key('capa_limites')), findsOneWidget);
      expect(find.byKey(const Key('capa_mbtiles')), findsOneWidget);
      expect(find.textContaining('OpenStreetMap'), findsOneWidget);
      expect(t.takeException(), isNull);

      // Cambiar a Solo límites (Sin señal)
      await t.tap(find.byKey(const Key('capa_limites')));
      await t.pumpAndSettle();
      expect(find.textContaining('GeoBolivia'), findsOneWidget);

      // Cambiar a MBTiles local
      await t.tap(find.byKey(const Key('capa_mbtiles')));
      await t.pumpAndSettle();
      expect(find.text('Abrir mapa detallado MBTiles'), findsOneWidget);

      // Abrir lugar guardado y verificar botón "Abrir en Google Maps"
      final lugar = find.text('Finca San Lorenzo');
      await t.drag(find.byType(ListView).first, const Offset(0, -400));
      await t.pumpAndSettle();
      await t.ensureVisible(lugar);
      await t.tap(lugar);
      await t.pumpAndSettle();
      expect(find.text('Abrir en Google Maps'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    test(
        'BusquedaLugarService prioriza lugares locales, integra Photon/Nominatim y soporta offline',
        () async {
      final locales = [
        (
          id: 'l1',
          nombre: 'Finca El Algarrobal',
          tipo: 'Finca',
          lat: -21.4501,
          lon: -64.7602
        ),
      ];

      final onlineMock = BusquedaLugarService(
        client: MockClient((req) async {
          if (req.url.host == 'photon.komoot.io') {
            return http.Response(
              jsonEncode({
                'features': [
                  {
                    'geometry': {
                      'coordinates': [-64.7310, -21.5339]
                    },
                    'properties': {
                      'name': 'Plaza Luis de Fuentes',
                      'city': 'Tarija',
                      'state': 'Tarija',
                      'country': 'Bolivia',
                      'osm_value': 'square',
                    }
                  }
                ]
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response('[]', 200);
        }),
      );

      final resOnline =
          await onlineMock.buscar('Plaza Luis', lugaresGuardados: locales);
      expect(resOnline.any((s) => s.titulo == 'Plaza Luis de Fuentes'), isTrue);
      expect(resOnline.firstWhere((s) => !s.esLocal).esLocal, isFalse);

      final offlineMock = BusquedaLugarService(
        client: MockClient((_) async => throw const SocketException('offline')),
      );
      final resOffline =
          await offlineMock.buscar('Algarrobal', lugaresGuardados: locales);
      expect(resOffline.length, 1);
      expect(resOffline.first.titulo, 'Finca El Algarrobal');
      expect(resOffline.first.esLocal, isTrue);

      final resTarija = await offlineMock.buscar('Erquis');
      expect(resTarija.any((s) => s.titulo == 'Erquis' && s.esLocal), isTrue);

      expect(
        BusquedaLugarService.extraerPrecisionMetros(
            '-21.5355,-64.7296 (GPS · ±18 m)'),
        18.0,
      );
      expect(BusquedaLugarService.extraerPrecisionMetros(null), 35.0);
    });

    testWidgets(
        'MapaCampo muestra ubicación automática azul, sugerencias con debounce y acciones del lugar',
        (t) async {
      final db = emptyTestDatabase();
      addTearDown(db.close);

      final mockBuscador = BusquedaLugarService(habilitarRed: false);

      await t.pumpWidget(RepositoryProvider<CapturaCampo>.value(
        value: CapturaCampo(db),
        child: MaterialApp(
          home: Scaffold(
            body: MapaCampo(
              finca: 'finca-1',
              buscadorLugares: mockBuscador,
              proveedorPermisoGps: () async => 'concedido',
              proveedorUbicacion: () async =>
                  '-21.416700,-64.750000 (GPS · ±14 m)',
            ),
          ),
        ),
      ));
      for (var i = 0;
          i < 40 && find.text('Abriendo mapa…').evaluate().isNotEmpty;
          i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump();
      }
      await t.pumpAndSettle();

      expect(find.byKey(const Key('pin_ubicacion_actual')), findsOneWidget);
      expect(find.byKey(const Key('badge_ubicacion_actual')), findsOneWidget);
      expect(find.textContaining('±14 m'), findsOneWidget);
      expect(find.byKey(const Key('capa_satelite')), findsOneWidget);

      // Escribir en el buscador y seleccionar sugerencia local "Erquis"
      await t.enterText(find.byKey(const Key('campo_busqueda_mapa')), 'Erquis');
      await t.pump(const Duration(milliseconds: 700));
      await t.pumpAndSettle();

      expect(find.byKey(const Key('lista_sugerencias_mapa')), findsOneWidget);
      await t.tap(find.descendant(
        of: find.byKey(const Key('lista_sugerencias_mapa')),
        matching: find.text('Erquis'),
      ));
      await t.pumpAndSettle();

      final tarjetaSel = find.byKey(const Key('tarjeta_lugar_seleccionado'));
      await t.drag(find.byType(ListView).first, const Offset(0, -180));
      await t.pumpAndSettle();
      expect(tarjetaSel, findsOneWidget);
      expect(find.byKey(const Key('btn_usar_lugar_seleccionado')),
          findsOneWidget);
      expect(find.byKey(const Key('btn_guardar_lugar_seleccionado')),
          findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'MapaCampo muestra banner Activar ubicación cuando falta permiso sin bloquear el mapa',
        (t) async {
      final db = emptyTestDatabase();
      addTearDown(db.close);

      await t.pumpWidget(RepositoryProvider<CapturaCampo>.value(
        value: CapturaCampo(db),
        child: MaterialApp(
          home: Scaffold(
            body: MapaCampo(
              finca: 'finca-1',
              buscadorLugares: BusquedaLugarService(habilitarRed: false),
              proveedorPermisoGps: () async => 'denegado',
              proveedorUbicacion: () async => null,
            ),
          ),
        ),
      ));
      for (var i = 0;
          i < 40 && find.text('Abriendo mapa…').evaluate().isNotEmpty;
          i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump();
      }
      await t.pumpAndSettle();

      expect(find.byKey(const Key('btn_activar_ubicacion_banner')),
          findsOneWidget);
      expect(find.text('Nuevo lugar'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });

  group('LactoIA burbuja 360x640 y respuestas de QR/Mapa sin alucinar', () {
    testWidgets(
        'LactoIAFlotante se mantiene visible y corrige coordenadas fuera de pantalla en 360x640',
        (t) async {
      SharedPreferences.setMockInitialValues({
        'lacto.ia.dx': 9999.0,
        'lacto.ia.posicionVertical': 9999.0,
        'lacto.ia.mini': false,
      });
      var toques = 0;

      await t.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));

      await t.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              const Center(child: Text('Inicio Tarija')),
              LactoIAFlotante(() => toques++),
            ],
          ),
        ),
      ));
      await t.pumpAndSettle();

      final burbuja = find.byKey(const Key('lacto_ia_floating_bubble'));
      expect(burbuja, findsOneWidget);
      final rect = t.getRect(burbuja);
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(360));
      expect(rect.bottom, lessThanOrEqualTo(640));

      await t.tap(burbuja);
      await t.pumpAndSettle();
      expect(toques, 1);
      expect(t.takeException(), isNull);
    });

    test('LactoIA responde ayuda de QR y Mapa sin inventar registros vacíos',
        () {
      final vacia = ResumenFinca(
        finca: 'finca-1',
        ahora: DateTime.utc(2026, 12, 22, 12),
      );
      final rQr = LactoIA.interpretar('¿Cómo genero un código QR?', vacia);
      expect(rQr.paso, PasoIA.animal);
      expect(rQr.texto, contains('Todavía no registraste animales'));
      expect(rQr.texto, contains('PDF'));

      final rMapa =
          LactoIA.interpretar('¿Cómo veo mi ubicación en el mapa?', vacia);
      expect(rMapa.paso, PasoIA.mapa);
      expect(rMapa.texto, contains('Google Maps'));
      expect(rMapa.texto, contains('GeoBolivia'));
    });
  });
}
