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
import 'package:lactoruta_tarija/data/services/captura_campo.dart';
import 'package:lactoruta_tarija/domain/models/clima_agro_model.dart';
import 'package:lactoruta_tarija/domain/models/declaracion_entrega_model.dart';
import 'package:lactoruta_tarija/domain/models/entrega_con_calidad.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/models/estado_sincronizacion.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/domain/usecases/ganaderia/gestion_ganadera_usecases.dart';
import 'package:lactoruta_tarija/domain/usecases/lacto_ia.dart';
import 'package:lactoruta_tarija/presentation/bloc/acopio/acopio_event.dart';
import 'package:lactoruta_tarija/presentation/bloc/ganaderia/gestion_ganadera_bloc.dart';
import 'package:lactoruta_tarija/presentation/screens/acopio/productores_screen.dart';
import 'package:lactoruta_tarija/presentation/screens/productor/productor_pagos_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('es', null);
  });

  final ahora = DateTime(2026, 12, 21, 12, 0);

  test(
      'RC2 · Caso obligatorio Bs 342 -> pago Bs 100 -> Bs 242 -> pago total -> Bs 0 (sin hardcodear)',
      () async {
    final db =
        AppDatabase.forTesting(NativeDatabase.memory(), seedDemoData: false);
    addTearDown(db.close);
    final a = AcopioRepositoryImpl(database: db);
    final g = GestionGanaderaRepositoryImpl(database: db);
    final p = await a.inicializarPrimeraFinca(
        nombreFinca: 'Finca Demo 342', municipio: 'San Lorenzo');
    final j = (await db.select(db.jornadas).get()).single;
    final eid = await a.crearEntrega(
      jornadaId: j.id,
      productorId: p,
      recolectorId: j.recolectorId,
      codigoLoteTrazabilidad: 'LR-RC2-342',
      cantidadLitros: 90,
      tipoEnvase: 'Acero',
      estadoOperativo: EstadoOperativoEntrega.aceptada,
      observaciones: '',
      temperaturaCelsius: 4.0,
      pruebaAlcoholAprobada: true,
      densidad: 1.031,
    );
    final liq = await g.crearLiquidacionEntrega(
      entregaId: eid,
      productorId: p,
      compradorId: '',
      nombreComprador: 'EBA San Lorenzo',
      fechaEntregaUtc: ahora.toUtc(),
      litros: 90,
      precioPactadoBs: 3.80,
    );

    // 1. La liquidación confirmada sin pagos NO debe quedar "Pendiente de liquidación"
    expect(liq.estado, EstadoLiquidacion.liquidado);
    expect(liq.estadoEfectivo, EstadoLiquidacion.liquidado);
    expect(liq.estadoEfectivo.etiqueta, 'Liquidada · pendiente de pago');
    expect(liq.totalEsperadoBs, 342.0);
    expect(liq.saldoPendienteBs, 342.0);

    Future<RespuestaIA> preguntarSaldo() async {
      final cuentas = await g.getLiquidaciones(productorId: p);
      final resumen = ResumenFinca(
          finca: p,
          ahora: DateTime.now().add(const Duration(minutes: 1)),
          cuentas: cuentas);
      return LactoIA.interpretar('¿Cuánto me deben?', resumen);
    }

    final r342 = await preguntarSaldo();
    expect(r342.texto, 'Tienes Bs 342,00 pendientes de cobro.');
    expect(
        r342.desglose.map((f) => '${f.etiqueta}: ${f.valor}'),
        containsAll([
          'Comprador: EBA San Lorenzo',
          'Leche aceptada: 90 L',
          'Precio por litro: Bs 3,80',
          'Total liquidado: Bs 342,00',
          'Pagos registrados: Bs 0,00',
          'Saldo pendiente: Bs 342,00',
        ]));
    expect(
        r342.acciones.map((x) => x.etiqueta),
        containsAll([
          'Ver detalle',
          'Ver comprobante',
          'Consultar movimientos',
        ]));

    // 2. Registrar cobro de Bs 100 -> saldo dinámico Bs 242
    await g.registrarMovimientoPago(
      liquidacionId: liq.id,
      montoBs: 100,
      metodoPago: 'Transferencia bancaria',
      referenciaComprobante: 'RC2-100',
      perfilSolicitante: PerfilUsuario.plantaQueseria,
    );
    final r242 = await preguntarSaldo();
    expect(r242.texto, 'Tienes Bs 242,00 pendientes de cobro.');

    // 3. Registrar cobro restante de Bs 242 -> saldo 0
    await g.registrarMovimientoPago(
      liquidacionId: liq.id,
      montoBs: 242,
      metodoPago: 'Efectivo con recibo',
      referenciaComprobante: 'RC2-242',
      perfilSolicitante: PerfilUsuario.plantaQueseria,
    );
    final r0 = await preguntarSaldo();
    expect(r0.texto, 'No tienes cobros pendientes para este período.');
  });

  test(
      'RC2 · Entrega pendiente de liquidación no se trata como deuda confirmada',
      () {
    final pend = LiquidacionEntregaModel(
      id: 'l-pend',
      entregaId: 'e-pend',
      productorId: 'f1',
      productorNombre: 'F1',
      compradorId: 'c1',
      compradorNombre: 'Centro',
      fechaEntregaUtc: ahora.toUtc(),
      litros: 20,
      precioPactadoBs: 4,
      descuentosBs: 0,
      totalEsperadoBs: 80,
      estado: EstadoLiquidacion.pendienteLiquidacion,
      movimientos: const [],
    );
    final resumen = ResumenFinca(finca: 'f1', ahora: ahora, cuentas: [pend]);
    expect(resumen.saldo, 0);
    final resp = LactoIA.interpretar('¿Cuánto me deben?', resumen);
    expect(resp.texto, contains('Aún no tienes deudas confirmadas'));
    expect(resp.texto, contains('estimación por confirmar'));

    final calc = GestionGanaderaUseCases.calcularResumenProductor(
      ordenos: const [],
      gastos: const [],
      liquidaciones: [pend],
      tarifaReferenciaBs: 3.80,
      ahoraUtc: ahora.toUtc(),
    );
    expect(calc.dineroPendienteCobroBs, 0);
  });

  test(
      'RC2 · LactoIA cubre las 30 intenciones offline, errores ortográficos y contexto',
      () {
    final clima = ClimaAgroModel(
      municipio: 'San Lorenzo',
      temperaturaC: 23,
      humedadRelativa: 50,
      precipitacionMm: 0,
      vientoKmh: 8,
      maximaC: 26,
      minimaC: 11,
      probabilidadLluvia: 10,
      horaLectura: ahora,
      actualizadoUtc: ahora.toUtc(),
    );
    final r = ResumenFinca(
      finca: 'finca-a',
      ahora: ahora,
      avisosPendientes: 2,
      medicionesPorAnimal: const [(nombre: 'Luna', arete: '101', litros: 19)],
      produccion: [
        RegistroOrdenoModel(
          id: 'o1',
          productorId: 'finca-a',
          fechaUtc: DateTime(2026, 12, 21, 7).toUtc(),
          turno: TurnoOrdeno.manana,
          litros: 30,
          vacasEnOrdeno: 3,
          destino: DestinoOrdeno.porAsignar,
        ),
        RegistroOrdenoModel(
          id: 'o2',
          productorId: 'finca-a',
          fechaUtc: DateTime(2026, 12, 20, 7).toUtc(),
          turno: TurnoOrdeno.manana,
          litros: 20,
          vacasEnOrdeno: 2,
          destino: DestinoOrdeno.porAsignar,
        ),
      ],
      recepciones: [
        EntregaConCalidad(
          id: 'e1',
          jornadaId: 'j1',
          productorId: 'finca-a',
          productorNombre: 'Finca A',
          productorCodigo: 'PA',
          comunidad: 'Erquis',
          rutaNombre: 'Norte',
          centroAcopioNombre: 'Centro',
          turnoJornada: 'MAÑANA',
          recolectorId: 'r1',
          recolectorNombre: 'Rec',
          codigoLoteTrazabilidad: 'LR-65',
          fechaHoraEntrega: ahora.subtract(const Duration(hours: 2)).toUtc(),
          fechaCreacion: ahora.subtract(const Duration(hours: 2)).toUtc(),
          fechaActualizacion: ahora.toUtc(),
          cantidadLitros: 25,
          tipoEnvase: 'Acero',
          estadoOperativo: EstadoOperativoEntrega.aceptada,
          estadoSync: EstadoSincronizacion.sincronizado,
          observaciones: '',
          controlCalidad: ControlCalidadModel(
            id: 'c1',
            entregaLecheId: 'e1',
            temperaturaCelsius: 4,
            pruebaAlcoholAprobada: true,
            densidad: 1.031,
            fechaEvaluacion: ahora.toUtc(),
          ),
          litrosRechazados: 2,
        ),
      ],
      declaraciones: [
        DeclaracionEntregaModel(
          id: 'd1',
          productorId: 'finca-a',
          fechaHoraUtc: ahora.subtract(const Duration(hours: 1)).toUtc(),
          litros: 5,
          estado: EstadoDeclaracionEntrega.declarada,
          fechaCreacionUtc: ahora.toUtc(),
        ),
      ],
      cuentas: [
        LiquidacionEntregaModel(
          id: 'l1',
          entregaId: 'e1',
          productorId: 'finca-a',
          productorNombre: 'Finca A',
          compradorId: 'c1',
          compradorNombre: 'Centro Tarija',
          fechaEntregaUtc: ahora.toUtc(),
          litros: 23,
          precioPactadoBs: 5,
          descuentosBs: 0,
          totalEsperadoBs: 115,
          estado: EstadoLiquidacion.pagadoParcialmente,
          comprobanteLocal: 'COMP-65',
          movimientos: [
            MovimientoPagoModel(
              id: 'm1',
              liquidacionId: 'l1',
              fechaPagoUtc: ahora.toUtc(),
              montoBs: 50,
              metodoPago: 'Efectivo',
              referenciaComprobante: 'REC-50',
              registradoPorPerfil: PerfilUsuario.plantaQueseria,
            ),
          ],
        ),
      ],
      costos: [
        GastoGanaderoModel(
          id: 'g1',
          productorId: 'finca-a',
          fechaUtc: DateTime(2026, 12, 21, 6).toUtc(),
          categoria: CategoriaGastoGanadero.forraje,
          descripcion: 'Alimento balanceado',
          montoBs: 40,
        ),
      ],
      hato: [
        AnimalHatoModel(
          id: 'a1',
          productorId: 'finca-a',
          codigoIdentificacion: '101',
          nombre: 'Luna',
          raza: 'Holstein',
          fechaNacimientoUtc: DateTime.utc(2022, 1, 1),
          estadoProductivo: EstadoProductivoAnimal.enOrdeno,
        ),
      ],
    );

    final casos = <(String, String)>[
      ('¿Cuánto me deben?', 'Tienes Bs 65,00 pendientes de cobro.'),
      ('¿Cuánto me pagaron?', '50,00'),
      ('¿Cuál es mi saldo?', '65,00'),
      ('¿Cuánto produje hoy?', '30 L'),
      ('¿Cuánto produge ayer?', '20 L'),
      (
        '¿Cuánto produje esta semana?',
        '30 L'
      ), // 21/12/2026 es lunes; 20/12 fue domingo previo
      ('¿Cuánto produje este mes?', '50 L'),
      ('¿Cuánto entregué?', '23 L'),
      ('¿Cuánto me rechasaron?', '2 L'),
      ('¿Cuánto me aceptaron?', '23 L'),
      ('¿Cuál fue mi última entrega?', 'LR-65'),
      ('¿Cuántas bacas tengo?', '1 animal(es)'),
      ('¿Cuántos animales están registrados?', 'Luna'),
      ('¿Cuánto gasté?', '40,00'),
      ('¿Cuánto gasté en alimentación?', '40,00'),
      ('¿Qué actividades tengo pendientes?', 'Vacunar'),
      ('¿Cuándo recibí mi último pago?', 'REC-50'),
      ('¿Dónde está mi último comprobante?', 'REC-50'),
      ('¿Cómo estará el clima?', '23'),
      ('¿Qué información tengo guardada sin internet?', '18 fichas'),
      ('¿Cuánto cuesta producir un litro?', '0,80'),
      ('¿Cuál es mi producción promedio?', '25 L'),
      ('¿Qué animal produjo más?', 'Luna'),
      ('¿Qué entrega sigue pendiente?', '5 L'),
      ('¿Cómo registro un ordeño?', 'Anotar ordeño'),
      ('¿Cómo registro una entrega?', 'Registrar entrega'),
      ('¿Cómo consulto mis pagos?', 'Cobros'),
      ('¿Tengo avisos pendientes?', '2 aviso(s)'),
      ('¿Cuánto dinero ingresó este mes?', '50,00'),
      ('¿Cuál fue mi último gasto?', 'Alimento balanceado'),
    ];
    for (final (q, esperado) in casos) {
      final resp =
          LactoIA.interpretar(q, r, tareas: const ['Vacunar'], clima: clima);
      expect(resp.texto, contains(esperado), reason: 'Falló intención: $q');
    }

    // Contexto conversacional y acciones de escritura con confirmación
    final seg =
        LactoIA.interpretar('¿y ayer?', r, contextoAnterior: 'produccion');
    expect(seg.texto, contains('20 L'));
    expect(LactoIA.interpretar('Hoy ordeñé 30 litros', r).paso, PasoIA.ordeno);
    expect(LactoIA.interpretar('Registrar 15 litros esta mañana', r).detalle,
        'mañana');
    expect(
        LactoIA.interpretar('Quiero declarar una entrega de 20 litros', r)
            .cantidad,
        20);
    expect(LactoIA.interpretar('Registrar un animal', r).paso, PasoIA.animal);

    // Costo por litro sin gastos
    final sinGastos =
        ResumenFinca(finca: 'finca-a', ahora: ahora, produccion: r.ordenos);
    expect(
      LactoIA.interpretar('¿Cuánto cuesta producir un litro?', sinGastos).texto,
      contains('Todavía no tienes costos suficientes registrados'),
    );
  });

  testWidgets(
      'RC2 · Cobros y Productores muestran estado consistente y banner multi-finca',
      (t) async {
    final db =
        AppDatabase.forTesting(NativeDatabase.memory(), seedDemoData: false);
    addTearDown(db.close);
    final a = AcopioRepositoryImpl(database: db);
    final g = GestionGanaderaRepositoryImpl(database: db);
    final p1 = await a.inicializarPrimeraFinca(
        nombreFinca: 'Finca Uno', municipio: 'San Lorenzo');
    await a.crearProductorLocal(
      rutaAcopioId: (await a.getRutas()).first.id,
      nombreCompleto: 'Productor Dos',
      comunidad: 'Erquis',
      documentoIdentidad: '123456 TJ',
    );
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
      codigoLoteTrazabilidad: 'LR-W-342',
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

    await t.pumpWidget(
      RepositoryProvider.value(
        value: CapturaCampo(db),
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: acopioBloc),
            BlocProvider.value(value: ganBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ProductorPagosScreen(),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();

    expect(find.text('Bs 342.00'), findsOneWidget);
    expect(find.text('Liquidada · pendiente de pago'), findsOneWidget);
    expect(find.text('Pendiente de liquidación'), findsNothing);

    // Vista multi-finca muestra banner explícito; productor restringido no
    await t.pumpWidget(
      MultiBlocProvider(
        providers: [BlocProvider.value(value: acopioBloc)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ProductoresScreen(productorIdRestringido: null),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('Vista multi-finca autorizada'), findsOneWidget);
    expect(find.text('Productor Dos'), findsOneWidget);

    await t.pumpWidget(
      MultiBlocProvider(
        providers: [BlocProvider.value(value: acopioBloc)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: ProductoresScreen(productorIdRestringido: p1),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('Vista multi-finca autorizada'), findsNothing);
    expect(find.text('Productor Dos'), findsNothing);
  });
}
