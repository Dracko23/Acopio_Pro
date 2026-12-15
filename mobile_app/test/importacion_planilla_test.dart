import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/local/database_seeder.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/services/importacion_planilla_service.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/models/estado_sincronizacion.dart';
import 'package:lactoruta_tarija/domain/usecases/importacion/importar_planilla_ruta_usecase.dart';

void main() {
  group('Importación masiva de planillas de ruta en Isolate.run()', () {
    test(
      'valida CSV y JSON en Isolate.run() aislando filas inconsistentes sin detener las válidas',
      () async {
        const useCase = ImportarPlanillaRutaUseCase();
        const productores = {
          'PROD-LR-001': DatabaseSeeder.prodJuanCarlosId,
          'PROD-LR-002': DatabaseSeeder.prodMariaElenaId,
          'PROD-LR-004': DatabaseSeeder.prodLuciaId,
        };

        const csvMixto = '''
codigo_productor,litros,temperatura_c,tipo_envase,prueba_alcohol,densidad,observaciones
PROD-LR-001,52.5,3.8,Bidón Acero Inoxidable,SI,1.031,Erquis turno madrugada
PROD-LR-999,40.0,4.0,Bidón Acero Inoxidable,SI,1.031,Productor inexistente
PROD-LR-002,-12.0,4.1,Bidón Acero Inoxidable,SI,1.030,Litros negativos
PROD-LR-002,38.0,39.5,Bidón Acero Inoxidable,SI,1.030,Temperatura fuera de rango
PROD-LR-004,44.0,5.2,Plástico reciclado agroquímicos,SI,1.030,Envase prohibido
PROD-LR-004,61.0,7.5,Tanque Frío Móvil,SI,1.030,Tomatitas observada térmica
''';

        final resCsv = await useCase.validarEnSegundoPlano(
          const ParametrosValidacionPlanilla(
            contenido: csvMixto,
            productoresPorCodigo: productores,
          ),
        );

        expect(resCsv.validas.length, 2);
        expect(resCsv.incidencias.length, 4);
        expect(resCsv.totalLitrosValidos, closeTo(113.5, 0.01));
        expect(resCsv.validas[0].estadoOperativo, EstadoOperativoEntrega.aceptada);
        expect(resCsv.validas[1].estadoOperativo, EstadoOperativoEntrega.observada);
        expect(
          resCsv.incidencias.every((i) => i.motivo.isNotEmpty),
          isTrue,
        );

        const jsonPlanilla = '''
[
  {"codigo_productor": "PROD-LR-001", "litros": 45.0, "temperatura_c": 4.0, "tipo_envase": "Balde Sanitario Acero"},
  {"codigo_productor": "PROD-LR-002", "litros": 2800.0, "temperatura_c": 4.0, "tipo_envase": "Tanque Frío Móvil"}
]
''';
        final resJson = await useCase.validarEnSegundoPlano(
          const ParametrosValidacionPlanilla(
            contenido: jsonPlanilla,
            productoresPorCodigo: productores,
          ),
        );
        expect(resJson.validas.length, 1);
        expect(resJson.incidencias.length, 1);
        expect(resJson.incidencias.first.motivo, contains('2500'));
      },
    );

    test(
      'persiste atómicamente en entregas_leche y controles_calidad con estadoSync = PENDIENTE',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        final acopioRepo = AcopioRepositoryImpl(database: db);
        final importService = ImportacionPlanillaService(database: db);
        final conteoInicial = (await acopioRepo.getEntregasConCalidad()).length;

        const csvRuta = '''
codigo_productor,litros,temperatura_c,tipo_envase,prueba_alcohol,densidad,observaciones
PROD-LR-001,49.0,3.9,Bidón Acero Inoxidable,SI,1.031,San Lorenzo lote A
PROD-LR-002,58.5,4.4,Bidón Acero Inoxidable,SI,1.030,Canasmoro lote B
PROD-LR-XXX,20.0,4.0,Bidón Acero Inoxidable,SI,1.031,Incidencia aislada
''';

        final resumen = await importService.importarPlanillaRuta(
          contenido: csvRuta,
          jornadaId: DatabaseSeeder.jornadaHoyId,
          recolectorId: DatabaseSeeder.recCarlosId,
        );

        expect(resumen.entregasGuardadas, 2);
        expect(resumen.incidencias.length, 1);
        expect(resumen.totalLitrosValidos, closeTo(107.5, 0.01));

        final entregasDespues = await acopioRepo.getEntregasConCalidad();
        expect(entregasDespues.length, conteoInicial + 2);
        expect(
          entregasDespues
              .every((e) => e.estadoSync == EstadoSincronizacion.pendiente),
          isTrue,
        );
      },
    );
  });
}
