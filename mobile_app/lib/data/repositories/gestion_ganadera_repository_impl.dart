import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/ganaderia_models.dart';
import '../../domain/models/declaracion_entrega_model.dart';
import '../../domain/models/perfil_usuario.dart';
import '../../domain/repositories/gestion_ganadera_repository.dart';
import '../../domain/usecases/domain_validation_exception.dart';
import '../../domain/usecases/ganaderia/gestion_ganadera_usecases.dart';
import '../local/app_database.dart';
import 'borradores.dart';
import '../local/v3_demo_seeder.dart';

/// Implementación SQLite offline-first de [GestionGanaderaRepository].
///
/// Aplica reglas puras de [GestionGanaderaUseCases], garantiza inmutabilidad de
/// tarifas ya pactadas en liquidaciones y separa estrictamente Modo DEMO y Real.
class GestionGanaderaRepositoryImpl implements GestionGanaderaRepository {
  GestionGanaderaRepositoryImpl({required AppDatabase database})
      : _db = database;

  final AppDatabase _db;
  static const _uuid = Uuid();

  @override
  Future<ConfiguracionPerfilModel> getConfiguracionPerfil() async {
    final row = await _db
        .customSelect(
          "SELECT perfil_activo, modo_operacion, productor_activo_id "
          "FROM perfiles_usuario WHERE id = 'default'",
        )
        .getSingleOrNull();
    if (row == null) {
      return const ConfiguracionPerfilModel(
        perfilActivo: PerfilUsuario.productor,
        modoOperacion: ModoOperacion.real,
      );
    }
    return ConfiguracionPerfilModel(
      perfilActivo: PerfilUsuario.fromCodigo(row.read<String>('perfil_activo')),
      modoOperacion:
          ModoOperacion.fromCodigo(row.read<String>('modo_operacion')),
      productorActivoId: row.readNullable<String>('productor_activo_id'),
    );
  }

  @override
  Future<void> guardarConfiguracionPerfil({
    required PerfilUsuario perfil,
    required ModoOperacion modo,
    String? productorActivoId,
  }) async {
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    await _db.customInsert(
      'INSERT INTO perfiles_usuario '
      '(id, perfil_activo, modo_operacion, productor_activo_id, actualizado_ms) '
      'VALUES (?, ?, ?, ?, ?) '
      'ON CONFLICT(id) DO UPDATE SET '
      'perfil_activo = excluded.perfil_activo, '
      'modo_operacion = excluded.modo_operacion, '
      'productor_activo_id = COALESCE(excluded.productor_activo_id, perfiles_usuario.productor_activo_id), '
      'actualizado_ms = excluded.actualizado_ms',
      variables: [
        Variable.withString('default'),
        Variable.withString(perfil.codigo),
        Variable.withString(modo.codigo),
        productorActivoId == null
            ? const Variable<Object>(null)
            : Variable.withString(productorActivoId),
        Variable.withInt(nowMs),
      ],
    );
  }

  @override
  Future<void> activarModoRealLimpio() async {
    final cfg = await getConfiguracionPerfil();
    await _db.transaction(() async {
      await _db
          .customStatement('DELETE FROM movimientos_pago WHERE es_demo = 1');
      await _db.customStatement(
          'DELETE FROM liquidaciones_entregas WHERE es_demo = 1');
      await _db
          .customStatement('DELETE FROM gastos_ganaderos WHERE es_demo = 1');
      await _db
          .customStatement('DELETE FROM registros_ordeno WHERE es_demo = 1');
      await _db
          .customStatement('DELETE FROM eventos_sanitarios WHERE es_demo = 1');
      await _db.customStatement('DELETE FROM animales_hato WHERE es_demo = 1');
      await _db.customStatement(
          'DELETE FROM elaboraciones_queseria WHERE es_demo = 1');
      await _db.customStatement(
          'DELETE FROM visitas_ruta_acopiador WHERE es_demo = 1');
      await _db.customStatement(
          'DELETE FROM comunidad_respuestas WHERE es_demo = 1');
      await _db.customStatement(
          'DELETE FROM comunidad_publicaciones WHERE es_demo = 1');
      await _db.customStatement(
          'DELETE FROM incidencias_climaticas WHERE es_demo = 1');
      await _db
          .customStatement('DELETE FROM recursos_predio WHERE es_demo = 1');
      await _db.customStatement(
          'DELETE FROM documentos_cumplimiento WHERE es_demo = 1');
    });
    await guardarConfiguracionPerfil(
      perfil: cfg.perfilActivo,
      modo: ModoOperacion.real,
      productorActivoId: cfg.productorActivoId,
    );
  }

  @override
  Future<void> cargarDatosDemoTarija() async {
    final cfg = await getConfiguracionPerfil();
    await V3DemoSeeder.sembrarDatosDemoOperativos(_db);
    await guardarConfiguracionPerfil(
      perfil: cfg.perfilActivo,
      modo: ModoOperacion.demo,
      productorActivoId: cfg.productorActivoId,
    );
  }

  @override
  Future<List<CatalogoCompradorModel>> getCompradores() async {
    final rows = await _db
        .customSelect(
          'SELECT id, nombre, tarifa_referencia_bs, criterios_calidad, nota_validacion, activo, es_demo '
          'FROM catalogo_compradores_tarifas WHERE activo = 1 ORDER BY nombre ASC',
        )
        .get();
    return rows.map((r) {
      List<String> criterios = const [];
      try {
        final decoded = jsonDecode(r.read<String>('criterios_calidad'));
        if (decoded is List) {
          criterios = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
      return CatalogoCompradorModel(
        id: r.read<String>('id'),
        nombre: r.read<String>('nombre'),
        tarifaReferenciaBs: r.read<double>('tarifa_referencia_bs'),
        criteriosCalidad: criterios,
        notaValidacion: r.read<String>('nota_validacion'),
        activo: r.read<int>('activo') == 1,
        esDemo: r.read<int>('es_demo') == 1,
      );
    }).toList();
  }

  @override
  Future<void> actualizarTarifaComprador({
    required String compradorId,
    required double nuevaTarifaBs,
    required List<String> criteriosCalidad,
  }) async {
    if (nuevaTarifaBs <= 0) {
      throw const DomainValidationException(
          'La tarifa del comprador debe ser mayor a Bs 0.');
    }
    // Solo afecta el catálogo futuro; las liquidaciones existentes conservan su precio_pactado_bs.
    await _db.customUpdate(
      'UPDATE catalogo_compradores_tarifas '
      'SET tarifa_referencia_bs = ?, criterios_calidad = ? '
      'WHERE id = ?',
      variables: [
        Variable.withReal(nuevaTarifaBs),
        Variable.withString(jsonEncode(criteriosCalidad)),
        Variable.withString(compradorId),
      ],
    );
  }

  @override
  Future<List<RegistroOrdenoModel>> getRegistrosOrdeno({
    String? productorId,
  }) async {
    final query = productorId == null
        ? 'SELECT * FROM saldo_ordeno ORDER BY fecha_utc DESC'
        : 'SELECT * FROM saldo_ordeno WHERE productor_id = ? ORDER BY fecha_utc DESC';
    final rows = await _db
        .customSelect(
          query,
          variables:
              productorId == null ? [] : [Variable.withString(productorId)],
        )
        .get();
    return rows
        .map(
          (r) => RegistroOrdenoModel(
            id: r.read<String>('id'),
            productorId: r.read<String>('productor_id'),
            fechaUtc: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('fecha_utc'),
              isUtc: true,
            ),
            turno: TurnoOrdeno.fromCodigo(r.read<String>('turno')),
            litros: r.read<double>('litros'),
            disponible: r.read<double>('disponible'),
            vacasEnOrdeno: r.read<int>('vacas_en_ordeno'),
            destino: DestinoOrdeno.fromCodigo(r.read<String>('destino')),
            observaciones: r.read<String>('observaciones'),
            esDemo: r.read<int>('es_demo') == 1,
          ),
        )
        .toList();
  }

  @override
  Future<RegistroOrdenoModel> registrarOrdeno({
    required String productorId,
    required DateTime fechaUtc,
    required TurnoOrdeno turno,
    required double litros,
    required int vacasEnOrdeno,
    required DestinoOrdeno destino,
    String observaciones = '',
  }) async {
    return _db.transaction(() async {
      GestionGanaderaUseCases.validarOrdeno(
        litros: litros,
        vacasEnOrdeno: vacasEnOrdeno,
      );
      if (await _db.customSelect(
              'SELECT 1 FROM registros_ordeno WHERE productor_id=? AND fecha_utc=? AND turno=? AND litros=? LIMIT 1',
              variables: [
                Variable.withString(productorId),
                Variable.withInt(fechaUtc.toUtc().millisecondsSinceEpoch),
                Variable.withString(turno.codigo),
                Variable.withReal(litros)
              ]).getSingleOrNull() !=
          null) {
        throw const DomainValidationException('Ya anotaste ese ordeño.');
      }
      final id = _uuid.v4();
      await _db.customInsert(
        'INSERT INTO registros_ordeno '
        '(id, productor_id, fecha_utc, turno, litros, vacas_en_ordeno, destino, observaciones, es_demo) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0)',
        variables: [
          Variable.withString(id),
          Variable.withString(productorId),
          Variable.withInt(fechaUtc.toUtc().millisecondsSinceEpoch),
          Variable.withString(turno.codigo),
          Variable.withReal(litros),
          Variable.withInt(vacasEnOrdeno),
          Variable.withString(destino.codigo),
          Variable.withString(observaciones.trim()),
        ],
      );
      await Borradores(_db).quitar('ordeno/$productorId');
      _notificarOrdenos();
      return RegistroOrdenoModel(
        id: id,
        productorId: productorId,
        fechaUtc: fechaUtc.toUtc(),
        turno: turno,
        litros: litros,
        vacasEnOrdeno: vacasEnOrdeno,
        destino: destino,
        observaciones: observaciones.trim(),
      );
    });
  }

  @override
  Future<List<DeclaracionEntregaModel>> getDeclaracionesEntrega({
    String? productorId,
  }) async {
    final query = _db.select(_db.entregasDeclaradas)
      ..where((row) =>
          row.isDeleted.equals(false) &
          (productorId == null
              ? const Constant(true)
              : row.productorId.equals(productorId)))
      ..orderBy([(row) => OrderingTerm.desc(row.fechaHoraUtc)]);
    final rows = await query.get();
    final links = {
      for (final r in await _db
          .customSelect(
              'SELECT * FROM reparto_recepcion WHERE declaracion_id IS NOT NULL')
          .get())
        r.read<String>('declaracion_id'): r.read<String>('entrega_id')
    };
    return rows
        .map((row) => DeclaracionEntregaModel(
              recepcionId: links[row.id],
              id: row.id,
              productorId: row.productorId,
              compradorNombre: row.compradorNombre,
              origenOrdenoId: row.origenOrdenoId,
              fechaHoraUtc: row.fechaHoraUtc.toUtc(),
              litros: row.litros,
              precioPactadoBs: row.precioPactadoBs,
              estado: row.estado == 'ANULADA'
                  ? EstadoDeclaracionEntrega.anulada
                  : EstadoDeclaracionEntrega.declarada,
              observaciones: row.observaciones,
              fechaCreacionUtc: row.fechaCreacion.toUtc(),
            ))
        .toList();
  }

  @override
  Future<DeclaracionEntregaModel> registrarDeclaracionEntrega({
    required String productorId,
    required DateTime fechaHoraUtc,
    required double litros,
    String? compradorNombre,
    String? origenOrdenoId,
    double? precioPactadoBs,
    String observaciones = '',
  }) async {
    if (productorId.trim().isEmpty) {
      throw const DomainValidationException('Configura una finca primero.');
    }
    if (!litros.isFinite || litros <= 0) {
      throw const DomainValidationException('Ingresa litros mayores a cero.');
    }
    if (precioPactadoBs != null &&
        (!precioPactadoBs.isFinite || precioPactadoBs <= 0)) {
      throw const DomainValidationException(
          'El precio debe ser mayor a Bs 0 o quedar vacío.');
    }

    final comprador = compradorNombre?.trim();
    final normalizedBuyer =
        comprador == null || comprador.isEmpty ? null : comprador;
    final normalizedObs = observaciones.trim();
    final normalizedOrderId =
        origenOrdenoId?.trim().isEmpty ?? true ? null : origenOrdenoId!.trim();

    return _db.transaction(() async {
      final productor = await (_db.select(_db.productores)
            ..where((row) => row.id.equals(productorId)))
          .getSingleOrNull();
      if (productor == null || productor.isDeleted) {
        throw const DomainValidationException(
            'La finca seleccionada ya no está disponible.');
      }

      if (normalizedOrderId != null) {
        final ordeno = await _db.customSelect(
          'SELECT productor_id, disponible AS litros FROM saldo_ordeno WHERE id = ?',
          variables: [Variable.withString(normalizedOrderId)],
        ).getSingleOrNull();
        if (ordeno == null ||
            ordeno.read<String>('productor_id') != productorId) {
          throw const DomainValidationException(
              'El ordeño seleccionado no pertenece a esta finca.');
        }
        const asignado = 0.0;
        final litrosOrdeno = ordeno.read<double>('litros');
        if (litros > litrosOrdeno - asignado + 0.000001) {
          final disponibles =
              (litrosOrdeno - asignado).clamp(0.0, litrosOrdeno);
          throw DomainValidationException(
            'Ese ordeño tiene ${disponibles.toStringAsFixed(1)} L disponibles.',
          );
        }
      }

      final now = DateTime.now().toUtc();
      final id = _uuid.v4();
      if (await _db.customSelect(
              "SELECT 1 FROM entregas_declaradas WHERE productor_id=? AND estado='DECLARADA' AND is_deleted=0 AND fecha_hora_utc=? AND litros=? AND COALESCE(origen_ordeno_id,'')=? AND COALESCE(comprador_nombre,'')=? LIMIT 1",
              variables: [
                Variable.withString(productorId),
                Variable.withInt(fechaHoraUtc.millisecondsSinceEpoch ~/ 1000),
                Variable.withReal(litros),
                Variable.withString(normalizedOrderId ?? ''),
                Variable.withString(normalizedBuyer ?? '')
              ]).getSingleOrNull() !=
          null) {
        throw const DomainValidationException(
            'Ya existe esta declaración para esa fecha y hora.');
      }
      await _db.into(_db.entregasDeclaradas).insert(
            EntregasDeclaradasCompanion.insert(
              id: id,
              productorId: productorId,
              compradorNombre: Value(normalizedBuyer),
              origenOrdenoId: Value(normalizedOrderId),
              fechaHoraUtc: fechaHoraUtc.toUtc(),
              litros: litros,
              precioPactadoBs: Value(precioPactadoBs),
              estado: const Value('DECLARADA'),
              observaciones: Value(normalizedObs),
              syncStatus: const Value(SyncStatus.pendingInsert),
              updatedAtMs: Value(now.millisecondsSinceEpoch),
              isDeleted: const Value(false),
              fechaCreacion: Value(now),
              fechaActualizacion: Value(now),
            ),
          );
      await Borradores(_db).quitar('declaracion/$productorId');
      return DeclaracionEntregaModel(
        id: id,
        productorId: productorId,
        compradorNombre: normalizedBuyer,
        origenOrdenoId: normalizedOrderId,
        fechaHoraUtc: fechaHoraUtc.toUtc(),
        litros: litros,
        precioPactadoBs: precioPactadoBs,
        estado: EstadoDeclaracionEntrega.declarada,
        observaciones: normalizedObs,
        fechaCreacionUtc: now,
      );
    });
  }

  @override
  Future<DeclaracionEntregaModel> actualizarDeclaracionEntrega({
    required String declaracionId,
    required String productorId,
    required DateTime fechaHoraUtc,
    required double litros,
    String? compradorNombre,
    String? origenOrdenoId,
    double? precioPactadoBs,
    String observaciones = '',
  }) async {
    if (!litros.isFinite || litros <= 0) {
      throw const DomainValidationException('Ingresa litros mayores a cero.');
    }
    if (precioPactadoBs != null &&
        (!precioPactadoBs.isFinite || precioPactadoBs <= 0)) {
      throw const DomainValidationException(
          'El precio debe ser mayor a Bs 0 o quedar vacío.');
    }

    final comprador = compradorNombre?.trim();
    final normalizedBuyer =
        comprador == null || comprador.isEmpty ? null : comprador;
    final normalizedObs = observaciones.trim();
    final normalizedOrderId =
        origenOrdenoId?.trim().isEmpty ?? true ? null : origenOrdenoId!.trim();

    return _db.transaction(() async {
      final current = await (_db.select(_db.entregasDeclaradas)
            ..where((row) =>
                row.id.equals(declaracionId) &
                row.productorId.equals(productorId) &
                row.estado.equals('DECLARADA') &
                row.isDeleted.equals(false)))
          .getSingleOrNull();
      await _sinRecepcion(declaracionId);
      if (current == null) {
        throw const DomainValidationException(
            'No se encontró una declaración vigente de esta finca.');
      }

      if (normalizedOrderId != null) {
        final ordeno = await _db.customSelect(
          'SELECT productor_id, disponible AS litros FROM saldo_ordeno WHERE id = ?',
          variables: [Variable.withString(normalizedOrderId)],
        ).getSingleOrNull();
        if (ordeno == null ||
            ordeno.read<String>('productor_id') != productorId) {
          throw const DomainValidationException(
              'El ordeño seleccionado no pertenece a esta finca.');
        }
        final asignado =
            current.origenOrdenoId == normalizedOrderId ? -current.litros : 0.0;
        final litrosOrdeno = ordeno.read<double>('litros');
        if (litros > litrosOrdeno - asignado + 0.000001) {
          final disponibles =
              (litrosOrdeno - asignado).clamp(0.0, litrosOrdeno);
          throw DomainValidationException(
            'Ese ordeño tiene ${disponibles.toStringAsFixed(1)} L disponibles.',
          );
        }
      }

      final now = DateTime.now().toUtc();
      await (_db.update(_db.entregasDeclaradas)
            ..where((row) =>
                row.id.equals(declaracionId) &
                row.productorId.equals(productorId) &
                row.estado.equals('DECLARADA') &
                row.isDeleted.equals(false)))
          .write(EntregasDeclaradasCompanion(
        compradorNombre: Value(normalizedBuyer),
        origenOrdenoId: Value(normalizedOrderId),
        fechaHoraUtc: Value(fechaHoraUtc.toUtc()),
        litros: Value(litros),
        precioPactadoBs: Value(precioPactadoBs),
        observaciones: Value(normalizedObs),
        syncStatus: const Value(SyncStatus.pendingUpdate),
        updatedAtMs: Value(now.millisecondsSinceEpoch),
        fechaActualizacion: Value(now),
      ));
      return DeclaracionEntregaModel(
        id: declaracionId,
        productorId: productorId,
        compradorNombre: normalizedBuyer,
        origenOrdenoId: normalizedOrderId,
        fechaHoraUtc: fechaHoraUtc.toUtc(),
        litros: litros,
        precioPactadoBs: precioPactadoBs,
        estado: EstadoDeclaracionEntrega.declarada,
        observaciones: normalizedObs,
        fechaCreacionUtc: current.fechaCreacion.toUtc(),
      );
    });
  }

  Future<void> _sinRecepcion(String id) async {
    if (await _db.customSelect(
            'SELECT 1 FROM reparto_recepcion WHERE declaracion_id=?',
            variables: [Variable.withString(id)]).getSingleOrNull() !=
        null) {
      throw const DomainValidationException('Esta declaración ya se recibió.');
    }
  }

  @override
  Future<void> anularDeclaracionEntrega({
    required String declaracionId,
    required String productorId,
  }) async {
    return _db.transaction(() async {
      final now = DateTime.now().toUtc();
      await _sinRecepcion(declaracionId);
      final updated = await (_db.update(_db.entregasDeclaradas)
            ..where((row) =>
                row.id.equals(declaracionId) &
                row.productorId.equals(productorId) &
                row.estado.equals('DECLARADA') &
                row.isDeleted.equals(false)))
          .write(EntregasDeclaradasCompanion(
        estado: const Value('ANULADA'),
        syncStatus: const Value(SyncStatus.pendingUpdate),
        updatedAtMs: Value(now.millisecondsSinceEpoch),
        fechaActualizacion: Value(now),
      ));
      if (updated == 0) {
        throw const DomainValidationException(
            'No se encontró una declaración vigente de esta finca.');
      }
    });
  }

  @override
  Stream<void> observarOrdenos() => _db
      .tableUpdates(const TableUpdateQuery.onTableName('registros_ordeno'))
      .map((_) {});
  void _notificarOrdenos() =>
      _db.notifyUpdates({const TableUpdate('registros_ordeno')});

  @override
  Future<void> eliminarOrdeno(String ordenoId) => _cambiarOrdeno(ordenoId);
  @override
  Future<void> editarOrdeno(
          {required String id,
          required String productorId,
          required double litros,
          required double anteriores}) =>
      _cambiarOrdeno(id,
          finca: productorId, litros: litros, anteriores: anteriores);

  Future<void> _cambiarOrdeno(String ordenoId,
      {String? finca, double? litros, double? anteriores}) async {
    await _db.transaction(() async {
      if (await _db.customSelect(
              "SELECT 1 FROM revisiones_jornada WHERE clave=?",
              variables: [
                Variable.withString('ordeno/$ordenoId')
              ]).getSingleOrNull() !=
          null) {
        throw const DomainValidationException('El ordeño ya fue compartido.');
      }
      final declaracionesActivas = await (_db.select(_db.entregasDeclaradas)
            ..where((row) =>
                row.origenOrdenoId.equals(ordenoId) &
                row.estado.equals('DECLARADA') &
                row.isDeleted.equals(false)))
          .get();
      if (declaracionesActivas.isNotEmpty ||
          await _db.customSelect(
                  'SELECT 1 FROM saldo_ordeno WHERE id=? AND disponible<litros',
                  variables: [
                    Variable.withString(ordenoId)
                  ]).getSingleOrNull() !=
              null) {
        throw const DomainValidationException(
            'Anula o desvincula primero las declaraciones asociadas a este ordeño.');
      }
      final original = await _db.customSelect(
          'SELECT * FROM registros_ordeno WHERE id=?',
          variables: [Variable.withString(ordenoId)]).getSingleOrNull();
      final productor = (await getConfiguracionPerfil()).productorActivoId;
      if (original == null ||
          productor == null ||
          productor != original.read<String>('productor_id') ||
          (litros != null &&
              (finca != productor ||
                  original.read<double>('litros') != anteriores))) {
        throw const DomainValidationException(
            'El ordeño cambió o pertenece a otra finca. Vuelve a abrir el historial.');
      }
      if (litros != null) {
        GestionGanaderaUseCases.validarOrdeno(
            litros: litros,
            vacasEnOrdeno: original.read<int>('vacas_en_ordeno'));
        if (litros == anteriores) return;
        if (await _db.customSelect(
                'SELECT 1 FROM registros_ordeno WHERE productor_id=? AND fecha_utc=? AND turno=? AND litros=? AND id<>? LIMIT 1',
                variables: [
                  Variable.withString(productor),
                  Variable.withInt(original.read<int>('fecha_utc')),
                  Variable.withString(original.read<String>('turno')),
                  Variable.withReal(litros),
                  Variable.withString(ordenoId)
                ]).getSingleOrNull() !=
            null) {
          throw const DomainValidationException('Ya anotaste ese ordeño.');
        }
      }
      await _db.customStatement(
          'INSERT INTO bitacora_ordeno(ordeno_id,productor_id,accion,fecha_ms,anterior,litros_nuevos) VALUES(?,?,?,?,?,?)',
          [
            ordenoId,
            productor,
            litros == null ? 'anulado' : 'corregido',
            DateTime.now().millisecondsSinceEpoch,
            jsonEncode(original.data),
            litros
          ]);
      if (litros == null) {
        await _db.customStatement(
            'DELETE FROM registros_ordeno WHERE id=?', [ordenoId]);
      } else {
        await _db.customStatement(
            'UPDATE registros_ordeno SET litros=? WHERE id=?',
            [litros, ordenoId]);
      }
      _notificarOrdenos();
    });
  }

  @override
  Future<List<AnimalHatoModel>> getAnimales({String? productorId}) async {
    final query = productorId == null
        ? 'SELECT a.*, f.sexo, f.exacta FROM animales_hato a LEFT JOIN ficha_privada_animal f ON f.animal=a.id ORDER BY codigo_identificacion ASC'
        : 'SELECT a.*, f.sexo, f.exacta FROM animales_hato a LEFT JOIN ficha_privada_animal f ON f.animal=a.id WHERE productor_id = ? ORDER BY codigo_identificacion ASC';
    final rows = await _db
        .customSelect(
          query,
          variables:
              productorId == null ? [] : [Variable.withString(productorId)],
        )
        .get();
    return rows
        .map(
          (r) => AnimalHatoModel(
            sexo: r.readNullable<String>('sexo') ?? '',
            nacimientoExacto: r.readNullable<int>('exacta') == 1,
            id: r.read<String>('id'),
            productorId: r.read<String>('productor_id'),
            codigoIdentificacion: r.read<String>('codigo_identificacion'),
            nombre: r.read<String>('nombre'),
            raza: r.read<String>('raza'),
            fechaNacimientoUtc: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('fecha_nacimiento_utc'),
              isUtc: true,
            ),
            estadoProductivo: EstadoProductivoAnimal.fromCodigo(
              r.read<String>('estado_productivo'),
            ),
            produccionIndividualLitros:
                r.readNullable<double>('produccion_individual_litros'),
            totalPartos: r.read<int>('total_partos'),
            notas: r.read<String>('notas'),
            esDemo: r.read<int>('es_demo') == 1,
          ),
        )
        .toList();
  }

  @override
  Future<AnimalHatoModel> registrarAnimal({
    required String productorId,
    required String codigoIdentificacion,
    required String nombre,
    required String raza,
    required DateTime fechaNacimientoUtc,
    String sexo = '',
    bool nacimientoExacto = false,
    required EstadoProductivoAnimal estadoProductivo,
    double? produccionIndividualLitros,
    int totalPartos = 0,
    String notas = '',
  }) async {
    return _db.transaction(() async {
      if (await _db.customSelect(
              'SELECT 1 FROM animales_hato WHERE productor_id=? AND codigo_identificacion=? COLLATE NOCASE LIMIT 1',
              variables: [
                Variable.withString(productorId),
                Variable.withString(codigoIdentificacion.trim())
              ]).getSingleOrNull() !=
          null) {
        throw const DomainValidationException(
            'Ese arete ya está registrado en la finca.');
      }
      if (fechaNacimientoUtc.isAfter(DateTime.now()) ||
          !['', 'Hembra', 'Macho'].contains(sexo) ||
          (sexo == 'Macho') !=
              (estadoProductivo == EstadoProductivoAnimal.macho) ||
          (sexo == 'Macho' &&
              (totalPartos != 0 || produccionIndividualLitros != null)) ||
          (produccionIndividualLitros != null &&
              !produccionIndividualLitros.isFinite)) {
        throw const DomainValidationException(
            'Revisa el nacimiento, sexo y producción del animal.');
      }
      GestionGanaderaUseCases.validarAnimal(
        codigo: codigoIdentificacion,
        nombre: nombre,
        produccionIndividualLitros: produccionIndividualLitros,
      );
      final id = _uuid.v4();
      await _db.customInsert(
        'INSERT INTO animales_hato '
        '(id, productor_id, codigo_identificacion, nombre, raza, fecha_nacimiento_utc, estado_productivo, produccion_individual_litros, total_partos, notas, es_demo) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0)',
        variables: [
          Variable.withString(id),
          Variable.withString(productorId),
          Variable.withString(codigoIdentificacion.trim()),
          Variable.withString(nombre.trim()),
          Variable.withString(raza.trim()),
          Variable.withInt(fechaNacimientoUtc.toUtc().millisecondsSinceEpoch),
          Variable.withString(estadoProductivo.codigo),
          produccionIndividualLitros == null
              ? const Variable<Object>(null)
              : Variable.withReal(produccionIndividualLitros),
          Variable.withInt(totalPartos < 0 ? 0 : totalPartos),
          Variable.withString(notas.trim()),
        ],
      );
      await _db.customStatement(
          'INSERT INTO ficha_privada_animal VALUES (?,?,?)',
          [id, sexo, nacimientoExacto ? 1 : 0]);
      await _db.customStatement('DELETE FROM borradores_campo WHERE clave=?',
          ['animal:$productorId']);
      return AnimalHatoModel(
        sexo: sexo,
        nacimientoExacto: nacimientoExacto,
        id: id,
        productorId: productorId,
        codigoIdentificacion: codigoIdentificacion.trim(),
        nombre: nombre.trim(),
        raza: raza.trim(),
        fechaNacimientoUtc: fechaNacimientoUtc.toUtc(),
        estadoProductivo: estadoProductivo,
        produccionIndividualLitros: produccionIndividualLitros,
        totalPartos: totalPartos < 0 ? 0 : totalPartos,
        notas: notas.trim(),
      );
    });
  }

  @override
  Future<List<EventoSanitarioModel>> getEventosSanitarios({
    String? productorId,
  }) async {
    final query = productorId == null
        ? 'SELECT e.*, a.nombre AS animal_nombre FROM eventos_sanitarios e '
            'JOIN animales_hato a ON a.id = e.animal_id '
            'ORDER BY COALESCE(e.proximo_evento_utc, e.fecha_utc) ASC'
        : 'SELECT e.*, a.nombre AS animal_nombre FROM eventos_sanitarios e '
            'JOIN animales_hato a ON a.id = e.animal_id '
            'WHERE e.productor_id = ? '
            'ORDER BY COALESCE(e.proximo_evento_utc, e.fecha_utc) ASC';
    final rows = await _db
        .customSelect(
          query,
          variables:
              productorId == null ? [] : [Variable.withString(productorId)],
        )
        .get();
    return rows
        .map(
          (r) => EventoSanitarioModel(
            id: r.read<String>('id'),
            animalId: r.read<String>('animal_id'),
            animalNombre: r.read<String>('animal_nombre'),
            productorId: r.read<String>('productor_id'),
            tipo: TipoEventoSanitario.fromCodigo(r.read<String>('tipo')),
            fechaUtc: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('fecha_utc'),
              isUtc: true,
            ),
            proximoEventoUtc: r.readNullable<int>('proximo_evento_utc') == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(
                    r.read<int>('proximo_evento_utc'),
                    isUtc: true,
                  ),
            descripcion: r.read<String>('descripcion'),
            realizado: r.read<int>('realizado') == 1,
            esDemo: r.read<int>('es_demo') == 1,
          ),
        )
        .toList();
  }

  @override
  Future<EventoSanitarioModel> registrarEventoSanitario({
    required String animalId,
    required String productorId,
    required TipoEventoSanitario tipo,
    required DateTime fechaUtc,
    DateTime? proximoEventoUtc,
    required String descripcion,
    bool realizado = true,
  }) async {
    if (descripcion.trim().isEmpty) {
      throw const DomainValidationException(
          'Ingresa una descripción para el evento sanitario.');
    }
    final id = _uuid.v4();
    await _db.customInsert(
      'INSERT INTO eventos_sanitarios '
      '(id, animal_id, productor_id, tipo, fecha_utc, proximo_evento_utc, descripcion, realizado, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0)',
      variables: [
        Variable.withString(id),
        Variable.withString(animalId),
        Variable.withString(productorId),
        Variable.withString(tipo.codigo),
        Variable.withInt(fechaUtc.toUtc().millisecondsSinceEpoch),
        proximoEventoUtc == null
            ? const Variable<Object>(null)
            : Variable.withInt(proximoEventoUtc.toUtc().millisecondsSinceEpoch),
        Variable.withString(descripcion.trim()),
        Variable.withInt(realizado ? 1 : 0),
      ],
    );
    if (tipo == TipoEventoSanitario.parto) {
      await _db.customUpdate(
        'UPDATE animales_hato SET total_partos = total_partos + 1 WHERE id = ?',
        variables: [Variable.withString(animalId)],
      );
    }
    final ani = await _db.customSelect(
        'SELECT nombre FROM animales_hato WHERE id = ?',
        variables: [Variable.withString(animalId)]).getSingleOrNull();
    return EventoSanitarioModel(
      id: id,
      animalId: animalId,
      animalNombre: ani?.read<String>('nombre') ?? 'Animal',
      productorId: productorId,
      tipo: tipo,
      fechaUtc: fechaUtc.toUtc(),
      proximoEventoUtc: proximoEventoUtc?.toUtc(),
      descripcion: descripcion.trim(),
      realizado: realizado,
    );
  }

  @override
  Future<List<GastoGanaderoModel>> getGastos({String? productorId}) async {
    final query = productorId == null
        ? 'SELECT * FROM gastos_ganaderos ORDER BY fecha_utc DESC'
        : 'SELECT * FROM gastos_ganaderos WHERE productor_id = ? ORDER BY fecha_utc DESC';
    final rows = await _db
        .customSelect(
          query,
          variables:
              productorId == null ? [] : [Variable.withString(productorId)],
        )
        .get();
    return rows
        .map(
          (r) => GastoGanaderoModel(
            id: r.read<String>('id'),
            productorId: r.read<String>('productor_id'),
            fechaUtc: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('fecha_utc'),
              isUtc: true,
            ),
            categoria:
                CategoriaGastoGanadero.fromCodigo(r.read<String>('categoria')),
            descripcion: r.read<String>('descripcion'),
            montoBs: r.read<double>('monto_bs'),
            esDemo: r.read<int>('es_demo') == 1,
          ),
        )
        .toList();
  }

  @override
  Future<GastoGanaderoModel> registrarGasto({
    required String productorId,
    required DateTime fechaUtc,
    required CategoriaGastoGanadero categoria,
    required String descripcion,
    required double montoBs,
  }) async {
    GestionGanaderaUseCases.validarGasto(
      descripcion: descripcion,
      montoBs: montoBs,
    );
    final id = _uuid.v4();
    await _db.transaction(() async {
      await _db.customInsert(
        'INSERT INTO gastos_ganaderos '
        '(id, productor_id, fecha_utc, categoria, descripcion, monto_bs, es_demo) '
        'VALUES (?, ?, ?, ?, ?, ?, 0)',
        variables: [
          Variable.withString(id),
          Variable.withString(productorId),
          Variable.withInt(fechaUtc.toUtc().millisecondsSinceEpoch),
          Variable.withString(categoria.codigo),
          Variable.withString(descripcion.trim()),
          Variable.withReal(montoBs),
        ],
      );
      await _db.customStatement(
          'DELETE FROM borradores_campo WHERE clave=?', ['gasto:$productorId']);
    });
    return GastoGanaderoModel(
      id: id,
      productorId: productorId,
      fechaUtc: fechaUtc.toUtc(),
      categoria: categoria,
      descripcion: descripcion.trim(),
      montoBs: montoBs,
    );
  }

  @override
  Future<void> eliminarGasto(String gastoId) async {
    await _db.customUpdate(
      'DELETE FROM gastos_ganaderos WHERE id = ?',
      variables: [Variable.withString(gastoId)],
    );
  }

  @override
  Future<List<LiquidacionEntregaModel>> getLiquidaciones({
    String? productorId,
  }) async {
    final query = productorId == null
        ? 'SELECT l.*, p.nombre_completo AS productor_nombre '
            'FROM liquidaciones_entregas l '
            'JOIN productores p ON p.id = l.productor_id '
            'ORDER BY l.fecha_entrega_utc DESC'
        : 'SELECT l.*, p.nombre_completo AS productor_nombre '
            'FROM liquidaciones_entregas l '
            'JOIN productores p ON p.id = l.productor_id '
            'WHERE l.productor_id = ? '
            'ORDER BY l.fecha_entrega_utc DESC';
    final rows = await _db
        .customSelect(
          query,
          variables:
              productorId == null ? [] : [Variable.withString(productorId)],
        )
        .get();

    final movRows = await _db
        .customSelect(
            'SELECT * FROM movimientos_pago ORDER BY fecha_pago_utc DESC')
        .get();

    final movPorLiq = <String, List<MovimientoPagoModel>>{};
    for (final m in movRows) {
      final liqId = m.read<String>('liquidacion_id');
      movPorLiq.putIfAbsent(liqId, () => []).add(
            MovimientoPagoModel(
              id: m.read<String>('id'),
              liquidacionId: liqId,
              fechaPagoUtc: DateTime.fromMillisecondsSinceEpoch(
                m.read<int>('fecha_pago_utc'),
                isUtc: true,
              ),
              montoBs: m.read<double>('monto_bs'),
              metodoPago: m.read<String>('metodo_pago'),
              referenciaComprobante: m.read<String>('referencia_comprobante'),
              registradoPorPerfil: PerfilUsuario.fromCodigo(
                m.read<String>('registrado_por_perfil'),
              ),
              esDemo: m.read<int>('es_demo') == 1,
            ),
          );
    }

    return rows.map((r) {
      final id = r.read<String>('id');
      return LiquidacionEntregaModel(
        id: id,
        entregaId: r.read<String>('entrega_id'),
        productorId: r.read<String>('productor_id'),
        productorNombre: r.read<String>('productor_nombre'),
        compradorId: r.read<String>('comprador_id'),
        compradorNombre: r.read<String>('comprador_nombre'),
        fechaEntregaUtc: DateTime.fromMillisecondsSinceEpoch(
          r.read<int>('fecha_entrega_utc'),
          isUtc: true,
        ),
        litros: r.read<double>('litros'),
        precioPactadoBs: r.read<double>('precio_pactado_bs'),
        descuentosBs: r.read<double>('descuentos_bs'),
        totalEsperadoBs: r.read<double>('total_esperado_bs'),
        estado: EstadoLiquidacion.fromCodigo(r.read<String>('estado')),
        movimientos: movPorLiq[id] ?? const [],
        comprobanteLocal: r.read<String>('comprobante_local'),
        observaciones: r.read<String>('observaciones'),
        esDemo: r.read<int>('es_demo') == 1,
      );
    }).toList();
  }

  @override
  Future<LiquidacionEntregaModel> crearLiquidacionEntrega({
    required String entregaId,
    required String productorId,
    required String compradorId,
    String? nombreComprador,
    required DateTime fechaEntregaUtc,
    required double litros,
    required double precioPactadoBs,
    double descuentosBs = 0.0,
    EstadoLiquidacion estadoInicial = EstadoLiquidacion.pendienteLiquidacion,
    String observaciones = '',
  }) async {
    return _db.transaction(() async {
      if (litros <= 0 || precioPactadoBs <= 0) {
        throw const DomainValidationException(
            'Litros y precio pactado deben ser mayores a 0.');
      }
      if (descuentosBs < 0) {
        throw const DomainValidationException(
            'Los descuentos no pueden ser negativos.');
      }
      if (estadoInicial == EstadoLiquidacion.pagado) {
        throw const DomainValidationException(
          'Una entrega no puede crearse como pagada sin registrar un movimiento de pago.',
        );
      }

      final e = await (_db.select(_db.entregasLeche)
            ..where((t) => t.id.equals(entregaId)))
          .getSingleOrNull();
      final r = await _db.customSelect(
          'SELECT rechazados FROM reparto_recepcion WHERE entrega_id=?',
          variables: [Variable.withString(entregaId)]).getSingleOrNull();
      if (e == null ||
          e.isDeleted ||
          e.productorId != productorId ||
          e.estadoOperativo != 'ACEPTADA' ||
          !litros.isFinite ||
          !precioPactadoBs.isFinite ||
          !descuentosBs.isFinite ||
          (e.cantidadLitros - (r?.read<double>('rechazados') ?? 0) - litros)
                  .abs() >
              0.000001 ||
          !(litros * precioPactadoBs).isFinite ||
          (litros * precioPactadoBs - descuentosBs) < 0.005 ||
          await _db.customSelect(
                  'SELECT 1 FROM controles_calidad WHERE entrega_leche_id=? LIMIT 1',
                  variables: [
                    Variable.withString(entregaId)
                  ]).getSingleOrNull() ==
              null ||
          (await _db.customSelect(
                  'SELECT 1 FROM liquidaciones_entregas WHERE entrega_id=?',
                  variables: [Variable.withString(entregaId)]).get())
              .isNotEmpty) {
        throw const DomainValidationException(
            'Elige una recepción aceptada sin liquidar y verifica los importes.');
      }
      fechaEntregaUtc = e.fechaHoraEntrega;
      litros = e.cantidadLitros - (r?.read<double>('rechazados') ?? 0);
      final nombre = nombreComprador?.trim() ?? '';
      final encontrados = (await getCompradores()).where((c) =>
          compradorId.isNotEmpty
              ? c.id == compradorId
              : c.nombre.trim().toLowerCase() == nombre.toLowerCase());
      final existente = encontrados.firstOrNull;
      if (existente == null && (compradorId.isNotEmpty || nombre.isEmpty)) {
        throw const DomainValidationException(
            'Indica el comprador de esta entrega.');
      }
      final comp = (
        id: existente?.id ?? _uuid.v4(),
        nombre: existente?.nombre ?? nombre
      );
      if (existente == null) {
        await _db.customStatement(
            "INSERT INTO catalogo_compradores_tarifas(id,nombre,tarifa_referencia_bs,criterios_calidad,nota_validacion) VALUES(?,?,?,'[]','')",
            [comp.id, nombre, precioPactadoBs]);
      }
      final prodRow = await _db.customSelect(
          'SELECT nombre_completo FROM productores WHERE id = ?',
          variables: [Variable.withString(productorId)]).getSingleOrNull();

      final id = _uuid.v4();
      final total = ((litros * precioPactadoBs) - descuentosBs)
          .clamp(0.0, double.infinity);
      final totalRedondeado = (total * 100 + 0.00000001).round() / 100;
      final comprobante = 'COMP-${id.substring(0, 6).toUpperCase()}';

      await _db.customInsert(
        'INSERT INTO liquidaciones_entregas '
        '(id, entrega_id, productor_id, comprador_id, comprador_nombre, fecha_entrega_utc, litros, precio_pactado_bs, descuentos_bs, total_esperado_bs, estado, comprobante_local, observaciones, es_demo) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0)',
        variables: [
          Variable.withString(id),
          Variable.withString(entregaId),
          Variable.withString(productorId),
          Variable.withString(comp.id),
          Variable.withString(comp.nombre),
          Variable.withInt(fechaEntregaUtc.toUtc().millisecondsSinceEpoch),
          Variable.withReal(litros),
          Variable.withReal(precioPactadoBs),
          Variable.withReal(descuentosBs),
          Variable.withReal(totalRedondeado),
          Variable.withString(estadoInicial.codigo),
          Variable.withString(comprobante),
          Variable.withString(observaciones.trim()),
        ],
      );

      return LiquidacionEntregaModel(
        id: id,
        entregaId: entregaId,
        productorId: productorId,
        productorNombre:
            prodRow?.read<String>('nombre_completo') ?? 'Productor',
        compradorId: comp.id,
        compradorNombre: comp.nombre,
        fechaEntregaUtc: fechaEntregaUtc.toUtc(),
        litros: litros,
        precioPactadoBs: precioPactadoBs,
        descuentosBs: descuentosBs,
        totalEsperadoBs: totalRedondeado,
        estado: estadoInicial,
        movimientos: const [],
        comprobanteLocal: comprobante,
        observaciones: observaciones.trim(),
      );
    });
  }

  @override
  Future<void> actualizarEstadoLiquidacion({
    required String liquidacionId,
    required EstadoLiquidacion nuevoEstado,
    required PerfilUsuario perfilSolicitante,
    String? observaciones,
  }) async {
    return _db.transaction(() async {
      final todas = await getLiquidaciones();
      final actual = todas.firstWhere(
        (l) => l.id == liquidacionId,
        orElse: () =>
            throw const DomainValidationException('Liquidación no encontrada.'),
      );
      GestionGanaderaUseCases.validarCambioEstadoLiquidacion(
        actual: actual,
        nuevoEstado: nuevoEstado,
        perfilSolicitante: perfilSolicitante,
      );
      await _db.customUpdate(
        'UPDATE liquidaciones_entregas SET estado = ?, observaciones = COALESCE(?, observaciones) WHERE id = ?',
        variables: [
          Variable.withString(nuevoEstado.codigo),
          observaciones == null
              ? const Variable<Object>(null)
              : Variable.withString(observaciones.trim()),
          Variable.withString(liquidacionId),
        ],
      );
    });
  }

  @override
  Future<MovimientoPagoModel> registrarMovimientoPago({
    required String liquidacionId,
    required double montoBs,
    required String metodoPago,
    required String referenciaComprobante,
    required PerfilUsuario perfilSolicitante,
    DateTime? fechaPagoUtc,
  }) async {
    return _db.transaction(() async {
      final todas = await getLiquidaciones();
      final actual = todas.firstWhere(
        (l) => l.id == liquidacionId,
        orElse: () =>
            throw const DomainValidationException('Liquidación no encontrada.'),
      );

      GestionGanaderaUseCases.validarMovimientoPago(
        liquidacion: actual,
        montoBs: montoBs,
        referenciaComprobante: referenciaComprobante,
        perfilSolicitante: perfilSolicitante,
      );

      final id = _uuid.v4();
      final fecha = (fechaPagoUtc ?? DateTime.now().toUtc()).toUtc();
      final nuevoPagadoTotal = actual.totalPagadoBs + montoBs;
      if (metodoPago.trim().isEmpty ||
          (montoBs * 100 - (montoBs * 100).round()).abs() > 0.000001 ||
          actual.movimientos.any((m) =>
              m.referenciaComprobante.trim().toLowerCase() ==
              referenciaComprobante.trim().toLowerCase())) {
        throw const DomainValidationException(
            'Revisa el método, los centavos y que el recibo no esté repetido.');
      }
      final nuevoEstado = (nuevoPagadoTotal * 100).round() >=
              (actual.totalEsperadoBs * 100).round()
          ? EstadoLiquidacion.pagado
          : EstadoLiquidacion.pagadoParcialmente;

      await _db.transaction(() async {
        await _db.customInsert(
          'INSERT INTO movimientos_pago '
          '(id, liquidacion_id, fecha_pago_utc, monto_bs, metodo_pago, referencia_comprobante, registrado_por_perfil, es_demo) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, 0)',
          variables: [
            Variable.withString(id),
            Variable.withString(liquidacionId),
            Variable.withInt(fecha.millisecondsSinceEpoch),
            Variable.withReal(montoBs),
            Variable.withString(metodoPago.trim()),
            Variable.withString(referenciaComprobante.trim()),
            Variable.withString(perfilSolicitante.codigo),
          ],
        );
        await _db.customUpdate(
          'UPDATE liquidaciones_entregas SET estado = ? WHERE id = ?',
          variables: [
            Variable.withString(nuevoEstado.codigo),
            Variable.withString(liquidacionId),
          ],
        );
      });

      await _db.customStatement('DELETE FROM borradores_campo WHERE clave=?',
          ['pago:$liquidacionId']);
      return MovimientoPagoModel(
        id: id,
        liquidacionId: liquidacionId,
        fechaPagoUtc: fecha,
        montoBs: montoBs,
        metodoPago: metodoPago.trim(),
        referenciaComprobante: referenciaComprobante.trim(),
        registradoPorPerfil: perfilSolicitante,
      );
    });
  }

  @override
  Future<List<VisitaRutaAcopiadorModel>> getVisitasRutaHoy() async {
    final now = DateTime.now();
    final inicioHoyUtc =
        DateTime(now.year, now.month, now.day).toUtc().millisecondsSinceEpoch;
    final rows = await _db.customSelect(
      'SELECT * FROM visitas_ruta_acopiador WHERE fecha_llegada_utc >= ? ORDER BY fecha_llegada_utc DESC',
      variables: [Variable.withInt(inicioHoyUtc)],
    ).get();
    return rows
        .map(
          (r) => VisitaRutaAcopiadorModel(
            id: r.read<String>('id'),
            productorId: r.read<String>('productor_id'),
            fechaLlegadaUtc: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('fecha_llegada_utc'),
              isUtc: true,
            ),
            notas: r.read<String>('notas'),
            esDemo: r.read<int>('es_demo') == 1,
          ),
        )
        .toList();
  }

  @override
  Future<VisitaRutaAcopiadorModel> registrarLlegadaProductor({
    required String productorId,
    String notas = '',
  }) async {
    return _db.transaction(() async {
      final id = _uuid.v4();
      final ahora = DateTime.now().toUtc();
      if ((await getVisitasRutaHoy())
          .any((v) => v.productorId == productorId)) {
        throw const DomainValidationException('Ya marcaste la llegada de hoy.');
      }
      await _db.customInsert(
        'INSERT INTO visitas_ruta_acopiador (id, productor_id, fecha_llegada_utc, notas, es_demo) '
        'VALUES (?, ?, ?, ?, 0)',
        variables: [
          Variable.withString(id),
          Variable.withString(productorId),
          Variable.withInt(ahora.millisecondsSinceEpoch),
          Variable.withString(notas.trim()),
        ],
      );
      return VisitaRutaAcopiadorModel(
        id: id,
        productorId: productorId,
        fechaLlegadaUtc: ahora,
        notas: notas.trim(),
      );
    });
  }

  @override
  Future<List<ElaboracionQueseriaModel>> getElaboracionesQueseria() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM elaboraciones_queseria ORDER BY fecha_utc DESC',
        )
        .get();
    return rows
        .map(
          (r) => ElaboracionQueseriaModel(
            id: r.read<String>('id'),
            fechaUtc: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('fecha_utc'),
              isUtc: true,
            ),
            producto: TipoDerivadoLacteo.fromCodigo(r.read<String>('producto')),
            litrosLecheUsados: r.read<double>('litros_leche_usados'),
            cantidadObtenida: r.read<double>('cantidad_obtenida'),
            unidad: r.read<String>('unidad'),
            costoLecheBs: r.read<double>('costo_leche_bs'),
            costoCuajoCultivosBs: r.read<double>('costo_cuajo_cultivos_bs'),
            costoSalIngredientesBs: r.read<double>('costo_sal_ingredientes_bs'),
            costoEnvasesBs: r.read<double>('costo_envases_bs'),
            costoManoObraBs: r.read<double>('costo_mano_obra_bs'),
            costoEnergiaGasBs: r.read<double>('costo_energia_gas_bs'),
            mermasCantidad: r.read<double>('mermas_cantidad'),
            inventarioDisponible: r.read<double>('inventario_disponible'),
            precioVentaUnitarioBs: r.read<double>('precio_venta_unitario_bs'),
            rendimientoConfigurado: r.read<double>('rendimiento_configurado'),
            notas: r.read<String>('notas'),
            esDemo: r.read<int>('es_demo') == 1,
          ),
        )
        .toList();
  }

  @override
  Future<ElaboracionQueseriaModel> registrarElaboracionQueseria({
    required TipoDerivadoLacteo producto,
    String? origenOrdenoId,
    required double litrosLecheUsados,
    required double cantidadObtenida,
    required double costoLecheBs,
    required double costoCuajoCultivosBs,
    required double costoSalIngredientesBs,
    required double costoEnvasesBs,
    required double costoManoObraBs,
    required double costoEnergiaGasBs,
    required double mermasCantidad,
    required double precioVentaUnitarioBs,
    required double rendimientoConfigurado,
    String notas = '',
  }) async {
    return _db.transaction(() async {
      GestionGanaderaUseCases.validarElaboracionQueseria(
        litrosLecheUsados: litrosLecheUsados,
        cantidadObtenida: cantidadObtenida,
        mermasCantidad: mermasCantidad,
        precioVentaUnitarioBs: precioVentaUnitarioBs,
      );

      final id = _uuid.v4();
      final ahora = DateTime.now().toUtc();
      if ([
        litrosLecheUsados,
        cantidadObtenida,
        costoLecheBs,
        costoCuajoCultivosBs,
        costoSalIngredientesBs,
        costoEnvasesBs,
        costoManoObraBs,
        costoEnergiaGasBs,
        mermasCantidad,
        precioVentaUnitarioBs,
        rendimientoConfigurado
      ].any((n) => !n.isFinite || n < 0)) {
        throw const DomainValidationException(
            'Revisa las cantidades y costos del lote.');
      }
      if (origenOrdenoId != null) {
        final o = await _db.customSelect(
            'SELECT disponible FROM saldo_ordeno WHERE id=?',
            variables: [Variable.withString(origenOrdenoId)]).getSingleOrNull();
        if (o == null ||
            litrosLecheUsados > o.read<double>('disponible') + 0.000001) {
          throw const DomainValidationException(
              'El lote supera los litros libres de ese ordeño.');
        }
      }
      final inventarioInicial =
          (cantidadObtenida - mermasCantidad).clamp(0.0, double.infinity);

      await _db.customInsert(
        'INSERT INTO elaboraciones_queseria '
        '(id, fecha_utc, producto, litros_leche_usados, cantidad_obtenida, unidad, costo_leche_bs, costo_cuajo_cultivos_bs, costo_sal_ingredientes_bs, costo_envases_bs, costo_mano_obra_bs, costo_energia_gas_bs, mermas_cantidad, inventario_disponible, precio_venta_unitario_bs, rendimiento_configurado, notas, es_demo) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0)',
        variables: [
          Variable.withString(id),
          Variable.withInt(ahora.millisecondsSinceEpoch),
          Variable.withString(producto.codigo),
          Variable.withReal(litrosLecheUsados),
          Variable.withReal(cantidadObtenida),
          Variable.withString(producto.unidad),
          Variable.withReal(costoLecheBs),
          Variable.withReal(costoCuajoCultivosBs),
          Variable.withReal(costoSalIngredientesBs),
          Variable.withReal(costoEnvasesBs),
          Variable.withReal(costoManoObraBs),
          Variable.withReal(costoEnergiaGasBs),
          Variable.withReal(mermasCantidad),
          Variable.withReal(inventarioInicial),
          Variable.withReal(precioVentaUnitarioBs),
          Variable.withReal(rendimientoConfigurado),
          Variable.withString(notas.trim()),
        ],
      );

      if (origenOrdenoId != null) {
        await _db.customStatement(
            'INSERT INTO uso_ordeno VALUES(?,?)', [id, origenOrdenoId]);
      }
      await _db.customStatement(
          '''INSERT INTO finca_lote SELECT ?,productor_id FROM registros_ordeno WHERE id=?
 UNION ALL SELECT ?,productor_activo_id FROM perfiles_usuario WHERE id='default' AND productor_activo_id IS NOT NULL AND ? IS NULL''',
          [id, origenOrdenoId, id, origenOrdenoId]);
      return ElaboracionQueseriaModel(
        id: id,
        fechaUtc: ahora,
        producto: producto,
        litrosLecheUsados: litrosLecheUsados,
        cantidadObtenida: cantidadObtenida,
        unidad: producto.unidad,
        costoLecheBs: costoLecheBs,
        costoCuajoCultivosBs: costoCuajoCultivosBs,
        costoSalIngredientesBs: costoSalIngredientesBs,
        costoEnvasesBs: costoEnvasesBs,
        costoManoObraBs: costoManoObraBs,
        costoEnergiaGasBs: costoEnergiaGasBs,
        mermasCantidad: mermasCantidad,
        inventarioDisponible: inventarioInicial,
        precioVentaUnitarioBs: precioVentaUnitarioBs,
        rendimientoConfigurado: rendimientoConfigurado,
        notas: notas.trim(),
      );
    });
  }

  @override
  Future<void> descontarInventarioQueseria({
    required String elaboracionId,
    required double cantidadVendida,
  }) async {
    return _db.transaction(() async {
      if (!cantidadVendida.isFinite || cantidadVendida <= 0) {
        throw const DomainValidationException(
            'Ingresa una cantidad vendida mayor a 0.');
      }
      final lista = await getElaboracionesQueseria();
      final actual = lista.firstWhere(
        (e) => e.id == elaboracionId,
        orElse: () => throw const DomainValidationException(
            'Lote de quesería no encontrado.'),
      );
      if (cantidadVendida > actual.inventarioDisponible + 0.00000001) {
        throw const DomainValidationException(
          'La salida supera el inventario disponible de este lote.',
        );
      }
      await _db.customStatement('INSERT INTO ventas_lote VALUES(?,?,?,?,?)', [
        _uuid.v4(),
        elaboracionId,
        DateTime.now().millisecondsSinceEpoch,
        cantidadVendida,
        actual.precioVentaUnitarioBs
      ]);
      final nuevoStock = (actual.inventarioDisponible - cantidadVendida)
          .clamp(0.0, double.infinity);
      await _db.customUpdate(
        'UPDATE elaboraciones_queseria SET inventario_disponible = ? WHERE id = ?',
        variables: [
          Variable.withReal(nuevoStock),
          Variable.withString(elaboracionId),
        ],
      );
    });
  }
}
