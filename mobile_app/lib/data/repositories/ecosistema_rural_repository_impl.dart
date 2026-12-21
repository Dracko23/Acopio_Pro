import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/comunidad_rural_models.dart';
import '../../domain/models/ecosistema_rural_models.dart';
import '../../domain/repositories/ecosistema_rural_repository.dart';
import '../../domain/usecases/domain_validation_exception.dart';
import '../local/app_database.dart';

/// Implementación SQLite offline-first de [EcosistemaRuralRepository].
///
/// Gestiona Comunidad Rural (con moderación y procedencia), consentimiento
/// Opt-in/Opt-out del Asistente Nivel 3, Territorio/Clima/Recursos y
/// Mis Documentos de Cumplimiento Normativo.
class EcosistemaRuralRepositoryImpl implements EcosistemaRuralRepository {
  EcosistemaRuralRepositoryImpl({required AppDatabase database})
      : _db = database;

  final AppDatabase _db;
  static const _uuid = Uuid();

  @override
  Future<bool> getConsentimientoAnalitica() async {
    final row = await _db
        .customSelect(
          "SELECT consentimiento_analitica FROM preferencias_asistente WHERE id = 'default'",
        )
        .getSingleOrNull();
    return (row?.read<int>('consentimiento_analitica') ?? 0) == 1;
  }

  @override
  Future<void> setConsentimientoAnalitica(bool autorizado) async {
    await _db.customInsert(
      'INSERT INTO preferencias_asistente (id, consentimiento_analitica, actualizado_ms) '
      'VALUES (?, ?, ?) '
      'ON CONFLICT(id) DO UPDATE SET '
      'consentimiento_analitica = excluded.consentimiento_analitica, '
      'actualizado_ms = excluded.actualizado_ms',
      variables: [
        Variable.withString('default'),
        Variable.withInt(autorizado ? 1 : 0),
        Variable.withInt(DateTime.now().toUtc().millisecondsSinceEpoch),
      ],
    );
  }

  @override
  Future<List<PublicacionComunidadModel>> getPublicacionesComunidad() async {
    final pubRows = await _db
        .customSelect(
          'SELECT * FROM comunidad_publicaciones '
          'WHERE es_oculta_por_moderacion = 0 '
          'ORDER BY es_favorito DESC, votos_utiles DESC, fecha_utc DESC',
        )
        .get();
    final respRows = await _db
        .customSelect(
          'SELECT * FROM comunidad_respuestas ORDER BY fecha_utc ASC',
        )
        .get();

    final respuestasPorPub = <String, List<RespuestaComunidadModel>>{};
    for (final r in respRows) {
      final pubId = r.read<String>('publicacion_id');
      respuestasPorPub.putIfAbsent(pubId, () => []).add(
            RespuestaComunidadModel(
              id: r.read<String>('id'),
              publicacionId: pubId,
              autorAlias: r.read<String>('autor_alias'),
              procedencia: ProcedenciaPublicacion.fromCodigo(
                r.read<String>('procedencia'),
              ),
              contenido: r.read<String>('contenido'),
              fechaUtc: DateTime.fromMillisecondsSinceEpoch(
                r.read<int>('fecha_utc'),
                isUtc: true,
              ),
              esDemo: r.read<int>('es_demo') == 1,
            ),
          );
    }

    return pubRows.map((p) {
      final id = p.read<String>('id');
      return PublicacionComunidadModel(
        id: id,
        titulo: p.read<String>('titulo'),
        municipio: p.read<String>('municipio'),
        comunidad: p.read<String>('comunidad'),
        categoria: CategoriaComunidad.fromCodigo(p.read<String>('categoria')),
        tipoExplotacion: p.read<String>('tipo_explotacion'),
        especie: p.read<String>('especie'),
        raza: p.read<String>('raza'),
        temporada: p.read<String>('temporada'),
        problema: p.read<String>('problema'),
        solucionPropuesta: p.read<String>('solucion_propuesta'),
        resultadoObservado: p.read<String>('resultado_observado'),
        autorAlias: p.read<String>('autor_alias'),
        procedencia: ProcedenciaPublicacion.fromCodigo(
          p.read<String>('procedencia'),
        ),
        votosUtiles: p.read<int>('votos_utiles'),
        esFavorito: p.read<int>('es_favorito') == 1,
        reportadaModeracion: p.read<int>('reportada_moderacion') == 1,
        motivoReporte: p.read<String>('motivo_reporte'),
        esOcultaPorModeracion: p.read<int>('es_oculta_por_moderacion') == 1,
        fechaUtc: DateTime.fromMillisecondsSinceEpoch(
          p.read<int>('fecha_utc'),
          isUtc: true,
        ),
        fotoReferencia: p.read<String>('foto_referencia'),
        respuestas: respuestasPorPub[id] ?? const [],
        esDemo: p.read<int>('es_demo') == 1,
      );
    }).toList();
  }

  @override
  Future<PublicacionComunidadModel> crearPublicacionComunidad({
    required String titulo,
    required String municipio,
    required String comunidad,
    required CategoriaComunidad categoria,
    required String tipoExplotacion,
    required String especie,
    required String raza,
    required String temporada,
    required String problema,
    required String solucionPropuesta,
    required String resultadoObservado,
    required String autorAlias,
    required ProcedenciaPublicacion procedencia,
  }) async {
    if (titulo.trim().length < 5) {
      throw const DomainValidationException(
        'Ingresa un título claro (al menos 5 caracteres).',
      );
    }
    if (problema.trim().isEmpty || solucionPropuesta.trim().isEmpty) {
      throw const DomainValidationException(
        'Describe el problema y la solución o práctica observada.',
      );
    }
    final aliasLimpio =
        autorAlias.trim().isEmpty ? 'Productor Tarija' : autorAlias.trim();
    final id = _uuid.v4();
    final ahora = DateTime.now().toUtc();

    await _db.customInsert(
      "INSERT INTO comunidad_publicaciones "
      "(id, titulo, municipio, comunidad, categoria, tipo_explotacion, especie, raza, temporada, problema, solucion_propuesta, resultado_observado, autor_alias, procedencia, votos_utiles, es_favorito, reportada_moderacion, motivo_reporte, es_oculta_por_moderacion, fecha_utc, foto_referencia, es_demo) "
      "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, 0, 0, '', 0, ?, '', 0)",
      variables: [
        Variable.withString(id),
        Variable.withString(titulo.trim()),
        Variable.withString(municipio.trim().isEmpty ? 'San Lorenzo' : municipio.trim()),
        Variable.withString(comunidad.trim().isEmpty ? 'Comunidad local' : comunidad.trim()),
        Variable.withString(categoria.codigo),
        Variable.withString(tipoExplotacion.trim().isEmpty ? 'Lechería familiar' : tipoExplotacion.trim()),
        Variable.withString(especie.trim().isEmpty ? 'Bovino' : especie.trim()),
        Variable.withString(raza.trim().isEmpty ? 'Mixto' : raza.trim()),
        Variable.withString(temporada.trim().isEmpty ? 'Todo el año' : temporada.trim()),
        Variable.withString(problema.trim()),
        Variable.withString(solucionPropuesta.trim()),
        Variable.withString(resultadoObservado.trim()),
        Variable.withString(aliasLimpio),
        Variable.withString(procedencia.codigo),
        Variable.withInt(ahora.millisecondsSinceEpoch),
      ],
    );

    return PublicacionComunidadModel(
      id: id,
      titulo: titulo.trim(),
      municipio: municipio.trim().isEmpty ? 'San Lorenzo' : municipio.trim(),
      comunidad: comunidad.trim().isEmpty ? 'Comunidad local' : comunidad.trim(),
      categoria: categoria,
      tipoExplotacion: tipoExplotacion.trim().isEmpty
          ? 'Lechería familiar'
          : tipoExplotacion.trim(),
      especie: especie.trim().isEmpty ? 'Bovino' : especie.trim(),
      raza: raza.trim().isEmpty ? 'Mixto' : raza.trim(),
      temporada: temporada.trim().isEmpty ? 'Todo el año' : temporada.trim(),
      problema: problema.trim(),
      solucionPropuesta: solucionPropuesta.trim(),
      resultadoObservado: resultadoObservado.trim(),
      autorAlias: aliasLimpio,
      procedencia: procedencia,
      votosUtiles: 0,
      esFavorito: false,
      reportadaModeracion: false,
      esOcultaPorModeracion: false,
      fechaUtc: ahora,
    );
  }

  @override
  Future<RespuestaComunidadModel> responderPublicacion({
    required String publicacionId,
    required String autorAlias,
    required ProcedenciaPublicacion procedencia,
    required String contenido,
  }) async {
    if (contenido.trim().length < 4) {
      throw const DomainValidationException(
        'Escribe un comentario útil de al menos 4 caracteres.',
      );
    }
    final id = _uuid.v4();
    final ahora = DateTime.now().toUtc();
    final alias =
        autorAlias.trim().isEmpty ? 'Productor Tarija' : autorAlias.trim();

    await _db.customInsert(
      'INSERT INTO comunidad_respuestas '
      '(id, publicacion_id, autor_alias, procedencia, contenido, fecha_utc, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, 0)',
      variables: [
        Variable.withString(id),
        Variable.withString(publicacionId),
        Variable.withString(alias),
        Variable.withString(procedencia.codigo),
        Variable.withString(contenido.trim()),
        Variable.withInt(ahora.millisecondsSinceEpoch),
      ],
    );

    return RespuestaComunidadModel(
      id: id,
      publicacionId: publicacionId,
      autorAlias: alias,
      procedencia: procedencia,
      contenido: contenido.trim(),
      fechaUtc: ahora,
    );
  }

  @override
  Future<void> votarUtilPublicacion(String publicacionId) async {
    await _db.customUpdate(
      'UPDATE comunidad_publicaciones SET votos_utiles = votos_utiles + 1 WHERE id = ?',
      variables: [Variable.withString(publicacionId)],
    );
  }

  @override
  Future<void> alternarFavoritoPublicacion(String publicacionId) async {
    await _db.customUpdate(
      'UPDATE comunidad_publicaciones '
      'SET es_favorito = CASE WHEN es_favorito = 1 THEN 0 ELSE 1 END '
      'WHERE id = ?',
      variables: [Variable.withString(publicacionId)],
    );
  }

  @override
  Future<void> reportarPublicacion({
    required String publicacionId,
    required String motivo,
  }) async {
    if (motivo.trim().isEmpty) {
      throw const DomainValidationException(
        'Indica el motivo del reporte de moderación.',
      );
    }
    await _db.customUpdate(
      'UPDATE comunidad_publicaciones '
      'SET reportada_moderacion = 1, motivo_reporte = ?, es_oculta_por_moderacion = 1 '
      'WHERE id = ?',
      variables: [
        Variable.withString(motivo.trim()),
        Variable.withString(publicacionId),
      ],
    );
  }

  @override
  Future<List<RegistroRecursoPredioModel>> getRecursosPredio({
    String? productorId,
  }) async {
    final query = productorId == null
        ? 'SELECT * FROM recursos_predio ORDER BY fecha_utc DESC'
        : 'SELECT * FROM recursos_predio WHERE productor_id = ? ORDER BY fecha_utc DESC';
    final rows = await _db
        .customSelect(
          query,
          variables:
              productorId == null ? [] : [Variable.withString(productorId)],
        )
        .get();
    return rows
        .map(
          (r) => RegistroRecursoPredioModel(
            id: r.read<String>('id'),
            productorId: r.read<String>('productor_id'),
            municipio: r.read<String>('municipio'),
            comunidad: r.read<String>('comunidad'),
            areaProductivaHa: r.read<double>('area_productiva_ha'),
            fuenteAgua: r.read<String>('fuente_agua'),
            estadoAgua: EstadoRecursoHidrico.fromCodigo(
              r.read<String>('estado_agua'),
            ),
            diasReservaForraje: r.read<int>('dias_reserva_forraje'),
            cultivosForraje: r.read<String>('cultivos_forraje'),
            reservasAlimentoKg: r.read<double>('reservas_alimento_kg'),
            costoDieselTransporteBsMes:
                r.read<double>('costo_diesel_transporte_bs_mes'),
            fechaUtc: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('fecha_utc'),
              isUtc: true,
            ),
            notas: r.read<String>('notas'),
            esDemo: r.read<int>('es_demo') == 1,
          ),
        )
        .toList();
  }

  @override
  Future<RegistroRecursoPredioModel> guardarRecursoPredio({
    required String productorId,
    required String municipio,
    required String comunidad,
    required double areaProductivaHa,
    required String fuenteAgua,
    required EstadoRecursoHidrico estadoAgua,
    required int diasReservaForraje,
    required String cultivosForraje,
    required double reservasAlimentoKg,
    required double costoDieselTransporteBsMes,
    String notas = '',
  }) async {
    if (areaProductivaHa <= 0) {
      throw const DomainValidationException(
        'La superficie productiva debe ser mayor a 0 hectáreas.',
      );
    }
    if (diasReservaForraje < 0 ||
        reservasAlimentoKg < 0 ||
        costoDieselTransporteBsMes < 0) {
      throw const DomainValidationException(
        'Los valores de reservas y costo de transporte no pueden ser negativos.',
      );
    }
    final id = _uuid.v4();
    final ahora = DateTime.now().toUtc();

    await _db.customInsert(
      'INSERT INTO recursos_predio '
      '(id, productor_id, municipio, comunidad, area_productiva_ha, fuente_agua, estado_agua, dias_reserva_forraje, cultivos_forraje, reservas_alimento_kg, costo_diesel_transporte_bs_mes, fecha_utc, notas, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0)',
      variables: [
        Variable.withString(id),
        Variable.withString(productorId),
        Variable.withString(municipio.trim().isEmpty ? 'San Lorenzo' : municipio.trim()),
        Variable.withString(comunidad.trim().isEmpty ? 'Comunidad' : comunidad.trim()),
        Variable.withReal(areaProductivaHa),
        Variable.withString(fuenteAgua.trim().isEmpty ? 'Atajado / Riego' : fuenteAgua.trim()),
        Variable.withString(estadoAgua.codigo),
        Variable.withInt(diasReservaForraje),
        Variable.withString(cultivosForraje.trim()),
        Variable.withReal(reservasAlimentoKg),
        Variable.withReal(costoDieselTransporteBsMes),
        Variable.withInt(ahora.millisecondsSinceEpoch),
        Variable.withString(notas.trim()),
      ],
    );

    return RegistroRecursoPredioModel(
      id: id,
      productorId: productorId,
      municipio: municipio.trim().isEmpty ? 'San Lorenzo' : municipio.trim(),
      comunidad: comunidad.trim().isEmpty ? 'Comunidad' : comunidad.trim(),
      areaProductivaHa: areaProductivaHa,
      fuenteAgua: fuenteAgua.trim().isEmpty ? 'Atajado / Riego' : fuenteAgua.trim(),
      estadoAgua: estadoAgua,
      diasReservaForraje: diasReservaForraje,
      cultivosForraje: cultivosForraje.trim(),
      reservasAlimentoKg: reservasAlimentoKg,
      costoDieselTransporteBsMes: costoDieselTransporteBsMes,
      fechaUtc: ahora,
      notas: notas.trim(),
    );
  }

  @override
  Future<List<IncidenciaClimaticaModel>> getIncidenciasClimaticas({
    String? productorId,
  }) async {
    final query = productorId == null
        ? 'SELECT * FROM incidencias_climaticas ORDER BY fecha_evento_utc DESC'
        : 'SELECT * FROM incidencias_climaticas WHERE productor_id = ? ORDER BY fecha_evento_utc DESC';
    final rows = await _db
        .customSelect(
          query,
          variables:
              productorId == null ? [] : [Variable.withString(productorId)],
        )
        .get();
    return rows
        .map(
          (r) => IncidenciaClimaticaModel(
            id: r.read<String>('id'),
            productorId: r.read<String>('productor_id'),
            municipio: r.read<String>('municipio'),
            tipo: r.read<String>('tipo'),
            origen: OrigenInformacionTerritorial.fromCodigo(
              r.read<String>('origen'),
            ),
            descripcion: r.read<String>('descripcion'),
            perdidaEstimadaBs: r.read<double>('perdida_estimada_bs'),
            fechaEventoUtc: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('fecha_evento_utc'),
              isUtc: true,
            ),
            vigente: r.read<int>('vigente') == 1,
            esDemo: r.read<int>('es_demo') == 1,
          ),
        )
        .toList();
  }

  @override
  Future<IncidenciaClimaticaModel> registrarIncidenciaClimatica({
    required String productorId,
    required String municipio,
    required String tipo,
    required OrigenInformacionTerritorial origen,
    required String descripcion,
    required double perdidaEstimadaBs,
    bool vigente = true,
  }) async {
    if (descripcion.trim().isEmpty) {
      throw const DomainValidationException(
        'Describe la incidencia climática o pérdida productiva.',
      );
    }
    if (perdidaEstimadaBs < 0) {
      throw const DomainValidationException(
        'La pérdida estimada no puede ser negativa.',
      );
    }
    final id = _uuid.v4();
    final ahora = DateTime.now().toUtc();

    await _db.customInsert(
      'INSERT INTO incidencias_climaticas '
      '(id, productor_id, municipio, tipo, origen, descripcion, perdida_estimada_bs, fecha_evento_utc, vigente, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0)',
      variables: [
        Variable.withString(id),
        Variable.withString(productorId),
        Variable.withString(municipio.trim().isEmpty ? 'San Lorenzo' : municipio.trim()),
        Variable.withString(tipo.trim().isEmpty ? 'Sequía' : tipo.trim()),
        Variable.withString(origen.codigo),
        Variable.withString(descripcion.trim()),
        Variable.withReal(perdidaEstimadaBs),
        Variable.withInt(ahora.millisecondsSinceEpoch),
        Variable.withInt(vigente ? 1 : 0),
      ],
    );

    return IncidenciaClimaticaModel(
      id: id,
      productorId: productorId,
      municipio: municipio.trim().isEmpty ? 'San Lorenzo' : municipio.trim(),
      tipo: tipo.trim().isEmpty ? 'Sequía' : tipo.trim(),
      origen: origen,
      descripcion: descripcion.trim(),
      perdidaEstimadaBs: perdidaEstimadaBs,
      fechaEventoUtc: ahora,
      vigente: vigente,
    );
  }

  @override
  Future<List<DocumentoPredioModel>> getDocumentosPredio({
    String? productorId,
  }) async {
    final query = productorId == null
        ? 'SELECT * FROM documentos_cumplimiento ORDER BY fecha_emision_utc DESC'
        : 'SELECT * FROM documentos_cumplimiento WHERE productor_id = ? ORDER BY fecha_emision_utc DESC';
    final rows = await _db
        .customSelect(
          query,
          variables:
              productorId == null ? [] : [Variable.withString(productorId)],
        )
        .get();
    return rows
        .map(
          (r) => DocumentoPredioModel(
            id: r.read<String>('id'),
            productorId: r.read<String>('productor_id'),
            tipoDocumento: r.read<String>('tipo_documento'),
            codigoReferencia: r.read<String>('codigo_referencia'),
            autoridad: r.read<String>('autoridad'),
            estadoDeclarado: EstadoDocumentoPredio.fromCodigo(
              r.read<String>('estado_declarado'),
            ),
            fechaEmisionUtc: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('fecha_emision_utc'),
              isUtc: true,
            ),
            fechaVencimientoUtc: r.readNullable<int>('fecha_vencimiento_utc') ==
                    null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(
                    r.read<int>('fecha_vencimiento_utc'),
                    isUtc: true,
                  ),
            observaciones: r.read<String>('observaciones'),
            esDemo: r.read<int>('es_demo') == 1,
          ),
        )
        .toList();
  }

  @override
  Future<DocumentoPredioModel> registrarDocumentoPredio({
    required String productorId,
    required String tipoDocumento,
    required String codigoReferencia,
    required String autoridad,
    required EstadoDocumentoPredio estadoDeclarado,
    required DateTime fechaEmisionUtc,
    DateTime? fechaVencimientoUtc,
    String observaciones = '',
  }) async {
    if (tipoDocumento.trim().isEmpty || codigoReferencia.trim().isEmpty) {
      throw const DomainValidationException(
        'Indica el tipo de documento y su código o número de referencia.',
      );
    }
    final id = _uuid.v4();
    await _db.customInsert(
      'INSERT INTO documentos_cumplimiento '
      '(id, productor_id, tipo_documento, codigo_referencia, autoridad, estado_declarado, fecha_emision_utc, fecha_vencimiento_utc, observaciones, es_demo) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0)',
      variables: [
        Variable.withString(id),
        Variable.withString(productorId),
        Variable.withString(tipoDocumento.trim()),
        Variable.withString(codigoReferencia.trim()),
        Variable.withString(
          autoridad.trim().isEmpty ? 'SENASAG' : autoridad.trim(),
        ),
        Variable.withString(estadoDeclarado.codigo),
        Variable.withInt(fechaEmisionUtc.toUtc().millisecondsSinceEpoch),
        fechaVencimientoUtc == null
            ? const Variable<Object>(null)
            : Variable.withInt(
                fechaVencimientoUtc.toUtc().millisecondsSinceEpoch,
              ),
        Variable.withString(observaciones.trim()),
      ],
    );

    return DocumentoPredioModel(
      id: id,
      productorId: productorId,
      tipoDocumento: tipoDocumento.trim(),
      codigoReferencia: codigoReferencia.trim(),
      autoridad: autoridad.trim().isEmpty ? 'SENASAG' : autoridad.trim(),
      estadoDeclarado: estadoDeclarado,
      fechaEmisionUtc: fechaEmisionUtc.toUtc(),
      fechaVencimientoUtc: fechaVencimientoUtc?.toUtc(),
      observaciones: observaciones.trim(),
    );
  }
}
