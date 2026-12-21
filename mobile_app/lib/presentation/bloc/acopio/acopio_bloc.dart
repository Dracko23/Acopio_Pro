import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/acopio/actualizar_entrega_usecase.dart';
import '../../../domain/usecases/acopio/eliminar_entrega_usecase.dart';
import '../../../domain/usecases/acopio/gestionar_productores_usecase.dart';
import '../../../domain/usecases/acopio/obtener_entregas_usecase.dart';
import '../../../domain/usecases/acopio/registrar_control_calidad_usecase.dart';
import '../../../domain/usecases/acopio/registrar_entrega_usecase.dart';
import '../../../domain/usecases/domain_validation_exception.dart';
import 'acopio_event.dart';
import 'acopio_state.dart';

/// BLoC de presentación para el módulo de acopio lechero.
///
/// Sigue la Regla de Dependencia de Clean Architecture: depende únicamente de
/// los casos de uso de `domain/usecases/acopio/` y nunca importa `data/` ni SQLite.
class AcopioBloc extends Bloc<AcopioEvent, AcopioState> {
  AcopioBloc({
    required ObtenerEntregasUseCase obtenerEntregas,
    required RegistrarEntregaUseCase registrarEntrega,
    required ActualizarEntregaUseCase actualizarEntrega,
    required EliminarEntregaUseCase eliminarEntrega,
    required RegistrarControlCalidadUseCase registrarControlCalidad,
    required GestionarProductoresUseCase gestionarProductores,
    CrearJornadaUseCase? crearJornada,
  })  : _obtenerEntregas = obtenerEntregas,
        _registrarEntrega = registrarEntrega,
        _actualizarEntrega = actualizarEntrega,
        _eliminarEntrega = eliminarEntrega,
        _registrarControlCalidad = registrarControlCalidad,
        _gestionarProductores = gestionarProductores,
        _crearJornada = crearJornada,
        super(const AcopioState()) {
    on<CargarAcopioEvent>(_onCargar);
    on<BuscarEntregasEvent>(_onBuscar);
    on<BuscarProductoresEvent>(_onBuscarProductores);
    on<CambiarFiltroAcopioEvent>(_onCambiarFiltro);
    on<CambiarFiltroFechaEvent>(_onCambiarFiltroFecha);
    on<CrearJornadaEvent>(_onCrearJornada);
    on<CrearEntregaEvent>(_onCrearEntrega);
    on<ActualizarEntregaEvent>(_onActualizarEntrega);
    on<RegistrarControlCalidadEvent>(_onRegistrarControlCalidad);
    on<EliminarEntregaEvent>(_onEliminarEntrega);
    on<CrearProductorRapidoEvent>(_onCrearProductorRapido);
    on<LimpiarMensajeAcopioEvent>(_onLimpiarMensaje);
  }

  final ObtenerEntregasUseCase _obtenerEntregas;
  final RegistrarEntregaUseCase _registrarEntrega;
  final ActualizarEntregaUseCase _actualizarEntrega;
  final EliminarEntregaUseCase _eliminarEntrega;
  final RegistrarControlCalidadUseCase _registrarControlCalidad;
  final GestionarProductoresUseCase _gestionarProductores;
  final CrearJornadaUseCase? _crearJornada;

  Future<void> _onCargar(
    CargarAcopioEvent event,
    Emitter<AcopioState> emit,
  ) async {
    emit(state.copyWith(status: AcopioStatus.cargando, clearError: true));
    try {
      final snapshot = await _obtenerEntregas();
      if (isClosed) return;

      emit(state.copyWith(
        status: AcopioStatus.cargado,
        entregas: snapshot.entregas,
        centros: snapshot.centros,
        rutas: snapshot.rutas,
        jornadas: snapshot.jornadas,
        productores: snapshot.productores,
        recolectores: snapshot.recolectores,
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

  Future<void> _onCrearJornada(
    CrearJornadaEvent event,
    Emitter<AcopioState> emit,
  ) async {
    emit(state.copyWith(
      status: AcopioStatus.guardando,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      final crear = _crearJornada;
      if (crear == null) {
        throw StateError('La creación de jornadas no está disponible.');
      }
      await crear(
        rutaAcopioId: event.rutaAcopioId,
        recolectorId: event.recolectorId,
        fechaJornada: event.fechaJornada,
        turno: event.turno,
      );
      final snapshot = await _obtenerEntregas();
      if (isClosed) return;
      emit(state.copyWith(
        status: AcopioStatus.cargado,
        entregas: snapshot.entregas,
        centros: snapshot.centros,
        rutas: snapshot.rutas,
        jornadas: snapshot.jornadas,
        productores: snapshot.productores,
        recolectores: snapshot.recolectores,
        successMessage: 'Jornada abierta y guardada en este equipo.',
        clearError: true,
      ));
    } on DomainValidationException catch (error) {
      emit(state.copyWith(
          status: AcopioStatus.error, errorMessage: error.message));
    } on ArgumentError catch (error) {
      emit(state.copyWith(
          status: AcopioStatus.error,
          errorMessage:
              error.message?.toString() ?? 'Revisa los datos de la jornada.'));
    } catch (_) {
      emit(state.copyWith(
          status: AcopioStatus.error,
          errorMessage: 'No se pudo crear la jornada. Intenta de nuevo.'));
    }
  }

  Future<void> _onCrearEntrega(
    CrearEntregaEvent event,
    Emitter<AcopioState> emit,
  ) async {
    emit(state.copyWith(
      status: AcopioStatus.guardando,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      final entregas = await _registrarEntrega(
        RegistrarEntregaParams(
          jornadaId: event.jornadaId,
          productorId: event.productorId,
          recolectorId: event.recolectorId,
          codigoLoteTrazabilidad: event.codigoLoteTrazabilidad,
          origenOrdenoId: event.origenOrdenoId,
          declaracionId: event.declaracionId,
          litrosRechazados: event.litrosRechazados,
          cantidadLitros: event.cantidadLitros,
          tipoEnvase: event.tipoEnvase,
          estadoOperativo: event.estadoOperativo,
          observaciones: event.observaciones,
          temperaturaCelsius: event.temperaturaCelsius,
          pruebaAlcoholAprobada: event.pruebaAlcoholAprobada,
          densidad: event.densidad,
          motivoRechazo: event.motivoRechazo,
          observacionesCalidad: event.observacionesCalidad,
        ),
      );
      if (isClosed) return;
      emit(state.copyWith(
        status: AcopioStatus.cargado,
        entregas: entregas,
        successMessage: 'Entrega guardada en este dispositivo.',
        clearError: true,
      ));
    } on DomainValidationException catch (e) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: e.message,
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
    emit(state.copyWith(
      status: AcopioStatus.guardando,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      final entregas = await _actualizarEntrega(
        ActualizarEntregaParams(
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
        ),
      );
      emit(state.copyWith(
        status: AcopioStatus.cargado,
        entregas: entregas,
        successMessage:
            'Entrega ${event.codigoLoteTrazabilidad} actualizada correctamente.',
        clearError: true,
      ));
    } on DomainValidationException catch (e) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: e.message,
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
    emit(state.copyWith(
      status: AcopioStatus.guardando,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      final entregas = await _registrarControlCalidad(
        RegistrarControlCalidadParams(
          entregaId: event.entregaId,
          temperaturaCelsius: event.temperaturaCelsius,
          pruebaAlcoholAprobada: event.pruebaAlcoholAprobada,
          densidad: event.densidad,
          nuevoEstadoOperativo: event.nuevoEstadoOperativo,
          motivoRechazo: event.motivoRechazo,
          observaciones: event.observaciones,
        ),
      );
      emit(state.copyWith(
        status: AcopioStatus.cargado,
        entregas: entregas,
        successMessage:
            'Control de calidad registrado (${event.nuevoEstadoOperativo.etiqueta}).',
        clearError: true,
      ));
    } on DomainValidationException catch (e) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: e.message,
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
      final entregas = await _eliminarEntrega(event.entregaId);
      if (isClosed) return;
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
    try {
      final resultado = await _gestionarProductores.registrar(
        RegistrarProductorParams(
          rutaAcopioId: event.rutaAcopioId,
          nombreCompleto: event.nombreCompleto,
          comunidad: event.comunidad,
          documentoIdentidad: event.documentoIdentidad,
          telefono: event.telefono,
          razaPredominante: event.razaPredominante,
          totalCabezas: event.totalCabezas,
          vacasEnOrdeno: event.vacasEnOrdeno,
          estadoSanitarioHato: event.estadoSanitarioHato,
        ),
      );
      emit(state.copyWith(
        status: AcopioStatus.cargado,
        productores: resultado.productores,
        ultimoProductorCreadoId: resultado.nuevoProductor.id,
        successMessage:
            'Productor ${resultado.nuevoProductor.nombreCompleto} registrado en ${resultado.nuevoProductor.comunidad}.',
        clearError: true,
      ));
    } on DomainValidationException catch (e) {
      emit(state.copyWith(
        status: AcopioStatus.error,
        errorMessage: e.message,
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
}
