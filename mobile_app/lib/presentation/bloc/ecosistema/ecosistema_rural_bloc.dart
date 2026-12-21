import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/comunidad_rural_models.dart';
import '../../../domain/models/ecosistema_rural_models.dart';
import '../../../domain/repositories/ecosistema_rural_repository.dart';
import '../../../domain/usecases/domain_validation_exception.dart';

sealed class EcosistemaRuralEvent extends Equatable {
  const EcosistemaRuralEvent();
  @override
  List<Object?> get props => [];
}

final class CargarEcosistemaRuralEvent extends EcosistemaRuralEvent {
  const CargarEcosistemaRuralEvent({this.productorId});
  final String? productorId;
  @override
  List<Object?> get props => [productorId];
}

final class FiltrarComunidadEvent extends EcosistemaRuralEvent {
  const FiltrarComunidadEvent({
    this.categoria,
    this.limpiarCategoria = false,
    this.municipio,
    this.query,
    this.soloFavoritos,
  });

  final CategoriaComunidad? categoria;
  final bool limpiarCategoria;
  final String? municipio;
  final String? query;
  final bool? soloFavoritos;

  @override
  List<Object?> get props =>
      [categoria, limpiarCategoria, municipio, query, soloFavoritos];
}

final class CrearPublicacionComunidadEvent extends EcosistemaRuralEvent {
  const CrearPublicacionComunidadEvent({
    required this.titulo,
    required this.municipio,
    required this.comunidad,
    required this.categoria,
    required this.tipoExplotacion,
    required this.especie,
    required this.raza,
    required this.temporada,
    required this.problema,
    required this.solucionPropuesta,
    required this.resultadoObservado,
    required this.autorAlias,
    required this.procedencia,
  });

  final String titulo;
  final String municipio;
  final String comunidad;
  final CategoriaComunidad categoria;
  final String tipoExplotacion;
  final String especie;
  final String raza;
  final String temporada;
  final String problema;
  final String solucionPropuesta;
  final String resultadoObservado;
  final String autorAlias;
  final ProcedenciaPublicacion procedencia;

  @override
  List<Object?> get props => [titulo, municipio, categoria, procedencia];
}

final class ResponderPublicacionEvent extends EcosistemaRuralEvent {
  const ResponderPublicacionEvent({
    required this.publicacionId,
    required this.autorAlias,
    required this.procedencia,
    required this.contenido,
  });

  final String publicacionId;
  final String autorAlias;
  final ProcedenciaPublicacion procedencia;
  final String contenido;

  @override
  List<Object?> get props => [publicacionId, autorAlias, contenido];
}

final class VotarPublicacionEvent extends EcosistemaRuralEvent {
  const VotarPublicacionEvent(this.publicacionId);
  final String publicacionId;
  @override
  List<Object?> get props => [publicacionId];
}

final class AlternarFavoritoEvent extends EcosistemaRuralEvent {
  const AlternarFavoritoEvent(this.publicacionId);
  final String publicacionId;
  @override
  List<Object?> get props => [publicacionId];
}

final class ReportarPublicacionEvent extends EcosistemaRuralEvent {
  const ReportarPublicacionEvent({
    required this.publicacionId,
    required this.motivo,
  });

  final String publicacionId;
  final String motivo;

  @override
  List<Object?> get props => [publicacionId, motivo];
}

final class CambiarConsentimientoAnaliticaEvent extends EcosistemaRuralEvent {
  const CambiarConsentimientoAnaliticaEvent(this.autorizado);
  final bool autorizado;
  @override
  List<Object?> get props => [autorizado];
}

final class GuardarRecursoPredioEvent extends EcosistemaRuralEvent {
  const GuardarRecursoPredioEvent({
    required this.productorId,
    required this.municipio,
    required this.comunidad,
    required this.areaProductivaHa,
    required this.fuenteAgua,
    required this.estadoAgua,
    required this.diasReservaForraje,
    required this.cultivosForraje,
    required this.reservasAlimentoKg,
    required this.costoDieselTransporteBsMes,
    this.notas = '',
  });

  final String productorId;
  final String municipio;
  final String comunidad;
  final double areaProductivaHa;
  final String fuenteAgua;
  final EstadoRecursoHidrico estadoAgua;
  final int diasReservaForraje;
  final String cultivosForraje;
  final double reservasAlimentoKg;
  final double costoDieselTransporteBsMes;
  final String notas;

  @override
  List<Object?> get props => [productorId, municipio, estadoAgua, diasReservaForraje];
}

final class RegistrarIncidenciaClimaticaEvent extends EcosistemaRuralEvent {
  const RegistrarIncidenciaClimaticaEvent({
    required this.productorId,
    required this.municipio,
    required this.tipo,
    required this.origen,
    required this.descripcion,
    required this.perdidaEstimadaBs,
  });

  final String productorId;
  final String municipio;
  final String tipo;
  final OrigenInformacionTerritorial origen;
  final String descripcion;
  final double perdidaEstimadaBs;

  @override
  List<Object?> get props => [productorId, municipio, tipo, origen];
}

final class RegistrarDocumentoPredioEvent extends EcosistemaRuralEvent {
  const RegistrarDocumentoPredioEvent({
    required this.productorId,
    required this.tipoDocumento,
    required this.codigoReferencia,
    required this.autoridad,
    required this.estadoDeclarado,
    required this.fechaEmisionUtc,
    this.fechaVencimientoUtc,
    this.observaciones = '',
  });

  final String productorId;
  final String tipoDocumento;
  final String codigoReferencia;
  final String autoridad;
  final EstadoDocumentoPredio estadoDeclarado;
  final DateTime fechaEmisionUtc;
  final DateTime? fechaVencimientoUtc;
  final String observaciones;

  @override
  List<Object?> get props => [productorId, tipoDocumento, codigoReferencia];
}

final class LimpiarMensajeEcosistemaEvent extends EcosistemaRuralEvent {
  const LimpiarMensajeEcosistemaEvent();
}

class EcosistemaRuralState extends Equatable {
  const EcosistemaRuralState({
    this.cargando = true,
    this.consentimientoAnalitica = false,
    this.publicaciones = const [],
    this.recursosPredio = const [],
    this.incidencias = const [],
    this.documentos = const [],
    this.categoriaFiltro,
    this.municipioFiltro = 'Todos',
    this.queryComunidad = '',
    this.soloFavoritos = false,
    this.mensajeExito,
    this.mensajeError,
  });

  final bool cargando;
  final bool consentimientoAnalitica;
  final List<PublicacionComunidadModel> publicaciones;
  final List<RegistroRecursoPredioModel> recursosPredio;
  final List<IncidenciaClimaticaModel> incidencias;
  final List<DocumentoPredioModel> documentos;
  final CategoriaComunidad? categoriaFiltro;
  final String municipioFiltro;
  final String queryComunidad;
  final bool soloFavoritos;
  final String? mensajeExito;
  final String? mensajeError;

  RegistroRecursoPredioModel? get recursoActual =>
      recursosPredio.isNotEmpty ? recursosPredio.first : null;

  double get totalPerdidasClimaticasBs =>
      incidencias.fold(0.0, (sum, i) => sum + i.perdidaEstimadaBs);

  int get documentosEnAlerta => documentos
      .where(
        (d) =>
            d.estadoCalculado == EstadoDocumentoPredio.vencido ||
            d.estadoCalculado == EstadoDocumentoPredio.porVencer,
      )
      .length;

  List<PublicacionComunidadModel> get publicacionesFiltradas {
    final q = queryComunidad.trim().toLowerCase();
    return publicaciones.where((p) {
      if (soloFavoritos && !p.esFavorito) return false;
      if (categoriaFiltro != null && p.categoria != categoriaFiltro) {
        return false;
      }
      if (municipioFiltro != 'Todos' &&
          p.municipio.toLowerCase() != municipioFiltro.toLowerCase()) {
        return false;
      }
      if (q.isNotEmpty) {
        final texto =
            '${p.titulo} ${p.municipio} ${p.comunidad} ${p.problema} ${p.solucionPropuesta} ${p.raza} ${p.categoria.etiqueta}'
                .toLowerCase();
        if (!texto.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  EcosistemaRuralState copyWith({
    bool? cargando,
    bool? consentimientoAnalitica,
    List<PublicacionComunidadModel>? publicaciones,
    List<RegistroRecursoPredioModel>? recursosPredio,
    List<IncidenciaClimaticaModel>? incidencias,
    List<DocumentoPredioModel>? documentos,
    CategoriaComunidad? categoriaFiltro,
    bool limpiarCategoria = false,
    String? municipioFiltro,
    String? queryComunidad,
    bool? soloFavoritos,
    String? mensajeExito,
    String? mensajeError,
    bool limpiarMensajes = false,
  }) {
    return EcosistemaRuralState(
      cargando: cargando ?? this.cargando,
      consentimientoAnalitica:
          consentimientoAnalitica ?? this.consentimientoAnalitica,
      publicaciones: publicaciones ?? this.publicaciones,
      recursosPredio: recursosPredio ?? this.recursosPredio,
      incidencias: incidencias ?? this.incidencias,
      documentos: documentos ?? this.documentos,
      categoriaFiltro:
          limpiarCategoria ? null : (categoriaFiltro ?? this.categoriaFiltro),
      municipioFiltro: municipioFiltro ?? this.municipioFiltro,
      queryComunidad: queryComunidad ?? this.queryComunidad,
      soloFavoritos: soloFavoritos ?? this.soloFavoritos,
      mensajeExito:
          limpiarMensajes ? null : (mensajeExito ?? this.mensajeExito),
      mensajeError:
          limpiarMensajes ? null : (mensajeError ?? this.mensajeError),
    );
  }

  @override
  List<Object?> get props => [
        cargando,
        consentimientoAnalitica,
        publicaciones,
        recursosPredio,
        incidencias,
        documentos,
        categoriaFiltro,
        municipioFiltro,
        queryComunidad,
        soloFavoritos,
        mensajeExito,
        mensajeError,
      ];
}

class EcosistemaRuralBloc
    extends Bloc<EcosistemaRuralEvent, EcosistemaRuralState> {
  EcosistemaRuralBloc({required EcosistemaRuralRepository repository})
      : _repository = repository,
        super(const EcosistemaRuralState()) {
    on<CargarEcosistemaRuralEvent>(_onCargar);
    on<FiltrarComunidadEvent>(_onFiltrar);
    on<CrearPublicacionComunidadEvent>(_onCrearPublicacion);
    on<ResponderPublicacionEvent>(_onResponder);
    on<VotarPublicacionEvent>(_onVotar);
    on<AlternarFavoritoEvent>(_onFavorito);
    on<ReportarPublicacionEvent>(_onReportar);
    on<CambiarConsentimientoAnaliticaEvent>(_onCambiarConsentimiento);
    on<GuardarRecursoPredioEvent>(_onGuardarRecurso);
    on<RegistrarIncidenciaClimaticaEvent>(_onRegistrarIncidencia);
    on<RegistrarDocumentoPredioEvent>(_onRegistrarDocumento);
    on<LimpiarMensajeEcosistemaEvent>(
      (event, emit) => emit(state.copyWith(limpiarMensajes: true)),
    );
  }

  final EcosistemaRuralRepository _repository;

  Future<void> _recargar(
    Emitter<EcosistemaRuralState> emit, {
    String? exito,
  }) async {
    final consentimiento = await _repository.getConsentimientoAnalitica();
    final publicaciones = await _repository.getPublicacionesComunidad();
    final recursos = await _repository.getRecursosPredio();
    final incidencias = await _repository.getIncidenciasClimaticas();
    final documentos = await _repository.getDocumentosPredio();
    emit(
      state.copyWith(
        cargando: false,
        consentimientoAnalitica: consentimiento,
        publicaciones: publicaciones,
        recursosPredio: recursos,
        incidencias: incidencias,
        documentos: documentos,
        limpiarMensajes: exito == null,
        mensajeExito: exito,
      ),
    );
  }

  Future<void> _onCargar(
    CargarEcosistemaRuralEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) async {
    try {
      await _recargar(emit);
    } catch (e) {
      emit(state.copyWith(cargando: false, mensajeError: e.toString()));
    }
  }

  void _onFiltrar(
    FiltrarComunidadEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) {
    emit(
      state.copyWith(
        categoriaFiltro: event.categoria,
        limpiarCategoria: event.limpiarCategoria,
        municipioFiltro: event.municipio,
        queryComunidad: event.query,
        soloFavoritos: event.soloFavoritos,
      ),
    );
  }

  Future<void> _onCrearPublicacion(
    CrearPublicacionComunidadEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) async {
    try {
      await _repository.crearPublicacionComunidad(
        titulo: event.titulo,
        municipio: event.municipio,
        comunidad: event.comunidad,
        categoria: event.categoria,
        tipoExplotacion: event.tipoExplotacion,
        especie: event.especie,
        raza: event.raza,
        temporada: event.temporada,
        problema: event.problema,
        solucionPropuesta: event.solucionPropuesta,
        resultadoObservado: event.resultadoObservado,
        autorAlias: event.autorAlias,
        procedencia: event.procedencia,
      );
      await _recargar(emit, exito: 'Aporte publicado en Comunidad Rural.');
    } on DomainValidationException catch (e) {
      emit(state.copyWith(mensajeError: e.message));
    } catch (e) {
      emit(state.copyWith(mensajeError: 'No se pudo publicar: $e'));
    }
  }

  Future<void> _onResponder(
    ResponderPublicacionEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) async {
    try {
      await _repository.responderPublicacion(
        publicacionId: event.publicacionId,
        autorAlias: event.autorAlias,
        procedencia: event.procedencia,
        contenido: event.contenido,
      );
      await _recargar(emit, exito: 'Respuesta agregada al hilo.');
    } on DomainValidationException catch (e) {
      emit(state.copyWith(mensajeError: e.message));
    } catch (e) {
      emit(state.copyWith(mensajeError: 'Error al responder: $e'));
    }
  }

  Future<void> _onVotar(
    VotarPublicacionEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) async {
    await _repository.votarUtilPublicacion(event.publicacionId);
    await _recargar(emit, exito: 'Voto útil registrado.');
  }

  Future<void> _onFavorito(
    AlternarFavoritoEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) async {
    await _repository.alternarFavoritoPublicacion(event.publicacionId);
    await _recargar(emit);
  }

  Future<void> _onReportar(
    ReportarPublicacionEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) async {
    try {
      await _repository.reportarPublicacion(
        publicacionId: event.publicacionId,
        motivo: event.motivo,
      );
      await _recargar(
        emit,
        exito: 'Publicación reportada y ocultada preventivamente para revisión.',
      );
    } on DomainValidationException catch (e) {
      emit(state.copyWith(mensajeError: e.message));
    }
  }

  Future<void> _onCambiarConsentimiento(
    CambiarConsentimientoAnaliticaEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) async {
    await _repository.setConsentimientoAnalitica(event.autorizado);
    await _recargar(
      emit,
      exito: event.autorizado
          ? 'Analítica contextual Nivel 3 activada bajo tu consentimiento.'
          : 'Analítica contextual Nivel 3 desactivada (Opt-out).',
    );
  }

  Future<void> _onGuardarRecurso(
    GuardarRecursoPredioEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) async {
    try {
      await _repository.guardarRecursoPredio(
        productorId: event.productorId,
        municipio: event.municipio,
        comunidad: event.comunidad,
        areaProductivaHa: event.areaProductivaHa,
        fuenteAgua: event.fuenteAgua,
        estadoAgua: event.estadoAgua,
        diasReservaForraje: event.diasReservaForraje,
        cultivosForraje: event.cultivosForraje,
        reservasAlimentoKg: event.reservasAlimentoKg,
        costoDieselTransporteBsMes: event.costoDieselTransporteBsMes,
        notas: event.notas,
      );
      await _recargar(emit, exito: 'Estado de agua, forraje y predio guardado.');
    } on DomainValidationException catch (e) {
      emit(state.copyWith(mensajeError: e.message));
    }
  }

  Future<void> _onRegistrarIncidencia(
    RegistrarIncidenciaClimaticaEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) async {
    try {
      await _repository.registrarIncidenciaClimatica(
        productorId: event.productorId,
        municipio: event.municipio,
        tipo: event.tipo,
        origen: event.origen,
        descripcion: event.descripcion,
        perdidaEstimadaBs: event.perdidaEstimadaBs,
      );
      await _recargar(emit, exito: 'Incidencia climática registrada localmente.');
    } on DomainValidationException catch (e) {
      emit(state.copyWith(mensajeError: e.message));
    }
  }

  Future<void> _onRegistrarDocumento(
    RegistrarDocumentoPredioEvent event,
    Emitter<EcosistemaRuralState> emit,
  ) async {
    try {
      await _repository.registrarDocumentoPredio(
        productorId: event.productorId,
        tipoDocumento: event.tipoDocumento,
        codigoReferencia: event.codigoReferencia,
        autoridad: event.autoridad,
        estadoDeclarado: event.estadoDeclarado,
        fechaEmisionUtc: event.fechaEmisionUtc,
        fechaVencimientoUtc: event.fechaVencimientoUtc,
        observaciones: event.observaciones,
      );
      await _recargar(emit, exito: 'Documento guardado en tu carpeta personal.');
    } on DomainValidationException catch (e) {
      emit(state.copyWith(mensajeError: e.message));
    }
  }
}
