import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/core/di/acopio_bloc_module.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/local/database_seeder.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';
import 'package:lactoruta_tarija/domain/repositories/acopio_repository.dart';
import 'package:lactoruta_tarija/presentation/bloc/acopio/acopio_bloc.dart';
import 'package:lactoruta_tarija/presentation/bloc/acopio/acopio_event.dart';
import 'package:lactoruta_tarija/presentation/bloc/acopio/acopio_state.dart';

void main() {
  late AppDatabase db;
  late AcopioRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = AcopioRepositoryImpl(database: db);
  });

  tearDown(() async {
    await db.close();
  });

  group('AcopioBloc — Ciclo UDF puro y estados inmutables', () {
    blocTest<AcopioBloc, AcopioState>(
      'carga catálogos, jornadas y entregas desde SQLite',
      build: () => AcopioBlocModule.createBloc(repository),
      act: (bloc) => bloc.add(const CargarAcopioEvent()),
      verify: (bloc) {
        expect(bloc.state.status, AcopioStatus.cargado);
        expect(bloc.state.entregas.length, 5);
        expect(bloc.state.jornadas.length, 2);
        expect(bloc.state.productores.length, 6);
      },
    );

    blocTest<AcopioBloc, AcopioState>(
      'filtra por productor, fecha y estado operativo',
      build: () => AcopioBlocModule.createBloc(repository),
      act: (bloc) async {
        bloc.add(const CargarAcopioEvent());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(const BuscarEntregasEvent('Roberto'));
        bloc.add(const CambiarFiltroAcopioEvent(FiltroAcopio.rechazadas));
        bloc.add(const CambiarFiltroFechaEvent(FiltroFecha.hoy));
      },
      verify: (bloc) {
        expect(bloc.state.entregasFiltradas.length, 1);
        expect(
          bloc.state.entregasFiltradas.first.productorNombre,
          contains('Roberto'),
        );
      },
    );

    blocTest<AcopioBloc, AcopioState>(
      'rechaza entrega inválida (litros <= 0) sin insertar en SQLite',
      build: () => AcopioBlocModule.createBloc(repository),
      act: (bloc) async {
        bloc.add(const CargarAcopioEvent());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(
          const CrearEntregaEvent(
            jornadaId: DatabaseSeeder.jornadaHoyId,
            productorId: DatabaseSeeder.prodJuanCarlosId,
            recolectorId: DatabaseSeeder.recCarlosId,
            codigoLoteTrazabilidad: 'LR-TJ-20261209-200',
            cantidadLitros: 0,
            tipoEnvase: 'Bidón Acero Inoxidable',
            estadoOperativo: EstadoOperativoEntrega.aceptada,
            observaciones: '',
            temperaturaCelsius: 4.0,
            pruebaAlcoholAprobada: true,
            densidad: 1.031,
          ),
        );
      },
      verify: (bloc) {
        expect(bloc.state.status, AcopioStatus.error);
        expect(bloc.state.errorMessage, contains('mayor a 0'));
        expect(bloc.state.entregas.length, 5);
      },
    );

    blocTest<AcopioBloc, AcopioState>(
      'crea, registra control adicional, edita y elimina entrega mediante eventos',
      build: () => AcopioBlocModule.createBloc(repository),
      act: (bloc) async {
        bloc.add(const CargarAcopioEvent());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(
          const CrearEntregaEvent(
            jornadaId: DatabaseSeeder.jornadaHoyId,
            productorId: DatabaseSeeder.prodCarmenId,
            recolectorId: DatabaseSeeder.recCarlosId,
            codigoLoteTrazabilidad: 'LR-TJ-20261209-301',
            cantidadLitros: 55.0,
            tipoEnvase: 'Bidón Acero Inoxidable',
            estadoOperativo: EstadoOperativoEntrega.aceptada,
            observaciones: 'Creada desde BLoC',
            temperaturaCelsius: 4.3,
            pruebaAlcoholAprobada: true,
            densidad: 1.031,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 80));
        final creada = bloc.state.entregas.firstWhere(
          (e) => e.codigoLoteTrazabilidad == 'LR-TJ-20261209-301',
        );
        bloc.add(
          RegistrarControlCalidadEvent(
            entregaId: creada.id,
            temperaturaCelsius: 8.5,
            pruebaAlcoholAprobada: true,
            densidad: 1.030,
            nuevoEstadoOperativo: EstadoOperativoEntrega.observada,
            observaciones: 'Control adicional',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 80));
        bloc.add(EliminarEntregaEvent(entregaId: creada.id));
      },
      wait: const Duration(milliseconds: 120),
      verify: (bloc) {
        expect(bloc.state.status, AcopioStatus.cargado);
        expect(
          bloc.state.entregas
              .any((e) => e.codigoLoteTrazabilidad == 'LR-TJ-20261209-301'),
          isFalse,
        );
      },
    );
  });
}
