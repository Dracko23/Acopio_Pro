import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/local/database_seeder.dart';
import 'package:lactoruta_tarija/data/local/v3_demo_seeder.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/domain/usecases/aprende/simulador_ganadero_usecase.dart';
import 'package:lactoruta_tarija/domain/usecases/domain_validation_exception.dart';
import 'package:lactoruta_tarija/domain/usecases/ganaderia/gestion_ganadera_usecases.dart';

void main() {
  group(
      'Perfil 1 (Productor): Ordeño, Gastos, Costo Bs/L y Liquidaciones Auditables',
      () {
    test(
        'Calcula costo real Bs/L, protege tarifa histórica y exige movimiento de pago para cerrar liquidación',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await DatabaseSeeder.seedIfNeeded(db);

      final repo = GestionGanaderaRepositoryImpl(database: db);
      await repo.activarModoRealLimpio();

      final prodId = DatabaseSeeder.prodJuanCarlosId;
      final ahora = DateTime.now().toUtc();

      // 1) Registrar ordeños mañana y tarde
      await repo.registrarOrdeno(
        productorId: prodId,
        fechaUtc: ahora,
        turno: TurnoOrdeno.manana,
        litros: 80.0,
        vacasEnOrdeno: 10,
        destino: DestinoOrdeno.entregaPlanta,
      );
      await repo.registrarOrdeno(
        productorId: prodId,
        fechaUtc: ahora,
        turno: TurnoOrdeno.tarde,
        litros: 20.0,
        vacasEnOrdeno: 10,
        destino: DestinoOrdeno.queseriaPropia,
      );

      // 2) Registrar gastos ganaderos (Bs 420 / 100 L = Bs 4.20/L real)
      await repo.registrarGasto(
        productorId: prodId,
        fechaUtc: ahora,
        categoria: CategoriaGastoGanadero.alimentoBalanceado,
        descripcion: 'Balanceado lechero',
        montoBs: 300.0,
      );
      await repo.registrarGasto(
        productorId: prodId,
        fechaUtc: ahora,
        categoria: CategoriaGastoGanadero.forraje,
        descripcion: 'Alfalfa verde',
        montoBs: 120.0,
      );

      // 3) Crear entrega comercial a EBA con precio pactado Bs 3.80/L
      final liq = await repo.crearLiquidacionEntrega(
        entregaId: await AcopioRepositoryImpl(database: db).crearEntrega(
            jornadaId: DatabaseSeeder.jornadaHoyId,
            productorId: prodId,
            recolectorId: DatabaseSeeder.recCarlosId,
            codigoLoteTrazabilidad: 'ent-test-001',
            cantidadLitros: 100,
            tipoEnvase: 'Acero',
            estadoOperativo: EstadoOperativoEntrega.aceptada,
            observaciones: '',
            temperaturaCelsius: 4,
            pruebaAlcoholAprobada: true,
            densidad: 1.031,
            fechaHoraEntrega: ahora.subtract(const Duration(days: 12))),
        productorId: prodId,
        compradorId: V3DemoSeeder.compEbaId,
        fechaEntregaUtc: ahora.subtract(const Duration(days: 12)),
        litros: 100.0,
        precioPactadoBs: 3.80,
      );
      expect(liq.totalEsperadoBs, 380.0);

      // 4) Cambiar tarifa futura de EBA NO debe alterar la liquidación ya registrada
      await repo.actualizarTarifaComprador(
        compradorId: V3DemoSeeder.compEbaId,
        nuevaTarifaBs: 4.50,
        criteriosCalidad: const ['Temperatura', 'Alcohol 72°'],
      );
      final liqsPostCambio = await repo.getLiquidaciones(productorId: prodId);
      expect(liqsPostCambio.first.precioPactadoBs, 3.80);
      expect(liqsPostCambio.first.totalEsperadoBs, 380.0);

      // 5) Regla de auditoría: prohibido marcar PAGADO sin movimiento de pago
      expect(
        () => repo.actualizarEstadoLiquidacion(
          liquidacionId: liq.id,
          nuevoEstado: EstadoLiquidacion.pagado,
          perfilSolicitante: PerfilUsuario.productor,
        ),
        throwsA(isA<DomainValidationException>()),
      );

      // 6) Registrar pago parcial (Bs 200) -> PAGADO_PARCIAL, saldo Bs 180
      await repo.registrarMovimientoPago(
        liquidacionId: liq.id,
        montoBs: 200.0,
        metodoPago: 'Transferencia',
        referenciaComprobante: 'REC-001',
        perfilSolicitante: PerfilUsuario.plantaQueseria,
      );
      var actual = (await repo.getLiquidaciones(productorId: prodId)).first;
      expect(actual.estado, EstadoLiquidacion.pagadoParcialmente);
      expect(actual.saldoPendienteBs, 180.0);

      // 7) Calcular resumen económico del productor (costo real 4.20 Bs/L y saldo pendiente Bs 180)
      final resumen = GestionGanaderaUseCases.calcularResumenProductor(
        ordenos: await repo.getRegistrosOrdeno(productorId: prodId),
        gastos: await repo.getGastos(productorId: prodId),
        liquidaciones: [actual],
        tarifaReferenciaBs: 3.80,
      );
      expect(resumen.litrosProducidosHoy, 100.0);
      expect(resumen.litrosEntregadosHoy, 80.0);
      expect(resumen.litrosConservadosHoy, 20.0);
      expect(resumen.costoRealPorLitroRegistradoBs, closeTo(4.20, 0.01));
      expect(resumen.dineroPendienteCobroBs, 180.0);
      expect(resumen.diasMayorAntiguedadDeuda, greaterThanOrEqualTo(11));

      // 8) Completar pago (Bs 180) -> PAGADO, y bloquear edición posterior por Acopiador
      await repo.registrarMovimientoPago(
        liquidacionId: liq.id,
        montoBs: 180.0,
        metodoPago: 'Efectivo',
        referenciaComprobante: 'REC-002',
        perfilSolicitante: PerfilUsuario.plantaQueseria,
      );
      actual = (await repo.getLiquidaciones(productorId: prodId)).first;
      expect(actual.estado, EstadoLiquidacion.pagado);
      expect(actual.saldoPendienteBs, 0.0);

      expect(
        () => repo.actualizarEstadoLiquidacion(
          liquidacionId: liq.id,
          nuevoEstado: EstadoLiquidacion.observado,
          perfilSolicitante: PerfilUsuario.acopiador,
        ),
        throwsA(isA<DomainValidationException>()),
      );
    });
  });

  group('Perfil 2 (Acopiador) y Separación Modo DEMO / Modo Real', () {
    test('Registra visitas en ruta y Modo Real retira solo datos DEMO',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await DatabaseSeeder.seedIfNeeded(db);

      final repo = GestionGanaderaRepositoryImpl(database: db);
      expect((await repo.getRegistrosOrdeno()).isNotEmpty, isTrue);

      // Registrar dato real mientras está en DEMO
      await repo.registrarLlegadaProductor(
        productorId: DatabaseSeeder.prodJuanCarlosId,
        notas: 'Visita real madrugada',
      );
      await repo.registrarGasto(
        productorId: DatabaseSeeder.prodJuanCarlosId,
        fechaUtc: DateTime.now().toUtc(),
        categoria: CategoriaGastoGanadero.veterinario,
        descripcion: 'Consulta veterinaria real',
        montoBs: 150.0,
      );

      // Al pasar a Modo Real, se retiran los [DEMO] pero permanece lo real
      await repo.activarModoRealLimpio();
      final cfg = await repo.getConfiguracionPerfil();
      expect(cfg.modoOperacion, ModoOperacion.real);

      final gastosRestantes = await repo.getGastos();
      expect(gastosRestantes, hasLength(1));
      expect(gastosRestantes.first.descripcion, 'Consulta veterinaria real');

      final visitas = await repo.getVisitasRutaHoy();
      expect(visitas, hasLength(1));
    });
  });

  group(
      'Perfil 3 (Planta / Quesería): Elaboración, Mermas, Costo Unitario e Inventario',
      () {
    test(
        'Calcula costo unitario sobre cantidad vendible y descuenta inventario',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await DatabaseSeeder.seedIfNeeded(db);

      final repo = GestionGanaderaRepositoryImpl(database: db);
      await repo.activarModoRealLimpio();

      final lote = await repo.registrarElaboracionQueseria(
        producto: TipoDerivadoLacteo.dulceDeLeche,
        litrosLecheUsados: 32.0,
        cantidadObtenida: 10.5,
        costoLecheBs: 120.0,
        costoCuajoCultivosBs: 0.0,
        costoSalIngredientesBs: 45.0,
        costoEnvasesBs: 25.0,
        costoManoObraBs: 40.0,
        costoEnergiaGasBs: 20.0,
        mermasCantidad: 0.5,
        precioVentaUnitarioBs: 36.0,
        rendimientoConfigurado: 3.2,
      );

      // Vendible: 10.5 - 0.5 = 10.0 kg | Costo total: Bs 250 -> Bs 25/kg | Ingreso: Bs 360 -> Margen: Bs 110
      expect(lote.cantidadVendible, closeTo(10.0, 0.01));
      expect(lote.costoTotalBs, closeTo(250.0, 0.01));
      expect(lote.costoUnitarioBs, closeTo(25.0, 0.01));
      expect(lote.margenEstimadoBs, closeTo(110.0, 0.01));

      await repo.descontarInventarioQueseria(
        elaboracionId: lote.id,
        cantidadVendida: 3.5,
      );
      final lotes = await repo.getElaboracionesQueseria();
      expect(lotes.first.inventarioDisponible, closeTo(6.5, 0.01));
    });
  });

  group('Perfil 4 (Aprende y comienza): 14 Guías, Glosario y Simulador Bs.',
      () {
    test(
        'Expone 14 guías con fuentes, aviso veterinario, glosario y simulador financiero',
        () {
      expect(SimuladorGanaderoUseCase.guiasPracticas, hasLength(14));
      expect(
        SimuladorGanaderoUseCase.avisoVeterinarioObligatorio,
        contains('veterinario'),
      );
      expect(
          SimuladorGanaderoUseCase.glosario.length, greaterThanOrEqualTo(15));

      final rentable = SimuladorGanaderoUseCase.simularEmprendimiento(
        numeroAnimales: 6,
        vacasEnProduccion: 5,
        litrosPorVacaDia: 14.0,
        precioVentaBsLitro: 4.50,
        costoAlimentacionVacaDiaBs: 22.0,
        otrosGastosMensualesBs: 500.0,
      );
      expect(rentable.esRentable, isTrue);
      expect(rentable.mesesPuntoEquilibrio, isNotNull);

      final perdida = SimuladorGanaderoUseCase.simularEmprendimiento(
        numeroAnimales: 6,
        vacasEnProduccion: 2,
        litrosPorVacaDia: 7.0,
        precioVentaBsLitro: 3.55,
        costoAlimentacionVacaDiaBs: 35.0,
        otrosGastosMensualesBs: 1200.0,
      );
      expect(perdida.esRentable, isFalse);
      expect(perdida.mesesPuntoEquilibrio, isNull);
    });
  });
}
