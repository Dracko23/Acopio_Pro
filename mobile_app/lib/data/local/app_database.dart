import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/sync_status.dart';
import 'database_seeder.dart';

export '../../domain/models/sync_status.dart';

part 'app_database.g.dart';

@DataClassName('CentroAcopioRow')
class CentrosAcopio extends Table {
  @override
  String get tableName => 'centros_acopio';

  TextColumn get id => text()();
  TextColumn get nombreCentro => text()();
  TextColumn get ubicacion => text()();
  RealColumn get capacidadLitros => real()();
  RealColumn get temperaturaObjetivoC =>
      real().withDefault(const Constant(4.0))();
  TextColumn get estadoSync => text().withDefault(const Constant('PENDIENTE'))();
  DateTimeColumn get fechaCreacion =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get fechaActualizacion =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RutaAcopioRow')
class RutasAcopio extends Table {
  @override
  String get tableName => 'rutas_acopio';

  TextColumn get id => text()();
  TextColumn get centroAcopioId => text().references(
        CentrosAcopio,
        #id,
        onDelete: KeyAction.restrict,
      )();
  TextColumn get nombreRuta => text()();
  TextColumn get zonaCobertura => text()();
  TextColumn get diaRecoleccion => text()();
  BoolColumn get activa => boolean().withDefault(const Constant(true))();
  TextColumn get estadoSync => text().withDefault(const Constant('PENDIENTE'))();
  DateTimeColumn get fechaCreacion =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get fechaActualizacion =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RecolectorRow')
class Recolectores extends Table {
  @override
  String get tableName => 'recolectores';

  TextColumn get id => text()();
  TextColumn get nombreCompleto => text()();
  TextColumn get documentoIdentidad => text().unique()();
  TextColumn get codigoVehiculoRuta => text()();
  TextColumn get rol => text().withDefault(const Constant('Recolector'))();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
  TextColumn get estadoSync => text().withDefault(const Constant('PENDIENTE'))();
  DateTimeColumn get fechaCreacion =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get fechaActualizacion =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Entidad Jornada (ampliación documentada de Etapa 1 sobre Actividad 3):
/// agrupa las entregas de una ruta y centro de acopio en una fecha y turno.
@DataClassName('JornadaRow')
class Jornadas extends Table {
  @override
  String get tableName => 'jornadas';

  TextColumn get id => text()();
  TextColumn get rutaAcopioId => text().references(
        RutasAcopio,
        #id,
        onDelete: KeyAction.restrict,
      )();
  TextColumn get centroAcopioId => text().references(
        CentrosAcopio,
        #id,
        onDelete: KeyAction.restrict,
      )();
  TextColumn get recolectorId => text().references(
        Recolectores,
        #id,
        onDelete: KeyAction.restrict,
      )();
  DateTimeColumn get fechaJornada => dateTime()();
  TextColumn get turno => text().withDefault(const Constant('Madrugada'))();
  TextColumn get estadoJornada =>
      text().withDefault(const Constant('ABIERTA'))();
  TextColumn get observaciones => text().withDefault(const Constant(''))();
  TextColumn get estadoSync => text().withDefault(const Constant('PENDIENTE'))();
  DateTimeColumn get fechaCreacion =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get fechaActualizacion =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProductorRow')
class Productores extends Table {
  @override
  String get tableName => 'productores';

  TextColumn get id => text()();
  TextColumn get rutaAcopioId => text().references(
        RutasAcopio,
        #id,
        onDelete: KeyAction.restrict,
      )();
  TextColumn get codigoProductor => text().unique()();
  TextColumn get nombreCompleto => text()();
  TextColumn get documentoIdentidad => text()();
  TextColumn get telefono => text().withDefault(const Constant(''))();
  TextColumn get comunidad => text()();
  TextColumn get estadoSync => text().withDefault(const Constant('PENDIENTE'))();
  TextColumn get remoteId => text().nullable()();
  IntColumn get syncStatus =>
      intEnum<SyncStatus>().withDefault(const Constant(1))();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get fechaCreacion =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get fechaActualizacion =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EntregaLecheRow')
class EntregasLeche extends Table {
  @override
  String get tableName => 'entregas_leche';

  TextColumn get id => text()();
  // Relación N:M Jornada–Productor materializada mediante EntregaLeche.
  TextColumn get jornadaId => text().references(
        Jornadas,
        #id,
        onDelete: KeyAction.restrict,
      )();
  TextColumn get productorId => text().references(
        Productores,
        #id,
        onDelete: KeyAction.restrict,
      )();
  TextColumn get recolectorId => text().references(
        Recolectores,
        #id,
        onDelete: KeyAction.restrict,
      )();
  TextColumn get codigoLoteTrazabilidad => text().unique()();
  DateTimeColumn get fechaHoraEntrega => dateTime()();
  RealColumn get cantidadLitros => real()();
  TextColumn get tipoEnvase => text()();
  // Clasificación operativa de la leche (distinta de estadoSync).
  TextColumn get estadoOperativo =>
      text().withDefault(const Constant('REGISTRADA'))();
  TextColumn get observaciones => text().withDefault(const Constant(''))();
  TextColumn get estadoSync => text().withDefault(const Constant('PENDIENTE'))();
  TextColumn get remoteId => text().nullable()();
  IntColumn get syncStatus =>
      intEnum<SyncStatus>().withDefault(const Constant(1))();
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get fechaCreacion =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get fechaActualizacion =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ControlCalidadRow')
class ControlesCalidad extends Table {
  @override
  String get tableName => 'controles_calidad';

  TextColumn get id => text()();
  // Composición 1 a 0..* (Actividad 3): se elimina en cascada con EntregaLeche.
  TextColumn get entregaLecheId => text().references(
        EntregasLeche,
        #id,
        onDelete: KeyAction.cascade,
      )();
  RealColumn get temperaturaCelsius => real()();
  BoolColumn get pruebaAlcoholAprobada => boolean()();
  RealColumn get densidad => real()();
  TextColumn get motivoRechazo => text().nullable()();
  TextColumn get observaciones => text().withDefault(const Constant(''))();
  DateTimeColumn get fechaEvaluacion => dateTime()();
  TextColumn get estadoSync => text().withDefault(const Constant('PENDIENTE'))();
  DateTimeColumn get fechaCreacion =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get fechaActualizacion =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Clase de asociación N:M conservada de Actividad 3 (EntregaLeche <-> CentroAcopio).
@DataClassName('DetalleRecepcionPlantaRow')
class DetallesRecepcionPlanta extends Table {
  @override
  String get tableName => 'detalles_recepcion_planta';

  TextColumn get id => text()();
  TextColumn get entregaLecheId => text().references(
        EntregasLeche,
        #id,
        onDelete: KeyAction.cascade,
      )();
  TextColumn get centroAcopioId => text().references(
        CentrosAcopio,
        #id,
        onDelete: KeyAction.restrict,
      )();
  DateTimeColumn get fechaRecepcion => dateTime()();
  RealColumn get litrosConfirmados => real()();
  RealColumn get temperaturaRecepcionC => real()();
  TextColumn get numeroTanqueDestino => text()();
  TextColumn get estadoRecepcion =>
      text().withDefault(const Constant('Recibido'))();
  TextColumn get estadoSync => text().withDefault(const Constant('PENDIENTE'))();
  DateTimeColumn get fechaCreacion =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get fechaActualizacion =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TarjetaVerificacionRow')
class TarjetasVerificacionCalidad extends Table {
  @override
  String get tableName => 'tarjetas_verificacion_calidad';

  TextColumn get id => text()();
  TextColumn get categoria => text()();
  TextColumn get pregunta => text()();
  TextColumn get pista => text()();
  TextColumn get respuestaOficial => text()();
  TextColumn get explicacionCampo => text()();
  TextColumn get fuente => text().withDefault(const Constant(
      'Ejemplo de demostración configurable (pendiente de validar con protocolo oficial del centro)'))();
  BoolColumn get esEjemploDemostracion =>
      boolean().withDefault(const Constant(true))();
  IntColumn get nivelDominio => integer().withDefault(const Constant(0))();
  IntColumn get vecesRepasada => integer().withDefault(const Constant(0))();
  IntColumn get vecesOlvidada => integer().withDefault(const Constant(0))();
  DateTimeColumn get ultimoRepasoUtc => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HistorialVerificacionRow')
class HistorialVerificacionCalidad extends Table {
  @override
  String get tableName => 'historial_verificacion_calidad';

  TextColumn get id => text()();
  TextColumn get tarjetaId => text().references(
        TarjetasVerificacionCalidad,
        #id,
        onDelete: KeyAction.cascade,
      )();
  TextColumn get respuestaUsuario => text()();
  TextColumn get autoevaluacion => text()();
  DateTimeColumn get fechaUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  CentrosAcopio,
  RutasAcopio,
  Recolectores,
  Jornadas,
  Productores,
  EntregasLeche,
  ControlesCalidad,
  DetallesRecepcionPlanta,
  TarjetasVerificacionCalidad,
  HistorialVerificacionCalidad,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_entregas_lote '
            'ON entregas_leche (codigo_lote_trazabilidad);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_entregas_sync '
            'ON entregas_leche (estado_sync, sync_status, is_deleted);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_entregas_updated_ms '
            'ON entregas_leche (updated_at_ms);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_entregas_estado_op '
            'ON entregas_leche (estado_operativo);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_entregas_jornada '
            'ON entregas_leche (jornada_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_productores_codigo '
            'ON productores (codigo_productor);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_controles_entrega '
            'ON controles_calidad (entrega_leche_id);',
          );
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(productores, productores.remoteId);
            await m.addColumn(productores, productores.syncStatus);
            await m.addColumn(productores, productores.updatedAtMs);
            await m.addColumn(productores, productores.isDeleted);
            await m.addColumn(entregasLeche, entregasLeche.remoteId);
            await m.addColumn(entregasLeche, entregasLeche.syncStatus);
            await m.addColumn(entregasLeche, entregasLeche.updatedAtMs);
            await m.addColumn(entregasLeche, entregasLeche.isDeleted);
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_entregas_updated_ms '
              'ON entregas_leche (updated_at_ms);',
            );
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS hatos_fincas (
              productor_id TEXT PRIMARY KEY REFERENCES productores(id) ON DELETE CASCADE,
              raza_predominante TEXT NOT NULL DEFAULT 'Holstein',
              total_cabezas INTEGER NOT NULL DEFAULT 18,
              vacas_ordeno INTEGER NOT NULL DEFAULT 12,
              promedio_litros_vaca REAL NOT NULL DEFAULT 11.5,
              estado_sanitario TEXT NOT NULL DEFAULT 'Sano · Libre de Mastitis'
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS bitacora_queseria (
              id TEXT PRIMARY KEY,
              fecha_utc INTEGER NOT NULL,
              producto_nombre TEXT NOT NULL,
              litros_usados REAL NOT NULL,
              cantidad_obtenida REAL NOT NULL,
              unidad TEXT NOT NULL,
              ingreso_bruto_bs REAL NOT NULL,
              costo_insumos_bs REAL NOT NULL,
              ganancia_neta_bs REAL NOT NULL,
              ganancia_extra_bs REAL NOT NULL,
              estado_sync TEXT NOT NULL DEFAULT 'PENDIENTE'
            );
          ''');
          await DatabaseSeeder.seedIfNeeded(this);
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationSupportDirectory();
    final file = File(p.join(dbFolder.path, 'lactoruta_tarija.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
