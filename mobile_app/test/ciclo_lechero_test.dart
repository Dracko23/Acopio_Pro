import 'dart:io';
import 'package:lactoruta_tarija/data/repositories/cuaderno_repository.dart';

import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/gestion_ganadera_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/usecases/domain_validation_exception.dart';

void main() {
  test(
      '30 ordeñados, 25 recibidos, 2 rechazados, 5 transformados y cobro parcial persisten',
      () async {
    final dir = await Directory.systemTemp.createTemp('ciclo-');
    addTearDown(() => dir.delete(recursive: true));
    AppDatabase abrir() =>
        AppDatabase.forTesting(NativeDatabase(File('${dir.path}/lab.db')),
            seedDemoData: false);
    var db = abrir();
    final a = AcopioRepositoryImpl(database: db);
    final g = GestionGanaderaRepositoryImpl(database: db);
    final p = await a.inicializarPrimeraFinca(
        nombreFinca: 'El Valle', municipio: 'San Lorenzo');
    final now = DateTime.now().toUtc();
    final o = await g.registrarOrdeno(
        productorId: p,
        fechaUtc: now,
        turno: TurnoOrdeno.manana,
        litros: 30,
        vacasEnOrdeno: 2,
        destino: DestinoOrdeno.porAsignar);
    final d = await g.registrarDeclaracionEntrega(
        productorId: p, fechaHoraUtc: now, litros: 25, origenOrdenoId: o.id);
    final j = (await db.select(db.jornadas).get()).single;
    Future<String> recibir(String motivo) => a.crearEntrega(
        jornadaId: j.id,
        productorId: p,
        recolectorId: j.recolectorId,
        codigoLoteTrazabilidad: 'T-001',
        cantidadLitros: 25,
        tipoEnvase: 'Acero',
        estadoOperativo: EstadoOperativoEntrega.aceptada,
        observaciones: '',
        temperaturaCelsius: 4,
        pruebaAlcoholAprobada: true,
        densidad: 1.031,
        declaracionId: d.id,
        litrosRechazados: 2,
        motivoRechazo: motivo);
    final invalido = throwsA(isA<DomainValidationException>());
    await expectLater(recibir(''), invalido);
    final id = await recibir('Envase dañado');
    await expectLater(recibir('Otra vez'), invalido);
    await expectLater(
        g.anularDeclaracionEntrega(declaracionId: d.id, productorId: p),
        invalido);
    expect((await a.getEntregasConCalidad()).single.litrosAceptados, 23);
    expect((await g.getRegistrosOrdeno()).single.libres, 5);
    Future<ElaboracionQueseriaModel> transformar(double l) =>
        g.registrarElaboracionQueseria(
            origenOrdenoId: o.id,
            producto: TipoDerivadoLacteo.quesoCriollo,
            litrosLecheUsados: l,
            cantidadObtenida: 1,
            costoLecheBs: 25,
            costoCuajoCultivosBs: 0,
            costoSalIngredientesBs: 0,
            costoEnvasesBs: 1,
            costoManoObraBs: 0,
            costoEnergiaGasBs: 0,
            mermasCantidad: 0,
            precioVentaUnitarioBs: 32,
            rendimientoConfigurado: 5);
    await expectLater(transformar(6), invalido);
    final q = await transformar(5);
    await g.descontarInventarioQueseria(
        elaboracionId: q.id, cantidadVendida: 1);
    await expectLater(
        g.descontarInventarioQueseria(
            elaboracionId: q.id, cantidadVendida: 0.01),
        invalido);
    Future<LiquidacionEntregaModel> liquidar(double l) =>
        g.crearLiquidacionEntrega(
            entregaId: id,
            productorId: p,
            compradorId: '',
            nombreComprador: 'Centro',
            fechaEntregaUtc: now,
            litros: l,
            precioPactadoBs: 5);
    await expectLater(liquidar(25), invalido);
    final liq = await liquidar(23);
    expect(liq.totalEsperadoBs, 115);
    await expectLater(liquidar(23), invalido);
    Future<void> pagar(double monto, String ref) => g.registrarMovimientoPago(
        liquidacionId: liq.id,
        montoBs: monto,
        metodoPago: 'Efectivo',
        referenciaComprobante: ref,
        perfilSolicitante: PerfilUsuario.productor);
    await pagar(50, 'A');
    await expectLater(pagar(50, 'a'), invalido);
    await expectLater(pagar(65.01, 'B'), invalido);
    await db.close();
    db = abrir();
    addTearDown(db.close);
    final caja = CuadernoRepository(db);
    final v = (await caja.cargar(p)).ventas.single;
    expect(v.cobrada, isNull);
    await caja.cobrar(p, v.id);
    await expectLater(caja.cobrar(p, v.id), throwsStateError);
    expect((await caja.cargar(p)).ventas.single.cobrada, isNotNull);
    final r = GestionGanaderaRepositoryImpl(database: db);
    expect((await r.getLiquidaciones()).single.saldoPendienteBs, 65);
    expect((await r.getRegistrosOrdeno()).single.libres, 0);
    expect((await r.getDeclaracionesEntrega()).single.recepcionId, id);
    expect(
        (await db.customSelect('SELECT * FROM ventas_lote').get()).length, 1);
  });
}
