import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/ganaderia_models.dart';
import '../../domain/models/perfil_usuario.dart';
import '../../domain/repositories/gestion_ganadera_repository.dart';
import '../../domain/usecases/domain_validation_exception.dart';
import '../../domain/usecases/ganaderia/gestion_ganadera_usecases.dart';
import '../local/app_database.dart';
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
        ? 'SELECT * FROM registros_ordeno ORDER BY fecha_utc DESC'
        : 'SELECT * FROM registros_ordeno WHERE productor_id = ? ORDER BY fecha_utc DESC';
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
    GestionGanaderaUseCases.validarOrdeno(
      litros: litros,
      vacasEnOrdeno: vacasEnOrdeno,
    );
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
  }

  @override
  Future<void> eliminarOrdeno(String ordenoId) async {
    await _db.customUpdate(
      'DELETE FROM registros_ordeno WHERE id = ?',
      variables: [Variable.withString(ordenoId)],
    );
  }

  @override
  Future<List<AnimalHatoModel>> getAnimales({String? productorId}) async {
    final query = productorId == null
        ? 'SELECT * FROM animales_hato ORDER BY codigo_identificacion ASC'
        : 'SELECT * FROM animales_hato WHERE productor_id = ? ORDER BY codigo_identificacion ASC';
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
    required EstadoProductivoAnimal estadoProductivo,
    double? produccionIndividualLitros,
    int totalPartos = 0,
    String notas = '',
  }) async {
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
    return AnimalHatoModel(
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
    required DateTime fechaEntregaUtc,
    required double litros,
    required double precioPactadoBs,
    double descuentosBs = 0.0,
    EstadoLiquidacion estadoInicial = EstadoLiquidacion.pendienteLiquidacion,
    String observaciones = '',
  }) async {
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

    final compradores = await getCompradores();
    final comp = compradores.firstWhere(
      (c) => c.id == compradorId,
      orElse: () => compradores.first,
    );
    final prodRow = await _db.customSelect(
        'SELECT nombre_completo FROM productores WHERE id = ?',
        variables: [Variable.withString(productorId)]).getSingleOrNull();

    final id = _uuid.v4();
    final total =
        ((litros * precioPactadoBs) - descuentosBs).clamp(0.0, double.infinity);
    final totalRedondeado = double.parse(total.toStringAsFixed(2));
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
      productorNombre: prodRow?.read<String>('nombre_completo') ?? 'Productor',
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
  }

  @override
  Future<void> actualizarEstadoLiquidacion({
    required String liquidacionId,
    required EstadoLiquidacion nuevoEstado,
    required PerfilUsuario perfilSolicitante,
    String? observaciones,
  }) async {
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
    final nuevoEstado = nuevoPagadoTotal >= actual.totalEsperadoBs - 0.01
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

    return MovimientoPagoModel(
      id: id,
      liquidacionId: liquidacionId,
      fechaPagoUtc: fecha,
      montoBs: montoBs,
      metodoPago: metodoPago.trim(),
      referenciaComprobante: referenciaComprobante.trim(),
      registradoPorPerfil: perfilSolicitante,
    );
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
    final id = _uuid.v4();
    final ahora = DateTime.now().toUtc();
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
    GestionGanaderaUseCases.validarElaboracionQueseria(
      litrosLecheUsados: litrosLecheUsados,
      cantidadObtenida: cantidadObtenida,
      mermasCantidad: mermasCantidad,
      precioVentaUnitarioBs: precioVentaUnitarioBs,
    );

    final id = _uuid.v4();
    final ahora = DateTime.now().toUtc();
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
  }

  @override
  Future<void> descontarInventarioQueseria({
    required String elaboracionId,
    required double cantidadVendida,
  }) async {
    if (cantidadVendida <= 0) {
      throw const DomainValidationException(
          'Ingresa una cantidad vendida mayor a 0.');
    }
    final lista = await getElaboracionesQueseria();
    final actual = lista.firstWhere(
      (e) => e.id == elaboracionId,
      orElse: () => throw const DomainValidationException(
          'Lote de quesería no encontrado.'),
    );
    if (cantidadVendida > actual.inventarioDisponible + 0.01) {
      throw const DomainValidationException(
        'La salida supera el inventario disponible de este lote.',
      );
    }
    final nuevoStock = (actual.inventarioDisponible - cantidadVendida)
        .clamp(0.0, double.infinity);
    await _db.customUpdate(
      'UPDATE elaboraciones_queseria SET inventario_disponible = ? WHERE id = ?',
      variables: [
        Variable.withReal(double.parse(nuevoStock.toStringAsFixed(2))),
        Variable.withString(elaboracionId),
      ],
    );
  }
}
