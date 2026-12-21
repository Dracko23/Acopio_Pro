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
  TextColumn get estadoSync =>
      text().withDefault(const Constant('PENDIENTE'))();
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
  TextColumn get estadoSync =>
      text().withDefault(const Constant('PENDIENTE'))();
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
  TextColumn get estadoSync =>
      text().withDefault(const Constant('PENDIENTE'))();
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
  TextColumn get estadoSync =>
      text().withDefault(const Constant('PENDIENTE'))();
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
  TextColumn get estadoSync =>
      text().withDefault(const Constant('PENDIENTE'))();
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
  TextColumn get origenOrdenoId => text().nullable()();
  DateTimeColumn get fechaHoraEntrega => dateTime()();
  RealColumn get cantidadLitros => real()();
  TextColumn get tipoEnvase => text()();
  // Clasificación operativa de la leche (distinta de estadoSync).
  TextColumn get estadoOperativo =>
      text().withDefault(const Constant('REGISTRADA'))();
  TextColumn get observaciones => text().withDefault(const Constant(''))();
  TextColumn get estadoSync =>
      text().withDefault(const Constant('PENDIENTE'))();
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

/// Declaración del productor: aún no acredita recepción ni genera deuda.
@DataClassName('EntregaDeclaradaRow')
class EntregasDeclaradas extends Table {
  @override
  String get tableName => 'entregas_declaradas';

  TextColumn get id => text()();
  TextColumn get productorId => text().references(
        Productores,
        #id,
        onDelete: KeyAction.restrict,
      )();
  TextColumn get compradorNombre => text().nullable()();
  TextColumn get origenOrdenoId => text().nullable()();
  DateTimeColumn get fechaHoraUtc => dateTime()();
  RealColumn get litros => real()();
  RealColumn get precioPactadoBs => real().nullable()();
  TextColumn get estado => text().withDefault(const Constant('DECLARADA'))();
  TextColumn get observaciones => text().withDefault(const Constant(''))();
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
  TextColumn get estadoSync =>
      text().withDefault(const Constant('PENDIENTE'))();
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
  TextColumn get estadoSync =>
      text().withDefault(const Constant('PENDIENTE'))();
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
  EntregasDeclaradas,
  ControlesCalidad,
  DetallesRecepcionPlanta,
  TarjetasVerificacionCalidad,
  HistorialVerificacionCalidad,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase({bool seedDemoData = false})
      : _seedDemoData = seedDemoData,
        super(_openConnection());

  AppDatabase.forTesting(super.executor, {bool seedDemoData = true})
      : _seedDemoData = seedDemoData;

  final bool _seedDemoData;

  @override
  int get schemaVersion => 5;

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
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_entregas_declaradas_prod_fecha '
            'ON entregas_declaradas (productor_id, fecha_hora_utc DESC);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_entregas_declaradas_ordeno '
            'ON entregas_declaradas (origen_ordeno_id) '
            'WHERE origen_ordeno_id IS NOT NULL;',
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
          if (from < 3) {
            await m.addColumn(entregasLeche, entregasLeche.origenOrdenoId);
          }
          if (from < 4) {
            await m.createTable(entregasDeclaradas);
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_entregas_declaradas_prod_fecha '
              'ON entregas_declaradas (productor_id, fecha_hora_utc DESC);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_entregas_declaradas_ordeno '
              'ON entregas_declaradas (origen_ordeno_id) '
              'WHERE origen_ordeno_id IS NOT NULL;',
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
              estado_sanitario TEXT NOT NULL DEFAULT 'Sin evaluación registrada'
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
          await customStatement('''
            CREATE TABLE IF NOT EXISTS perfiles_usuario (
              id TEXT PRIMARY KEY,
              perfil_activo TEXT NOT NULL DEFAULT 'productor',
              modo_operacion TEXT NOT NULL DEFAULT 'demo',
              productor_activo_id TEXT,
              actualizado_ms INTEGER NOT NULL
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS catalogo_compradores_tarifas (
              id TEXT PRIMARY KEY,
              nombre TEXT NOT NULL,
              tarifa_referencia_bs REAL NOT NULL,
              criterios_calidad TEXT NOT NULL,
              nota_validacion TEXT NOT NULL,
              activo INTEGER NOT NULL DEFAULT 1,
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS animales_hato (
              id TEXT PRIMARY KEY,
              productor_id TEXT NOT NULL REFERENCES productores(id) ON DELETE CASCADE,
              codigo_identificacion TEXT NOT NULL,
              nombre TEXT NOT NULL,
              raza TEXT NOT NULL,
              fecha_nacimiento_utc INTEGER NOT NULL,
              estado_productivo TEXT NOT NULL,
              produccion_individual_litros REAL,
              total_partos INTEGER NOT NULL DEFAULT 0,
              notas TEXT NOT NULL DEFAULT '',
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS eventos_sanitarios (
              id TEXT PRIMARY KEY,
              animal_id TEXT NOT NULL REFERENCES animales_hato(id) ON DELETE CASCADE,
              productor_id TEXT NOT NULL REFERENCES productores(id) ON DELETE CASCADE,
              tipo TEXT NOT NULL,
              fecha_utc INTEGER NOT NULL,
              proximo_evento_utc INTEGER,
              descripcion TEXT NOT NULL,
              realizado INTEGER NOT NULL DEFAULT 1,
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS registros_ordeno (
              id TEXT PRIMARY KEY,
              productor_id TEXT NOT NULL REFERENCES productores(id) ON DELETE CASCADE,
              fecha_utc INTEGER NOT NULL,
              turno TEXT NOT NULL,
              litros REAL NOT NULL,
              vacas_en_ordeno INTEGER NOT NULL,
              destino TEXT NOT NULL,
              observaciones TEXT NOT NULL DEFAULT '',
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS gastos_ganaderos (
              id TEXT PRIMARY KEY,
              productor_id TEXT NOT NULL REFERENCES productores(id) ON DELETE CASCADE,
              fecha_utc INTEGER NOT NULL,
              categoria TEXT NOT NULL,
              descripcion TEXT NOT NULL,
              monto_bs REAL NOT NULL,
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS liquidaciones_entregas (
              id TEXT PRIMARY KEY,
              entrega_id TEXT NOT NULL,
              productor_id TEXT NOT NULL REFERENCES productores(id) ON DELETE CASCADE,
              comprador_id TEXT NOT NULL REFERENCES catalogo_compradores_tarifas(id),
              comprador_nombre TEXT NOT NULL,
              fecha_entrega_utc INTEGER NOT NULL,
              litros REAL NOT NULL,
              precio_pactado_bs REAL NOT NULL,
              descuentos_bs REAL NOT NULL DEFAULT 0,
              total_esperado_bs REAL NOT NULL,
              estado TEXT NOT NULL DEFAULT 'PENDIENTE_LIQUIDACION',
              comprobante_local TEXT NOT NULL DEFAULT '',
              observaciones TEXT NOT NULL DEFAULT '',
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS movimientos_pago (
              id TEXT PRIMARY KEY,
              liquidacion_id TEXT NOT NULL REFERENCES liquidaciones_entregas(id) ON DELETE CASCADE,
              fecha_pago_utc INTEGER NOT NULL,
              monto_bs REAL NOT NULL,
              metodo_pago TEXT NOT NULL,
              referencia_comprobante TEXT NOT NULL,
              registrado_por_perfil TEXT NOT NULL,
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS elaboraciones_queseria (
              id TEXT PRIMARY KEY,
              fecha_utc INTEGER NOT NULL,
              producto TEXT NOT NULL,
              litros_leche_usados REAL NOT NULL,
              cantidad_obtenida REAL NOT NULL,
              unidad TEXT NOT NULL,
              costo_leche_bs REAL NOT NULL,
              costo_cuajo_cultivos_bs REAL NOT NULL,
              costo_sal_ingredientes_bs REAL NOT NULL,
              costo_envases_bs REAL NOT NULL,
              costo_mano_obra_bs REAL NOT NULL,
              costo_energia_gas_bs REAL NOT NULL,
              mermas_cantidad REAL NOT NULL DEFAULT 0,
              inventario_disponible REAL NOT NULL,
              precio_venta_unitario_bs REAL NOT NULL,
              rendimiento_configurado REAL NOT NULL,
              notas TEXT NOT NULL DEFAULT '',
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS visitas_ruta_acopiador (
              id TEXT PRIMARY KEY,
              productor_id TEXT NOT NULL REFERENCES productores(id) ON DELETE CASCADE,
              fecha_llegada_utc INTEGER NOT NULL,
              notas TEXT NOT NULL DEFAULT '',
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_ordeno_prod_fecha ON registros_ordeno (productor_id, fecha_utc);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_gastos_prod_fecha ON gastos_ganaderos (productor_id, fecha_utc);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_liq_prod_estado ON liquidaciones_entregas (productor_id, estado);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_pagos_liq ON movimientos_pago (liquidacion_id);',
          );
          // Tablas V4: Comunidad Rural, Territorio/Clima, Cumplimiento Normativo y Asistente
          await customStatement('''
            CREATE TABLE IF NOT EXISTS comunidad_publicaciones (
              id TEXT PRIMARY KEY,
              titulo TEXT NOT NULL,
              municipio TEXT NOT NULL,
              comunidad TEXT NOT NULL,
              categoria TEXT NOT NULL,
              tipo_explotacion TEXT NOT NULL,
              especie TEXT NOT NULL,
              raza TEXT NOT NULL,
              temporada TEXT NOT NULL,
              problema TEXT NOT NULL,
              solucion_propuesta TEXT NOT NULL,
              resultado_observado TEXT NOT NULL,
              autor_alias TEXT NOT NULL,
              procedencia TEXT NOT NULL,
              votos_utiles INTEGER NOT NULL DEFAULT 0,
              es_favorito INTEGER NOT NULL DEFAULT 0,
              reportada_moderacion INTEGER NOT NULL DEFAULT 0,
              motivo_reporte TEXT NOT NULL DEFAULT '',
              es_oculta_por_moderacion INTEGER NOT NULL DEFAULT 0,
              fecha_utc INTEGER NOT NULL,
              foto_referencia TEXT NOT NULL DEFAULT '',
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS comunidad_respuestas (
              id TEXT PRIMARY KEY,
              publicacion_id TEXT NOT NULL REFERENCES comunidad_publicaciones(id) ON DELETE CASCADE,
              autor_alias TEXT NOT NULL,
              procedencia TEXT NOT NULL,
              contenido TEXT NOT NULL,
              fecha_utc INTEGER NOT NULL,
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS recursos_predio (
              id TEXT PRIMARY KEY,
              productor_id TEXT NOT NULL REFERENCES productores(id) ON DELETE CASCADE,
              municipio TEXT NOT NULL,
              comunidad TEXT NOT NULL,
              area_productiva_ha REAL NOT NULL,
              fuente_agua TEXT NOT NULL,
              estado_agua TEXT NOT NULL,
              dias_reserva_forraje INTEGER NOT NULL,
              cultivos_forraje TEXT NOT NULL,
              reservas_alimento_kg REAL NOT NULL,
              costo_diesel_transporte_bs_mes REAL NOT NULL,
              fecha_utc INTEGER NOT NULL,
              notas TEXT NOT NULL DEFAULT '',
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS incidencias_climaticas (
              id TEXT PRIMARY KEY,
              productor_id TEXT NOT NULL REFERENCES productores(id) ON DELETE CASCADE,
              municipio TEXT NOT NULL,
              tipo TEXT NOT NULL,
              origen TEXT NOT NULL,
              descripcion TEXT NOT NULL,
              perdida_estimada_bs REAL NOT NULL DEFAULT 0,
              fecha_evento_utc INTEGER NOT NULL,
              vigente INTEGER NOT NULL DEFAULT 1,
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS documentos_cumplimiento (
              id TEXT PRIMARY KEY,
              productor_id TEXT NOT NULL REFERENCES productores(id) ON DELETE CASCADE,
              tipo_documento TEXT NOT NULL,
              codigo_referencia TEXT NOT NULL,
              autoridad TEXT NOT NULL,
              estado_declarado TEXT NOT NULL,
              fecha_emision_utc INTEGER NOT NULL,
              fecha_vencimiento_utc INTEGER,
              observaciones TEXT NOT NULL DEFAULT '',
              es_demo INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS preferencias_asistente (
              id TEXT PRIMARY KEY,
              consentimiento_analitica INTEGER NOT NULL DEFAULT 0,
              actualizado_ms INTEGER NOT NULL
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS noticias_agro_cache (
              id TEXT PRIMARY KEY NOT NULL,
              payload TEXT NOT NULL,
              actualizado_ms INTEGER NOT NULL
            );
          ''');
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_comunidad_cat_mun ON comunidad_publicaciones (categoria, municipio);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_comunidad_resp_pub ON comunidad_respuestas (publicacion_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_recursos_prod ON recursos_predio (productor_id, fecha_utc);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_docs_prod ON documentos_cumplimiento (productor_id);',
          );
          await customStatement('''
            CREATE TABLE IF NOT EXISTS reparto_recepcion (
              entrega_id TEXT PRIMARY KEY REFERENCES entregas_leche(id),
              declaracion_id TEXT UNIQUE REFERENCES entregas_declaradas(id),
              rechazados REAL NOT NULL CHECK(rechazados>=0)
            )''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS uso_ordeno (
              elaboracion_id TEXT PRIMARY KEY REFERENCES elaboraciones_queseria(id),
              ordeno_id TEXT NOT NULL REFERENCES registros_ordeno(id)
            )''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS ventas_lote (
              id TEXT PRIMARY KEY, elaboracion_id TEXT NOT NULL REFERENCES elaboraciones_queseria(id),
              fecha_ms INTEGER NOT NULL, cantidad REAL NOT NULL, precio_bs REAL NOT NULL
            )''');
          await customStatement('''CREATE TABLE IF NOT EXISTS destinos_leche(
           id TEXT PRIMARY KEY, ordeno_id TEXT NOT NULL REFERENCES registros_ordeno(id),
           tipo TEXT NOT NULL, litros REAL NOT NULL CHECK(litros>0),detalle TEXT NOT NULL,
           importe_cent INTEGER NOT NULL CHECK(importe_cent>=0),fecha_ms INTEGER NOT NULL,
           UNIQUE(ordeno_id,tipo,detalle COLLATE NOCASE))''');
          await customStatement('''
            CREATE TEMP VIEW IF NOT EXISTS saldo_ordeno AS
            SELECT o.*, o.litros
             - COALESCE((SELECT SUM(d.litros) FROM entregas_declaradas d
                 WHERE d.origen_ordeno_id=o.id AND d.estado='DECLARADA' AND d.is_deleted=0),0)
             - COALESCE((SELECT SUM(e.cantidad_litros) FROM entregas_leche e
                 LEFT JOIN reparto_recepcion r ON r.entrega_id=e.id
                 WHERE e.origen_ordeno_id=o.id AND e.is_deleted=0 AND r.declaracion_id IS NULL),0)
             - COALESCE((SELECT SUM(q.litros_leche_usados) FROM elaboraciones_queseria q
                 JOIN uso_ordeno u ON u.elaboracion_id=q.id WHERE u.ordeno_id=o.id),0)
              - COALESCE((SELECT SUM(d.litros) FROM destinos_leche d WHERE d.ordeno_id=o.id),0)
              AS disponible FROM registros_ordeno o''');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_uso_leche ON uso_ordeno(ordeno_id)');
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_liq_entrega ON liquidaciones_entregas(entrega_id)');
          await customStatement(
              'CREATE TABLE IF NOT EXISTS evidencias_locales(clave TEXT PRIMARY KEY, foto BLOB NOT NULL)');
          await customStatement(
              'CREATE TABLE IF NOT EXISTS vinculo_jornada(id INTEGER PRIMARY KEY CHECK(id=1), identidad TEXT NOT NULL)');
          await customStatement(
              'CREATE TABLE IF NOT EXISTS revisiones_jornada(clave TEXT PRIMARY KEY,revision INTEGER NOT NULL,datos TEXT NOT NULL)');
          await customStatement(
              'CREATE TABLE IF NOT EXISTS cola_fotos(clave TEXT PRIMARY KEY, revision INTEGER NOT NULL DEFAULT 0, pendiente INTEGER NOT NULL DEFAULT 1)');
          await customStatement(
              'INSERT OR IGNORE INTO cola_fotos(clave) SELECT clave FROM evidencias_locales');
          await customStatement(
              '''CREATE TRIGGER IF NOT EXISTS nueva_foto AFTER INSERT ON evidencias_locales BEGIN
 INSERT INTO cola_fotos(clave) VALUES(NEW.clave) ON CONFLICT(clave) DO UPDATE SET pendiente=1;
 END''');
          await customStatement('''CREATE TABLE IF NOT EXISTS agenda_campo(
 id TEXT PRIMARY KEY,productor_id TEXT NOT NULL REFERENCES productores(id),
 tipo TEXT NOT NULL,titulo TEXT NOT NULL,fecha_ms INTEGER NOT NULL,importe_cent INTEGER NOT NULL DEFAULT 0,
 hecho INTEGER NOT NULL DEFAULT 0,aviso INTEGER NOT NULL DEFAULT 0,liquidacion_id TEXT REFERENCES liquidaciones_entregas(id),
 UNIQUE(productor_id,titulo,fecha_ms,tipo))''');
          await customStatement(
              '''CREATE TABLE IF NOT EXISTS notas_privadas_hato(
 id TEXT PRIMARY KEY, animal_id TEXT NOT NULL REFERENCES animales_hato(id) ON DELETE CASCADE,
 fecha_ms INTEGER NOT NULL, texto TEXT NOT NULL, imagen BLOB)''');
          const mediciones = '''CREATE TABLE IF NOT EXISTS mediciones_hato(
 id TEXT PRIMARY KEY,animal_id TEXT NOT NULL REFERENCES animales_hato(id) ON DELETE CASCADE,
 fecha_ms INTEGER NOT NULL,litros REAL NOT NULL CHECK(litros>=0),UNIQUE(animal_id,fecha_ms))''';
          await customStatement(mediciones);
          final esquema = await customSelect(
                  "SELECT sql FROM sqlite_master WHERE type='table' AND name='mediciones_hato'")
              .getSingle();
          if (esquema.read<String>('sql').contains('CHECK(litros>0)')) {
            await transaction(() async {
              await customStatement(
                  'ALTER TABLE mediciones_hato RENAME TO mediciones_previas');
              await customStatement(mediciones);
              await customStatement(
                  'INSERT INTO mediciones_hato SELECT * FROM mediciones_previas');
              await customStatement('DROP TABLE mediciones_previas');
            });
          }
          await customStatement('''CREATE TABLE IF NOT EXISTS finca_lote(
 elaboracion_id TEXT PRIMARY KEY REFERENCES elaboraciones_queseria(id),productor_id TEXT NOT NULL REFERENCES productores(id))''');
          await customStatement(
              '''INSERT OR IGNORE INTO finca_lote SELECT u.elaboracion_id,o.productor_id FROM uso_ordeno u JOIN registros_ordeno o ON o.id=u.ordeno_id''');
          await customStatement('''CREATE TABLE IF NOT EXISTS cobros_venta(
 venta_id TEXT PRIMARY KEY REFERENCES ventas_lote(id),fecha_ms INTEGER NOT NULL, importe_cent INTEGER NOT NULL CHECK(importe_cent>0))''');
          await customStatement(
              '''CREATE TABLE IF NOT EXISTS decisiones_entrega(
 id INTEGER PRIMARY KEY, productor_id TEXT NOT NULL REFERENCES productores(id),
 fecha_ms INTEGER NOT NULL,local TEXT NOT NULL,remota TEXT NOT NULL,uso_local INTEGER NOT NULL)''');
          await customStatement('''CREATE TABLE IF NOT EXISTS red_campo(
            id TEXT PRIMARY KEY REFERENCES comunidad_publicaciones(id) ON DELETE CASCADE,
            tema TEXT NOT NULL, departamento TEXT NOT NULL, org TEXT, propio INTEGER NOT NULL,
            formato TEXT, archivo BLOB, lat REAL, lon REAL, util INTEGER NOT NULL DEFAULT 0,
            CHECK(archivo IS NULL OR length(archivo)<=12582912))''');
          await customStatement('''CREATE TABLE IF NOT EXISTS video_campo(
            id TEXT NOT NULL REFERENCES red_campo(id) ON DELETE CASCADE,
            parte INTEGER NOT NULL, datos BLOB NOT NULL, PRIMARY KEY(id,parte))''');
          await customStatement('''CREATE TABLE IF NOT EXISTS red_cola(
            id TEXT PRIMARY KEY, publicacion TEXT NOT NULL, org TEXT NOT NULL, datos TEXT NOT NULL)''');
          await customStatement(
              'CREATE TABLE IF NOT EXISTS red_enviados(id TEXT PRIMARY KEY)');
          await customStatement(
              'CREATE TABLE IF NOT EXISTS red_avance(org TEXT PRIMARY KEY, ultimo INTEGER NOT NULL)');
          await customStatement(
              'CREATE TABLE IF NOT EXISTS red_denuncias(id TEXT PRIMARY KEY, publicacion TEXT NOT NULL, motivo TEXT NOT NULL)');
          await customStatement(
              'CREATE TABLE IF NOT EXISTS lugares_campo(id TEXT PRIMARY KEY, nombre TEXT NOT NULL, tipo TEXT NOT NULL, lat REAL NOT NULL, lon REAL NOT NULL)');
          await customStatement(
              'CREATE TABLE IF NOT EXISTS zonas_campo(zona INTEGER PRIMARY KEY, datos TEXT NOT NULL, fecha INTEGER NOT NULL)');
          await customStatement(
              '''CREATE TABLE IF NOT EXISTS ficha_privada_animal(
             animal TEXT PRIMARY KEY REFERENCES animales_hato(id) ON DELETE CASCADE,
             sexo TEXT NOT NULL, exacta INTEGER NOT NULL)''');
          await customStatement('''CREATE TABLE IF NOT EXISTS equipo_campo(
             id TEXT PRIMARY KEY, finca TEXT NOT NULL REFERENCES productores(id) ON DELETE CASCADE,
             tipo TEXT NOT NULL, nombre TEXT NOT NULL, detalle TEXT NOT NULL, telefono TEXT NOT NULL,
             activo INTEGER NOT NULL DEFAULT 1, UNIQUE(finca,tipo,nombre COLLATE NOCASE))''');
          await customStatement('''CREATE TABLE IF NOT EXISTS notas_audio(
             clave TEXT PRIMARY KEY, audio BLOB NOT NULL CHECK(length(audio) BETWEEN 100 AND 500000))''');
          await customStatement('''CREATE TABLE IF NOT EXISTS trabajo_campo(
            id TEXT PRIMARY KEY,finca TEXT NOT NULL,tipo TEXT NOT NULL,nombre TEXT NOT NULL,
            fecha INTEGER NOT NULL,segundos INTEGER NOT NULL,metros REAL NOT NULL,puntos TEXT NOT NULL,finalizado INTEGER NOT NULL)''');
          await customStatement('''CREATE TABLE IF NOT EXISTS borradores_campo(
            clave TEXT PRIMARY KEY,datos TEXT NOT NULL,actualizado INTEGER NOT NULL)''');
          await customStatement('''CREATE TABLE IF NOT EXISTS bitacora_ordeno (
          id INTEGER PRIMARY KEY, ordeno_id TEXT NOT NULL, productor_id TEXT NOT NULL, accion TEXT NOT NULL,
          fecha_ms INTEGER NOT NULL, anterior TEXT NOT NULL, litros_nuevos REAL)''');
          if (_seedDemoData) await DatabaseSeeder.seedIfNeeded(this);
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
