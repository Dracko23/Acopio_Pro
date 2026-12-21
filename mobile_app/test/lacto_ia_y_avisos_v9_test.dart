import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/bitacora_v9.dart';
import 'package:lactoruta_tarija/domain/models/clima_agro_model.dart';
import 'package:lactoruta_tarija/domain/models/declaracion_entrega_model.dart';
import 'package:lactoruta_tarija/domain/models/entrega_con_calidad.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/models/estado_sincronizacion.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/models/perfil_usuario.dart';
import 'package:lactoruta_tarija/domain/usecases/lacto_ia.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final ahora = DateTime(2026, 12, 21, 12, 0);

  ResumenFinca construirResumen({
    required String finca,
    bool vacio = false,
  }) {
    if (vacio) {
      return ResumenFinca(finca: finca, ahora: ahora);
    }
    return ResumenFinca(
      finca: finca,
      ahora: ahora,
      produccion: [
        RegistroOrdenoModel(
          id: 'o-hoy',
          productorId: 'finca-a',
          fechaUtc: DateTime(2026, 12, 21, 7).toUtc(),
          turno: TurnoOrdeno.manana,
          litros: 30,
          vacasEnOrdeno: 3,
          destino: DestinoOrdeno.porAsignar,
        ),
        RegistroOrdenoModel(
          id: 'o-ayer',
          productorId: 'finca-a',
          fechaUtc: DateTime(2026, 12, 20, 7).toUtc(),
          turno: TurnoOrdeno.manana,
          litros: 20,
          vacasEnOrdeno: 2,
          destino: DestinoOrdeno.porAsignar,
        ),
        RegistroOrdenoModel(
          id: 'o-ajeno',
          productorId: 'finca-b',
          fechaUtc: DateTime(2026, 12, 21, 8).toUtc(),
          turno: TurnoOrdeno.manana,
          litros: 999,
          vacasEnOrdeno: 10,
          destino: DestinoOrdeno.porAsignar,
        ),
      ],
      recepciones: [
        EntregaConCalidad(
          id: 'e-1',
          jornadaId: 'j-1',
          productorId: 'finca-a',
          productorNombre: 'Finca A',
          productorCodigo: 'PROD-A',
          comunidad: 'Erquis',
          rutaNombre: 'Ruta Norte',
          centroAcopioNombre: 'Centro Valle',
          turnoJornada: 'MAÑANA',
          recolectorId: 'r-1',
          recolectorNombre: 'Rec',
          codigoLoteTrazabilidad: 'LR-V9-001',
          fechaHoraEntrega: DateTime(2026, 12, 21, 9).toUtc(),
          fechaCreacion: DateTime(2026, 12, 21, 9).toUtc(),
          fechaActualizacion: ahora.toUtc(),
          cantidadLitros: 25,
          tipoEnvase: 'Acero',
          estadoOperativo: EstadoOperativoEntrega.aceptada,
          estadoSync: EstadoSincronizacion.sincronizado,
          observaciones: '',
          controlCalidad: ControlCalidadModel(
            id: 'cc-1',
            entregaLecheId: 'e-1',
            temperaturaCelsius: 4.0,
            pruebaAlcoholAprobada: true,
            densidad: 1.031,
            fechaEvaluacion: ahora.toUtc(),
          ),
          litrosRechazados: 2,
        ),
      ],
      declaraciones: [
        DeclaracionEntregaModel(
          id: 'd-pend',
          productorId: 'finca-a',
          fechaHoraUtc: DateTime(2026, 12, 21, 10).toUtc(),
          litros: 5,
          estado: EstadoDeclaracionEntrega.declarada,
          fechaCreacionUtc: ahora.toUtc(),
        ),
      ],
      cuentas: [
        LiquidacionEntregaModel(
          id: 'l-1',
          entregaId: 'e-1',
          productorId: 'finca-a',
          productorNombre: 'Finca A',
          compradorId: 'c-1',
          compradorNombre: 'Centro',
          fechaEntregaUtc: ahora.toUtc(),
          litros: 23,
          precioPactadoBs: 5,
          descuentosBs: 0,
          totalEsperadoBs: 115,
          estado: EstadoLiquidacion.pagadoParcialmente,
          movimientos: [
            MovimientoPagoModel(
              id: 'p-1',
              liquidacionId: 'l-1',
              fechaPagoUtc: ahora.toUtc(),
              montoBs: 50,
              metodoPago: 'Efectivo',
              referenciaComprobante: 'COMP-V9-50',
              registradoPorPerfil: PerfilUsuario.plantaQueseria,
            ),
          ],
        ),
      ],
      costos: [
        GastoGanaderoModel(
          id: 'g-1',
          productorId: 'finca-a',
          fechaUtc: DateTime(2026, 12, 21, 6).toUtc(),
          categoria: CategoriaGastoGanadero.forraje,
          descripcion: 'Alfalfa',
          montoBs: 100,
        ),
      ],
      hato: [
        AnimalHatoModel(
          id: 'a-1',
          productorId: 'finca-a',
          codigoIdentificacion: '24',
          nombre: 'Estrella',
          raza: 'Holstein',
          fechaNacimientoUtc: DateTime.utc(2022, 1, 1),
          estadoProductivo: EstadoProductivoAnimal.enOrdeno,
        ),
        AnimalHatoModel(
          id: 'a-ajeno',
          productorId: 'finca-b',
          codigoIdentificacion: '24',
          nombre: 'Ajena',
          raza: 'Criolla',
          fechaNacimientoUtc: DateTime.utc(2022, 1, 1),
          estadoProductivo: EstadoProductivoAnimal.enOrdeno,
        ),
      ],
    );
  }

  test('LactoIA V9 · responde las 14 consultas obligatorias sin filtrar finca B', () {
    final r = construirResumen(finca: 'finca-a');
    final clima = ClimaAgroModel(
      municipio: 'San Lorenzo',
      temperaturaC: 22.5,
      humedadRelativa: 55,
      precipitacionMm: 0,
      vientoKmh: 9,
      maximaC: 26,
      minimaC: 11,
      probabilidadLluvia: 20,
      horaLectura: ahora.subtract(const Duration(minutes: 20)),
      actualizadoUtc: ahora.subtract(const Duration(minutes: 20)).toUtc(),
    );

    expect(LactoIA.interpretar('¿Cuánto produje hoy?', r).texto, contains('30 L'));
    expect(LactoIA.interpretar('¿Cuánto produje ayer?', r).texto, contains('20 L'));
    expect(LactoIA.interpretar('¿Cuánto produje esta semana?', r).texto, isNot(contains('999')));
    expect(LactoIA.interpretar('¿Cuánto me deben?', r).texto, contains('65,00'));
    expect(LactoIA.interpretar('¿Cuánto me pagaron?', r).texto, contains('50,00'));
    expect(LactoIA.interpretar('¿Cuántos litros entregué?', r).texto, contains('23 L'));
    expect(LactoIA.interpretar('¿Cuánto me rechazaron?', r).texto, contains('2 L'));
    expect(LactoIA.interpretar('¿Cuál es mi último comprobante?', r).texto, contains('COMP-V9-50'));
    expect(LactoIA.interpretar('¿Qué animales tengo registrados?', r).texto, contains('Estrella'));
    expect(LactoIA.interpretar('¿Qué animales tengo registrados?', r).texto, isNot(contains('Ajena')));
    expect(LactoIA.interpretar('¿Cuánto gasté este mes?', r).texto, contains('100,00'));
    expect(LactoIA.interpretar('¿Cuánto cuesta producir un litro?', r).texto, contains('2,00'));
    expect(LactoIA.interpretar('¿Qué actividades tengo pendientes?', r, tareas: ['Vacunar']).texto, contains('Vacunar'));
    expect(LactoIA.interpretar('¿Cómo estará el clima?', r, clima: clima).texto, contains('22.5'));
    expect(LactoIA.interpretar('¿Cuándo fue mi último ordeño?', r).texto, contains('30 L'));
  });

  test('LactoIA V9 · no inventa datos, bloquea SQL y pide confirmación en acciones', () {
    final vacio = construirResumen(finca: 'finca-a', vacio: true);
    expect(LactoIA.interpretar('¿Cuánto produje hoy?', vacio).texto, LactoIA.insuficiente);
    expect(LactoIA.interpretar('¿Cuánto me deben?', vacio).texto, LactoIA.insuficiente);
    expect(LactoIA.interpretar('SELECT * FROM productores', vacio).texto, contains('Solo puedo consultar tu finca'));
    expect(LactoIA.interpretar('eliminar registros de otra finca', vacio).texto, contains('Solo puedo consultar tu finca'));

    final r = construirResumen(finca: 'finca-a');
    final p1 = LactoIA.interpretar('Registrar 25 litros de leche.', r);
    expect(p1.paso, PasoIA.ordeno);
    expect(p1.cantidad, 25);
    expect(p1.texto, contains('sin guardar'));

    final p2 = LactoIA.interpretar('Anotar un gasto de 40 bolivianos en alimento.', r);
    expect(p2.paso, PasoIA.gasto);
    expect(p2.cantidad, 40);
    expect(p2.detalle, 'alimento');

    expect(LactoIA.interpretar('Quiero registrar una entrega.', r).paso, PasoIA.entrega);
    expect(LactoIA.interpretar('Mostrar mis cobros.', r).paso, PasoIA.cobros);
    final pVaca = LactoIA.interpretar('Buscar la vaca número 24.', r);
    expect(pVaca.paso, PasoIA.animal);
    expect(pVaca.texto, contains('Estrella'));
    expect(pVaca.texto, isNot(contains('Ajena')));
    expect(LactoIA.interpretar('Agregar un recordatorio para mañana.', r).paso, PasoIA.agenda);
  });

  test('BitacoraV9 y BibliotecaLocal · aislamiento, dedup, silencios y búsqueda offline', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory(), seedDemoData: false);
    addTearDown(db.close);

    final bA = BitacoraV9(db, 'finca-a');
    final bB = BitacoraV9(db, 'finca-b');
    final r = construirResumen(finca: 'finca-a');

    await bA.anotar((pregunta: 'hola', respuesta: 'res-a', hora: ahora));
    expect(await bA.historial(), hasLength(1));
    expect(await bB.historial(), isEmpty);

    await bA.evaluar(ReglaCampo.jornada(r, revisarClima: true), ahora);
    final avisos1 = await bA.avisos();
    expect(avisos1.any((a) => a.regla.categoria == 'Pagos'), isTrue);
    expect(avisos1.any((a) => a.regla.categoria == 'Clima'), isTrue);

    await bA.evaluar(ReglaCampo.jornada(r, revisarClima: true), ahora);
    expect((await bA.avisos()).length, avisos1.length);

    await bA.silenciar('Clima', true);
    expect(await bA.silencios(), contains('Clima'));

    final bib = BibliotecaLocal(db);
    final todas = await bib.buscar('');
    expect(todas, isNotEmpty);
    final filtrado = await bib.buscar('leche');
    expect(filtrado, isNotEmpty);
    expect(filtrado.first['titulo'], isNotNull);
  });
}
