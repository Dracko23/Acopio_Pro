import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/services/lote_masivo_stream_service.dart';
import 'package:lactoruta_tarija/domain/repositories/concurrencia_repository.dart';
import 'package:lactoruta_tarija/domain/usecases/concurrencia/procesar_lote_masivo_usecase.dart';

void main() {
  group('Actividad 6 — Isolate.run(), Stream reactivo y 3 Controles de Error', () {
    test(
      'Isolate.run() procesa 5.000 registros y aísla ~3 % de registros corruptos sin fallar',
      () async {
        const useCase = ProcesarLoteMasivoUseCase();
        final resultado = await useCase(
          const ParametrosLoteMasivo(
            cantidadRegistros: 5000,
            incluirCorruptos: true,
          ),
        );

        expect(
          resultado.validos.length + resultado.corruptos.length,
          5000,
        );
        expect(resultado.corruptos.length, greaterThan(100));
        expect(resultado.validos.length, greaterThan(4800));
        expect(resultado.totalLitrosValidos, greaterThan(0));
        expect(
          resultado.corruptos.every((c) => c.motivoRechazo.isNotEmpty),
          isTrue,
        );
        expect(
          resultado.validos.every(
            (v) =>
                v.litros > 0 &&
                v.codigoProductor.isNotEmpty &&
                v.temperaturaC <= 35.0 &&
                v.estadoSync == 'PENDIENTE',
          ),
          isTrue,
        );
      },
    );

    test(
      'Stream<EstadoCargaMasiva> emite progreso incremental, persiste en SQLite y soporta dispose() sin fugas',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        final service = LoteMasivoStreamService(database: db);
        final eventos = <EstadoCargaMasiva>[];
        final sub = service.stream.listen(eventos.add);
        addTearDown(() async {
          await sub.cancel();
          service.dispose();
        });

        await service.ejecutarProcesamientoMasivo(
          cantidadRegistros: 600,
          incluirCorruptos: true,
          pausaPorBloque: const Duration(milliseconds: 5),
        );
        await Future<void>.delayed(Duration.zero);

        expect(
          eventos.any((e) => e.faseActual == FaseCargaMasiva.procesandoCpuIsolate),
          isTrue,
        );
        expect(
          eventos.any((e) => e.faseActual == FaseCargaMasiva.insertandoSqliteBatch),
          isTrue,
        );
        expect(eventos.last.faseActual, FaseCargaMasiva.completado);
        expect(eventos.last.progreso, 1.0);
        expect(eventos.last.corruptosCount, greaterThan(0));
        expect(
          eventos.last.totalPersistidosEnSqlite,
          eventos.last.validosCount,
        );

        // Control 3: dispose() cierra el StreamController sin lanzar excepciones
        service.dispose();
        await expectLater(
          service.ejecutarProcesamientoMasivo(
            cantidadRegistros: 100,
            pausaPorBloque: Duration.zero,
          ),
          completes,
        );
      },
    );

    test(
      'captura TimeoutException y SocketException sin crash y se recupera al reintentar',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        final service = LoteMasivoStreamService(database: db);
        addTearDown(service.dispose);

        // 1. TimeoutException controlada
        await service.ejecutarProcesamientoMasivo(
          cantidadRegistros: 300,
          simularFalloRed: true,
          simularSocketException: false,
          pausaPorBloque: Duration.zero,
        );
        expect(service.estadoActual.faseActual, FaseCargaMasiva.errorRed);
        expect(
          service.estadoActual.mensajeError,
          contains('TimeoutException'),
        );

        // 2. SocketException controlada
        await service.ejecutarProcesamientoMasivo(
          cantidadRegistros: 300,
          simularFalloRed: true,
          simularSocketException: true,
          pausaPorBloque: Duration.zero,
        );
        expect(service.estadoActual.faseActual, FaseCargaMasiva.errorRed);
        expect(
          service.estadoActual.mensajeError,
          contains('SocketException'),
        );

        // 3. Recuperación limpia mediante Reintentar
        await service.reintentarSincronizacion(
          incluirCorruptos: true,
          pausaPorBloque: Duration.zero,
        );
        expect(service.estadoActual.faseActual, FaseCargaMasiva.completado);
        expect(service.estadoActual.mensajeError, isNull);
        expect(service.estadoActual.validosCount, greaterThan(280));
      },
    );
  });
}
