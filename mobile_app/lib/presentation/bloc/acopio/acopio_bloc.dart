import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/validators.dart';
import '../../../data/repositories/acopio_repository.dart';
import '../../../domain/models/estado_operativo.dart';
import 'acopio_event.dart';
import 'acopio_state.dart';

class AcopioBloc extends Bloc<AcopioEvent, AcopioState> {
  AcopioBloc({required AcopioRepository repository})
      : _repository = repository,
        super(const AcopioState()) {
    on<CargarAcopioEvent>(_onCargar);
    on<BuscarEntregasEvent>(_onBuscar);
    on<BuscarProductoresEvent>(_onBuscarProductores);
    on<CambiarFiltroAcopioEvent>(_onCambiarFiltro);
    on<CambiarFiltroFechaEvent>(_onCambiarFiltroFecha);
    on<CrearEntregaEvent>(_onCrearEntrega);
    on<ActualizarEntregaEvent>(_onActualizarEntrega);
    on<RegistrarControlCalidadEvent>(_onRegistrarControlCalidad);
    on<EliminarEntregaEvent>(_onEliminarEntrega);
    on<CrearProductorRapidoEvent>(_onCrearProductorRapido);
    on<LimpiarMensajeAcopioEvent>(_onLimpiarMensaje);
  }

  final AcopioRepository _repository;

  Future<void> _onCargar(
    CargarAcopioEvent event,
    Emitter<AcopioState> emit,
  ) async {
    emit(state.copyWith(status: AcopioStatus.cargando, clearError: true));
    try {
      final entregas = await _repository.getEntregasConCalidad();
      final centros = await _repository.getCentrosAcopio();
      final rutas = await _repository.getRutas();
      final jornadas = await _repository.getJornadas();
      final productores = await _repository.getProductores();
      final recolectores = await _repository.getRecolectores();

      emit(state.copyWith(
        status: AcopioStatus.cargado,
        entregas: entregas,
        centros: centros,
        rutas: rutas,
        jornadas: jornadas,
        productores: productores,
        recolectores: recolectores,
        clearError: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: 'No se pudieron cargar los registros locales.',
      ));
    }
  }

  void _onBuscar(BuscarEntregasEvent event, Emitter<AcopioState> emit) {
    emit(state.copyWith(queryBusqueda: event.query));
  }

  void _onBuscarProductores(
    BuscarProductoresEvent event,
    Emitter<AcopioState> emit,
  ) {
    emit(state.copyWith(queryProductores: event.query));
  }

  void _onCambiarFiltro(
    CambiarFiltroAcopioEvent event,
    Emitter<AcopioState> emit,
  ) {
    emit(state.copyWith(filtroActivo: event.filtro));
  }

  void _onCambiarFiltroFecha(
    CambiarFiltroFechaEvent event,
    Emitter<AcopioState> emit,
  ) {
    emit(state.copyWith(filtroFecha: event.filtroFecha));
  }

  Future<void> _onCrearEntrega(
    CrearEntregaEvent event,
    Emitter<AcopioState> emit,
  ) async {
    final validationError = _validarDatosEntrega(
      codigoLote: event.codigoLoteTrazabilidad,
      litros: event.cantidadLitros,
      temperaturaC: event.temperaturaCelsius,
      densidad: event.densidad,
      alcoholAprobado: event.pruebaAlcoholAprobada,
      motivoRechazo: event.motivoRechazo,
      tipoEnvase: event.tipoEnvase,
      estadoOperativo: event.estadoOperativo,
    );
    if (validationError != null) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: validationError,
      ));
      return;
    }

    emit(state.copyWith(
      status: AcopioStatus.guardando,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      await _repository.crearEntrega(
        jornadaId: event.jornadaId,
        productorId: event.productorId,
        recolectorId: event.recolectorId,
        codigoLoteTrazabilidad: event.codigoLoteTrazabilidad,
        cantidadLitros: event.cantidadLitros,
        tipoEnvase: event.tipoEnvase,
        estadoOperativo: event.estadoOperativo,
        observaciones: event.observaciones,
        temperaturaCelsius: event.temperaturaCelsius,
        pruebaAlcoholAprobada: event.pruebaAlcoholAprobada,
        densidad: event.densidad,
        motivoRechazo: event.motivoRechazo,
        observacionesCalidad: event.observacionesCalidad,
      );
      final entregas = await _repository.getEntregasConCalidad();
      emit(state.copyWith(
        status: AcopioStatus.cargado,
        entregas: entregas,
        successMessage:
            'Entrega ${event.codigoLoteTrazabilidad} guardada en SQLite (PENDIENTE).',
        clearError: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage:
            'No se pudo guardar la entrega. Verifica que el código de lote no esté duplicado.',
      ));
    }
  }

  Future<void> _onActualizarEntrega(
    ActualizarEntregaEvent event,
    Emitter<AcopioState> emit,
  ) async {
    final validationError = _validarDatosEntrega(
      codigoLote: event.codigoLoteTrazabilidad,
      litros: event.cantidadLitros,
      temperaturaC: event.temperaturaCelsius,
      densidad: event.densidad,
      alcoholAprobado: event.pruebaAlcoholAprobada,
      motivoRechazo: event.motivoRechazo,
      tipoEnvase: event.tipoEnvase,
      estadoOperativo: event.estadoOperativo,
    );
    if (validationError != null) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: validationError,
      ));
      return;
    }

    emit(state.copyWith(
      status: AcopioStatus.guardando,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      await _repository.actualizarEntrega(
        entregaId: event.entregaId,
        controlId: event.controlId,
        jornadaId: event.jornadaId,
        productorId: event.productorId,
        recolectorId: event.recolectorId,
        codigoLoteTrazabilidad: event.codigoLoteTrazabilidad,
        cantidadLitros: event.cantidadLitros,
        tipoEnvase: event.tipoEnvase,
        estadoOperativo: event.estadoOperativo,
        observaciones: event.observaciones,
        temperaturaCelsius: event.temperaturaCelsius,
        pruebaAlcoholAprobada: event.pruebaAlcoholAprobada,
        densidad: event.densidad,
        motivoRechazo: event.motivoRechazo,
        observacionesCalidad: event.observacionesCalidad,
      );
      final entregas = await _repository.getEntregasConCalidad();
      emit(state.copyWith(
        status: AcopioStatus.cargado,
        entregas: entregas,
        successMessage:
            'Entrega ${event.codigoLoteTrazabilidad} actualizada correctamente.',
        clearError: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: 'No se pudieron guardar los cambios de la entrega.',
      ));
    }
  }

  Future<void> _onRegistrarControlCalidad(
    RegistrarControlCalidadEvent event,
    Emitter<AcopioState> emit,
  ) async {
    final validationError =
        LactoValidators.validateTemperatura(event.temperaturaCelsius) ??
            LactoValidators.validateDensidad(event.densidad) ??
            LactoValidators.validateMotivoRechazo(
              temperaturaC: event.temperaturaCelsius,
              pruebaAlcoholAprobada: event.pruebaAlcoholAprobada,
              motivo: event.motivoRechazo,
              estadoOperativo: event.nuevoEstadoOperativo,
            );
    if (validationError != null) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: validationError,
      ));
      return;
    }

    emit(state.copyWith(
      status: AcopioStatus.guardando,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      await _repository.registrarControlCalidadAdicional(
        entregaId: event.entregaId,
        temperaturaCelsius: event.temperaturaCelsius,
        pruebaAlcoholAprobada: event.pruebaAlcoholAprobada,
        densidad: event.densidad,
        nuevoEstadoOperativo: event.nuevoEstadoOperativo,
        motivoRechazo: event.motivoRechazo,
        observaciones: event.observaciones,
      );
      final entregas = await _repository.getEntregasConCalidad();
      emit(state.copyWith(
        status: AcopioStatus.cargado,
        entregas: entregas,
        successMessage:
            'Control de calidad registrado (${event.nuevoEstadoOperativo.etiqueta}).',
        clearError: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: 'No se pudo registrar el control de calidad.',
      ));
    }
  }

  Future<void> _onEliminarEntrega(
    EliminarEntregaEvent event,
    Emitter<AcopioState> emit,
  ) async {
    emit(state.copyWith(
      status: AcopioStatus.guardando,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      await _repository.eliminarEntrega(event.entregaId);
      final entregas = await _repository.getEntregasConCalidad();
      emit(state.copyWith(
        status: AcopioStatus.cargado,
        entregas: entregas,
        successMessage: 'Entrega y controles asociados eliminados.',
        clearError: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: 'No se pudo eliminar la entrega seleccionada.',
      ));
    }
  }

  Future<void> _onCrearProductorRapido(
    CrearProductorRapidoEvent event,
    Emitter<AcopioState> emit,
  ) async {
    if (event.nombreCompleto.trim().length < 3 ||
        event.comunidad.trim().isEmpty) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: 'Ingresa el nombre completo y la comunidad del productor.',
      ));
      return;
    }

    try {
      final nuevo = await _repository.crearProductorLocal(
        rutaAcopioId: event.rutaAcopioId,
        nombreCompleto: event.nombreCompleto,
        comunidad: event.comunidad,
        documentoIdentidad: event.documentoIdentidad,
        telefono: event.telefono,
      );
      final productores = await _repository.getProductores();
      emit(state.copyWith(
        status: AcopioStatus.cargado,
        productores: productores,
        ultimoProductorCreadoId: nuevo.id,
        successMessage:
            'Productor ${nuevo.nombreCompleto} registrado en ${nuevo.comunidad}.',
        clearError: true,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: 'No se pudo registrar al productor.',
      ));
    }
  }

  void _onLimpiarMensaje(
    LimpiarMensajeAcopioEvent event,
    Emitter<AcopioState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  String? _validarDatosEntrega({
    required String codigoLote,
    required double litros,
    required double temperaturaC,
    required double densidad,
    required bool alcoholAprobado,
    required String? motivoRechazo,
    required String tipoEnvase,
    required EstadoOperativoEntrega estadoOperativo,
  }) {
    return LactoValidators.validateCodigoLote(codigoLote) ??
        LactoValidators.validateLitros(litros) ??
        LactoValidators.validateTemperatura(temperaturaC) ??
        LactoValidators.validateDensidad(densidad) ??
        LactoValidators.validateTipoEnvase(tipoEnvase) ??
        LactoValidators.validateMotivoRechazo(
          temperaturaC: temperaturaC,
          pruebaAlcoholAprobada: alcoholAprobado,
          motivo: motivoRechazo,
          estadoOperativo: estadoOperativo,
        );
  }
}
