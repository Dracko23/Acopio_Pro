import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/ganaderia_models.dart';
import '../../../domain/models/declaracion_entrega_model.dart';
import '../../../domain/models/perfil_usuario.dart';
import '../../../domain/repositories/gestion_ganadera_repository.dart';
import '../../../domain/usecases/domain_validation_exception.dart';
import '../../../domain/usecases/ganaderia/gestion_ganadera_usecases.dart';

// -----------------------------------------------------------------------------
// EVENTOS UDF — GESTIÓN GANADERA POR PERFILES
// -----------------------------------------------------------------------------
abstract class GestionGanaderaEvent extends Equatable {
  const GestionGanaderaEvent();

  @override
  List<Object?> get props => [];
}

class CargarGestionGanaderaEvent extends GestionGanaderaEvent {
  const CargarGestionGanaderaEvent();
}

class CambiarPerfilActivoEvent extends GestionGanaderaEvent {
  const CambiarPerfilActivoEvent(this.perfil);
  final PerfilUsuario perfil;

  @override
  List<Object?> get props => [perfil];
}

class CambiarProductorActivoEvent extends GestionGanaderaEvent {
  const CambiarProductorActivoEvent(this.productorId);
  final String productorId;

  @override
  List<Object?> get props => [productorId];
}

class ActivarModoRealEvent extends GestionGanaderaEvent {
  const ActivarModoRealEvent();
}

class CargarModoDemoEvent extends GestionGanaderaEvent {
  const CargarModoDemoEvent();
}

class ActualizarTarifaCompradorEvent extends GestionGanaderaEvent {
  const ActualizarTarifaCompradorEvent({
    required this.compradorId,
    required this.nuevaTarifaBs,
    required this.criteriosCalidad,
  });

  final String compradorId;
  final double nuevaTarifaBs;
  final List<String> criteriosCalidad;

  @override
  List<Object?> get props => [compradorId, nuevaTarifaBs, criteriosCalidad];
}

class RegistrarOrdenoEvent extends GestionGanaderaEvent {
  const RegistrarOrdenoEvent({
    required this.productorId,
    required this.fechaUtc,
    required this.turno,
    required this.litros,
    required this.vacasEnOrdeno,
    required this.destino,
    this.observaciones = '',
  });

  final String productorId;
  final DateTime fechaUtc;
  final TurnoOrdeno turno;
  final double litros;
  final int vacasEnOrdeno;
  final DestinoOrdeno destino;
  final String observaciones;

  @override
  List<Object?> get props =>
      [productorId, fechaUtc, turno, litros, vacasEnOrdeno, destino];
}

class _CambioOrdenos extends GestionGanaderaEvent {
  const _CambioOrdenos();
}

class EditarOrdenoEvent extends GestionGanaderaEvent {
  const EditarOrdenoEvent(this.orden, this.litros);
  final RegistroOrdenoModel orden;
  final double litros;
  @override
  List<Object?> get props => [orden, litros];
}

class EliminarOrdenoEvent extends GestionGanaderaEvent {
  const EliminarOrdenoEvent(this.ordenoId);
  final String ordenoId;

  @override
  List<Object?> get props => [ordenoId];
}

class RegistrarDeclaracionEntregaEvent extends GestionGanaderaEvent {
  const RegistrarDeclaracionEntregaEvent({
    required this.productorId,
    required this.fechaHoraUtc,
    required this.litros,
    this.compradorNombre,
    this.origenOrdenoId,
    this.precioPactadoBs,
    this.observaciones = '',
  });

  final String productorId;
  final DateTime fechaHoraUtc;
  final double litros;
  final String? compradorNombre;
  final String? origenOrdenoId;
  final double? precioPactadoBs;
  final String observaciones;

  @override
  List<Object?> get props => [
        productorId,
        fechaHoraUtc,
        litros,
        compradorNombre,
        origenOrdenoId,
        precioPactadoBs,
        observaciones,
      ];
}

class AnularDeclaracionEntregaEvent extends GestionGanaderaEvent {
  const AnularDeclaracionEntregaEvent({
    required this.declaracionId,
    required this.productorId,
  });

  final String declaracionId;
  final String productorId;

  @override
  List<Object?> get props => [declaracionId, productorId];
}

class ActualizarDeclaracionEntregaEvent extends GestionGanaderaEvent {
  const ActualizarDeclaracionEntregaEvent({
    required this.declaracionId,
    required this.productorId,
    required this.fechaHoraUtc,
    required this.litros,
    this.compradorNombre,
    this.origenOrdenoId,
    this.precioPactadoBs,
    this.observaciones = '',
  });

  final String declaracionId;
  final String productorId;
  final DateTime fechaHoraUtc;
  final double litros;
  final String? compradorNombre;
  final String? origenOrdenoId;
  final double? precioPactadoBs;
  final String observaciones;

  @override
  List<Object?> get props => [
        declaracionId,
        productorId,
        fechaHoraUtc,
        litros,
        compradorNombre,
        origenOrdenoId,
        precioPactadoBs,
        observaciones,
      ];
}

class RegistrarAnimalEvent extends GestionGanaderaEvent {
  const RegistrarAnimalEvent({
    required this.productorId,
    required this.codigoIdentificacion,
    required this.nombre,
    required this.raza,
    required this.fechaNacimientoUtc,
    this.sexo = '',
    this.nacimientoExacto = false,
    required this.estadoProductivo,
    this.produccionIndividualLitros,
    this.totalPartos = 0,
    this.notas = '',
  });

  final String productorId;
  final String codigoIdentificacion;
  final String nombre;
  final String raza;
  final DateTime fechaNacimientoUtc;
  final String sexo;
  final bool nacimientoExacto;
  final EstadoProductivoAnimal estadoProductivo;
  final double? produccionIndividualLitros;
  final int totalPartos;
  final String notas;

  @override
  List<Object?> get props => [productorId, codigoIdentificacion, nombre, raza];
}

class RegistrarEventoSanitarioEvent extends GestionGanaderaEvent {
  const RegistrarEventoSanitarioEvent({
    required this.animalId,
    required this.productorId,
    required this.tipo,
    required this.fechaUtc,
    this.proximoEventoUtc,
    required this.descripcion,
    this.realizado = true,
  });

  final String animalId;
  final String productorId;
  final TipoEventoSanitario tipo;
  final DateTime fechaUtc;
  final DateTime? proximoEventoUtc;
  final String descripcion;
  final bool realizado;

  @override
  List<Object?> get props => [animalId, tipo, fechaUtc, descripcion];
}

class RegistrarGastoEvent extends GestionGanaderaEvent {
  const RegistrarGastoEvent({
    required this.productorId,
    required this.fechaUtc,
    required this.categoria,
    required this.descripcion,
    required this.montoBs,
  });

  final String productorId;
  final DateTime fechaUtc;
  final CategoriaGastoGanadero categoria;
  final String descripcion;
  final double montoBs;

  @override
  List<Object?> get props => [productorId, categoria, descripcion, montoBs];
}

class EliminarGastoEvent extends GestionGanaderaEvent {
  const EliminarGastoEvent(this.gastoId);
  final String gastoId;

  @override
  List<Object?> get props => [gastoId];
}

class CrearLiquidacionEntregaEvent extends GestionGanaderaEvent {
  const CrearLiquidacionEntregaEvent({
    required this.entregaId,
    required this.productorId,
    this.nombreComprador,
    required this.compradorId,
    required this.fechaEntregaUtc,
    required this.litros,
    required this.precioPactadoBs,
    this.descuentosBs = 0.0,
    this.observaciones = '',
  });

  final String entregaId;
  final String productorId;
  final String? nombreComprador;
  final String compradorId;
  final DateTime fechaEntregaUtc;
  final double litros;
  final double precioPactadoBs;
  final double descuentosBs;
  final String observaciones;

  @override
  List<Object?> get props =>
      [entregaId, productorId, compradorId, nombreComprador, litros];
}

class ActualizarEstadoLiquidacionEvent extends GestionGanaderaEvent {
  const ActualizarEstadoLiquidacionEvent({
    required this.liquidacionId,
    required this.nuevoEstado,
    this.observaciones,
  });

  final String liquidacionId;
  final EstadoLiquidacion nuevoEstado;
  final String? observaciones;

  @override
  List<Object?> get props => [liquidacionId, nuevoEstado];
}

class RegistrarMovimientoPagoEvent extends GestionGanaderaEvent {
  const RegistrarMovimientoPagoEvent({
    required this.liquidacionId,
    required this.montoBs,
    required this.metodoPago,
    required this.referenciaComprobante,
  });

  final String liquidacionId;
  final double montoBs;
  final String metodoPago;
  final String referenciaComprobante;

  @override
  List<Object?> get props =>
      [liquidacionId, montoBs, metodoPago, referenciaComprobante];
}

class RegistrarLlegadaRutaEvent extends GestionGanaderaEvent {
  const RegistrarLlegadaRutaEvent({
    required this.productorId,
    this.notas = '',
  });

  final String productorId;
  final String notas;

  @override
  List<Object?> get props => [productorId, notas];
}

class RegistrarElaboracionQueseriaEvent extends GestionGanaderaEvent {
  const RegistrarElaboracionQueseriaEvent({
    required this.producto,
    this.origenOrdenoId,
    required this.litrosLecheUsados,
    required this.cantidadObtenida,
    required this.costoLecheBs,
    required this.costoCuajoCultivosBs,
    required this.costoSalIngredientesBs,
    required this.costoEnvasesBs,
    required this.costoManoObraBs,
    required this.costoEnergiaGasBs,
    required this.mermasCantidad,
    required this.precioVentaUnitarioBs,
    required this.rendimientoConfigurado,
    this.notas = '',
  });

  final TipoDerivadoLacteo producto;
  final String? origenOrdenoId;
  final double litrosLecheUsados;
  final double cantidadObtenida;
  final double costoLecheBs;
  final double costoCuajoCultivosBs;
  final double costoSalIngredientesBs;
  final double costoEnvasesBs;
  final double costoManoObraBs;
  final double costoEnergiaGasBs;
  final double mermasCantidad;
  final double precioVentaUnitarioBs;
  final double rendimientoConfigurado;
  final String notas;

  @override
  List<Object?> get props =>
      [producto, origenOrdenoId, litrosLecheUsados, cantidadObtenida];
}

class DescontarInventarioQueseriaEvent extends GestionGanaderaEvent {
  const DescontarInventarioQueseriaEvent({
    required this.elaboracionId,
    required this.cantidadVendida,
  });

  final String elaboracionId;
  final double cantidadVendida;

  @override
  List<Object?> get props => [elaboracionId, cantidadVendida];
}

class LimpiarMensajeGestionEvent extends GestionGanaderaEvent {
  const LimpiarMensajeGestionEvent();
}

// -----------------------------------------------------------------------------
// ESTADO INMUTABLE — GESTIÓN GANADERA POR PERFILES
// -----------------------------------------------------------------------------
class GestionGanaderaState extends Equatable {
  const GestionGanaderaState({
    this.cargando = false,
    this.perfilActivo = PerfilUsuario.productor,
    this.modoOperacion = ModoOperacion.real,
    this.productorActivoId,
    this.compradores = const [],
    this.ordenos = const [],
    this.declaracionesEntrega = const [],
    this.animales = const [],
    this.eventosSanitarios = const [],
    this.gastos = const [],
    this.liquidaciones = const [],
    this.visitasRutaHoy = const [],
    this.elaboraciones = const [],
    this.mensajeExito,
    this.mensajeError,
  });

  final bool cargando;
  final PerfilUsuario perfilActivo;
  final ModoOperacion modoOperacion;
  final String? productorActivoId;
  final List<CatalogoCompradorModel> compradores;
  final List<RegistroOrdenoModel> ordenos;
  final List<DeclaracionEntregaModel> declaracionesEntrega;
  final List<AnimalHatoModel> animales;
  final List<EventoSanitarioModel> eventosSanitarios;
  final List<GastoGanaderoModel> gastos;
  final List<LiquidacionEntregaModel> liquidaciones;
  final List<VisitaRutaAcopiadorModel> visitasRutaHoy;
  final List<ElaboracionQueseriaModel> elaboraciones;
  final String? mensajeExito;
  final String? mensajeError;

  bool get esModoDemo => modoOperacion == ModoOperacion.demo;

  double get tarifaReferenciaPrincipalBs =>
      compradores.isEmpty ? 3.80 : compradores.first.tarifaReferenciaBs;

  List<RegistroOrdenoModel> get ordenosProductorActivo =>
      productorActivoId == null || productorActivoId!.isEmpty
          ? const []
          : ordenos.where((o) => o.productorId == productorActivoId).toList();

  List<AnimalHatoModel> get animalesProductorActivo =>
      productorActivoId == null || productorActivoId!.isEmpty
          ? const []
          : animales.where((a) => a.productorId == productorActivoId).toList();

  List<EventoSanitarioModel> get eventosProductorActivo =>
      productorActivoId == null || productorActivoId!.isEmpty
          ? const []
          : eventosSanitarios
              .where((e) => e.productorId == productorActivoId)
              .toList();

  List<GastoGanaderoModel> get gastosProductorActivo =>
      productorActivoId == null || productorActivoId!.isEmpty
          ? const []
          : gastos.where((g) => g.productorId == productorActivoId).toList();

  List<LiquidacionEntregaModel> get liquidacionesProductorActivo =>
      productorActivoId == null || productorActivoId!.isEmpty
          ? const []
          : liquidaciones
              .where((l) => l.productorId == productorActivoId)
              .toList();

  ResumenEconomicoProductor get resumenProductor =>
      GestionGanaderaUseCases.calcularResumenProductor(
        ordenos: ordenosProductorActivo,
        gastos: gastosProductorActivo,
        liquidaciones: liquidacionesProductorActivo,
        tarifaReferenciaBs: tarifaReferenciaPrincipalBs,
      );

  List<EventoSanitarioModel> get proximasActividadesSanitarias {
    final ahora = DateTime.now().toUtc();
    return eventosProductorActivo
        .where(
          (e) =>
              !e.realizado ||
              (e.proximoEventoUtc != null &&
                  e.proximoEventoUtc!
                      .isAfter(ahora.subtract(const Duration(days: 1)))),
        )
        .take(5)
        .toList();
  }

  bool yaVisitoProductorHoy(String productorId) =>
      visitasRutaHoy.any((v) => v.productorId == productorId);

  GestionGanaderaState copyWith({
    bool? cargando,
    PerfilUsuario? perfilActivo,
    ModoOperacion? modoOperacion,
    String? productorActivoId,
    List<CatalogoCompradorModel>? compradores,
    List<RegistroOrdenoModel>? ordenos,
    List<DeclaracionEntregaModel>? declaracionesEntrega,
    List<AnimalHatoModel>? animales,
    List<EventoSanitarioModel>? eventosSanitarios,
    List<GastoGanaderoModel>? gastos,
    List<LiquidacionEntregaModel>? liquidaciones,
    List<VisitaRutaAcopiadorModel>? visitasRutaHoy,
    List<ElaboracionQueseriaModel>? elaboraciones,
    String? mensajeExito,
    String? mensajeError,
    bool limpiarMensajes = false,
  }) {
    return GestionGanaderaState(
      cargando: cargando ?? this.cargando,
      perfilActivo: perfilActivo ?? this.perfilActivo,
      modoOperacion: modoOperacion ?? this.modoOperacion,
      productorActivoId: productorActivoId ?? this.productorActivoId,
      compradores: compradores ?? this.compradores,
      ordenos: ordenos ?? this.ordenos,
      declaracionesEntrega: declaracionesEntrega ?? this.declaracionesEntrega,
      animales: animales ?? this.animales,
      eventosSanitarios: eventosSanitarios ?? this.eventosSanitarios,
      gastos: gastos ?? this.gastos,
      liquidaciones: liquidaciones ?? this.liquidaciones,
      visitasRutaHoy: visitasRutaHoy ?? this.visitasRutaHoy,
      elaboraciones: elaboraciones ?? this.elaboraciones,
      mensajeExito:
          limpiarMensajes ? null : (mensajeExito ?? this.mensajeExito),
      mensajeError:
          limpiarMensajes ? null : (mensajeError ?? this.mensajeError),
    );
  }

  @override
  List<Object?> get props => [
        cargando,
        perfilActivo,
        modoOperacion,
        productorActivoId,
        compradores,
        ordenos,
        declaracionesEntrega,
        animales,
        eventosSanitarios,
        gastos,
        liquidaciones,
        visitasRutaHoy,
        elaboraciones,
        mensajeExito,
        mensajeError,
      ];
}

// -----------------------------------------------------------------------------
// BLOC UDF — GESTIÓN GANADERA POR PERFILES
// -----------------------------------------------------------------------------
class GestionGanaderaBloc
    extends Bloc<GestionGanaderaEvent, GestionGanaderaState> {
  GestionGanaderaBloc({required GestionGanaderaRepository repository})
      : _repository = repository,
        super(const GestionGanaderaState(cargando: true)) {
    on<CargarGestionGanaderaEvent>(_onCargar);
    on<CambiarPerfilActivoEvent>(_onCambiarPerfil);
    on<CambiarProductorActivoEvent>(_onCambiarProductor);
    on<ActivarModoRealEvent>(_onActivarModoReal);
    on<CargarModoDemoEvent>(_onCargarModoDemo);
    on<ActualizarTarifaCompradorEvent>(_onActualizarTarifa);
    on<RegistrarOrdenoEvent>(_onRegistrarOrdeno);
    on<_CambioOrdenos>((e, emit) async {
      try {
        final datos = await _repository.getRegistrosOrdeno();
        if (!emit.isDone) emit(state.copyWith(ordenos: datos));
      } catch (_) {
        if (!emit.isDone) {
          emit(state.copyWith(
              mensajeError: 'Vuelve a abrir el historial para actualizarlo.'));
        }
      }
    });
    _cambios = repository.observarOrdenos().listen((_) {
      if (!isClosed) add(const _CambioOrdenos());
    });
    on<EditarOrdenoEvent>((event, emit) => _ejecutarSeguro(emit, () async {
          final o = event.orden;
          await _repository.editarOrdeno(
              id: o.id,
              productorId: o.productorId,
              anteriores: o.litros,
              litros: event.litros);
          return 'Litros corregidos en este teléfono.';
        }));
    on<EliminarOrdenoEvent>(_onEliminarOrdeno);
    on<RegistrarDeclaracionEntregaEvent>(_onRegistrarDeclaracionEntrega);
    on<ActualizarDeclaracionEntregaEvent>(_onActualizarDeclaracionEntrega);
    on<AnularDeclaracionEntregaEvent>(_onAnularDeclaracionEntrega);
    on<RegistrarAnimalEvent>(_onRegistrarAnimal);
    on<RegistrarEventoSanitarioEvent>(_onRegistrarEventoSanitario);
    on<RegistrarGastoEvent>(_onRegistrarGasto);
    on<EliminarGastoEvent>(_onEliminarGasto);
    on<CrearLiquidacionEntregaEvent>(_onCrearLiquidacion);
    on<ActualizarEstadoLiquidacionEvent>(_onActualizarEstadoLiquidacion);
    on<RegistrarMovimientoPagoEvent>(_onRegistrarPago);
    on<RegistrarLlegadaRutaEvent>(_onRegistrarLlegada);
    on<RegistrarElaboracionQueseriaEvent>(_onRegistrarElaboracion);
    on<DescontarInventarioQueseriaEvent>(_onDescontarInventario);
    on<LimpiarMensajeGestionEvent>(
      (event, emit) => emit(state.copyWith(limpiarMensajes: true)),
    );
  }

  final GestionGanaderaRepository _repository;
  late final StreamSubscription<void> _cambios;
  @override
  Future<void> close() async {
    await _cambios.cancel();
    return super.close();
  }

  Future<void> _recargarTodo(
    Emitter<GestionGanaderaState> emit, {
    String? exito,
  }) async {
    final cfg = await _repository.getConfiguracionPerfil();
    final compradores = await _repository.getCompradores();
    final ordenos = await _repository.getRegistrosOrdeno();
    final declaraciones = await _repository.getDeclaracionesEntrega();
    final animales = await _repository.getAnimales();
    final eventos = await _repository.getEventosSanitarios();
    final gastos = await _repository.getGastos();
    final liquidaciones = await _repository.getLiquidaciones();
    final visitas = await _repository.getVisitasRutaHoy();
    final elaboraciones = await _repository.getElaboracionesQueseria();

    emit(
      state.copyWith(
        cargando: false,
        perfilActivo: cfg.perfilActivo,
        modoOperacion: cfg.modoOperacion,
        productorActivoId: cfg.productorActivoId,
        compradores: compradores,
        ordenos: ordenos,
        declaracionesEntrega: declaraciones,
        animales: animales,
        eventosSanitarios: eventos,
        gastos: gastos,
        liquidaciones: liquidaciones,
        visitasRutaHoy: visitas,
        elaboraciones: elaboraciones,
        limpiarMensajes: exito == null,
        mensajeExito: exito,
      ),
    );
  }

  Future<void> _ejecutarSeguro(
    Emitter<GestionGanaderaState> emit,
    Future<String> Function() accion,
  ) async {
    try {
      final mensaje = await accion();
      await _recargarTodo(emit, exito: mensaje);
    } on DomainValidationException catch (e) {
      emit(state.copyWith(limpiarMensajes: true, mensajeError: e.message));
    } catch (e) {
      emit(
        state.copyWith(
          limpiarMensajes: true,
          mensajeError: 'No se pudo completar la operación: $e',
        ),
      );
    }
  }

  Future<void> _onCargar(
    CargarGestionGanaderaEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    try {
      await _recargarTodo(emit);
    } catch (e) {
      emit(
        state.copyWith(
          cargando: false,
          mensajeError: 'Error cargando datos locales: $e',
        ),
      );
    }
  }

  Future<void> _onCambiarPerfil(
    CambiarPerfilActivoEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _repository.guardarConfiguracionPerfil(
      perfil: event.perfil,
      modo: state.modoOperacion,
      productorActivoId: state.productorActivoId,
    );
    emit(state.copyWith(perfilActivo: event.perfil, limpiarMensajes: true));
  }

  Future<void> _onCambiarProductor(
    CambiarProductorActivoEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _repository.guardarConfiguracionPerfil(
      perfil: state.perfilActivo,
      modo: state.modoOperacion,
      productorActivoId: event.productorId,
    );
    emit(state.copyWith(
        productorActivoId: event.productorId, limpiarMensajes: true));
  }

  Future<void> _onActivarModoReal(
    ActivarModoRealEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.activarModoRealLimpio();
      return 'Modo Operativo Real activado. Datos de demostración retirados.';
    });
  }

  Future<void> _onCargarModoDemo(
    CargarModoDemoEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.cargarDatosDemoTarija();
      return 'Datos de demostración de Tarija cargados (Modo DEMO).';
    });
  }

  Future<void> _onActualizarTarifa(
    ActualizarTarifaCompradorEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.actualizarTarifaComprador(
        compradorId: event.compradorId,
        nuevaTarifaBs: event.nuevaTarifaBs,
        criteriosCalidad: event.criteriosCalidad,
      );
      return 'Tarifa y criterios actualizados para futuras entregas.';
    });
  }

  Future<void> _onRegistrarOrdeno(
    RegistrarOrdenoEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.registrarOrdeno(
        productorId: event.productorId,
        fechaUtc: event.fechaUtc,
        turno: event.turno,
        litros: event.litros,
        vacasEnOrdeno: event.vacasEnOrdeno,
        destino: event.destino,
        observaciones: event.observaciones,
      );
      return 'Ordeño de ${event.litros.toStringAsFixed(1)} L guardado en el celular.';
    });
  }

  Future<void> _onEliminarOrdeno(
    EliminarOrdenoEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.eliminarOrdeno(event.ordenoId);
      return 'Registro de ordeño eliminado.';
    });
  }

  Future<void> _onRegistrarDeclaracionEntrega(
    RegistrarDeclaracionEntregaEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      final declaration = await _repository.registrarDeclaracionEntrega(
        productorId: event.productorId,
        fechaHoraUtc: event.fechaHoraUtc,
        litros: event.litros,
        compradorNombre: event.compradorNombre,
        origenOrdenoId: event.origenOrdenoId,
        precioPactadoBs: event.precioPactadoBs,
        observaciones: event.observaciones,
      );
      return 'Declaración guardada en este teléfono · ${declaration.litros.toStringAsFixed(1)} L por confirmar.';
    });
  }

  Future<void> _onAnularDeclaracionEntrega(
    AnularDeclaracionEntregaEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.anularDeclaracionEntrega(
        declaracionId: event.declaracionId,
        productorId: event.productorId,
      );
      return 'Declaración anulada; se conserva en la actividad.';
    });
  }

  Future<void> _onActualizarDeclaracionEntrega(
    ActualizarDeclaracionEntregaEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      final declaration = await _repository.actualizarDeclaracionEntrega(
        declaracionId: event.declaracionId,
        productorId: event.productorId,
        fechaHoraUtc: event.fechaHoraUtc,
        litros: event.litros,
        compradorNombre: event.compradorNombre,
        origenOrdenoId: event.origenOrdenoId,
        precioPactadoBs: event.precioPactadoBs,
        observaciones: event.observaciones,
      );
      return 'Declaración actualizada · ${declaration.litros.toStringAsFixed(1)} L.';
    });
  }

  Future<void> _onRegistrarAnimal(
    RegistrarAnimalEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.registrarAnimal(
        productorId: event.productorId,
        codigoIdentificacion: event.codigoIdentificacion,
        nombre: event.nombre,
        raza: event.raza,
        fechaNacimientoUtc: event.fechaNacimientoUtc,
        sexo: event.sexo,
        nacimientoExacto: event.nacimientoExacto,
        estadoProductivo: event.estadoProductivo,
        produccionIndividualLitros: event.produccionIndividualLitros,
        totalPartos: event.totalPartos,
        notas: event.notas,
      );
      return 'Animal "${event.nombre}" registrado en el hato.';
    });
  }

  Future<void> _onRegistrarEventoSanitario(
    RegistrarEventoSanitarioEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.registrarEventoSanitario(
        animalId: event.animalId,
        productorId: event.productorId,
        tipo: event.tipo,
        fechaUtc: event.fechaUtc,
        proximoEventoUtc: event.proximoEventoUtc,
        descripcion: event.descripcion,
        realizado: event.realizado,
      );
      return 'Evento sanitario (${event.tipo.etiqueta}) registrado.';
    });
  }

  Future<void> _onRegistrarGasto(
    RegistrarGastoEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.registrarGasto(
        productorId: event.productorId,
        fechaUtc: event.fechaUtc,
        categoria: event.categoria,
        descripcion: event.descripcion,
        montoBs: event.montoBs,
      );
      return 'Gasto de Bs ${event.montoBs.toStringAsFixed(2)} guardado.';
    });
  }

  Future<void> _onEliminarGasto(
    EliminarGastoEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.eliminarGasto(event.gastoId);
      return 'Gasto eliminado.';
    });
  }

  Future<void> _onCrearLiquidacion(
    CrearLiquidacionEntregaEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      final liq = await _repository.crearLiquidacionEntrega(
        nombreComprador: event.nombreComprador,
        entregaId: event.entregaId,
        productorId: event.productorId,
        compradorId: event.compradorId,
        fechaEntregaUtc: event.fechaEntregaUtc,
        litros: event.litros,
        precioPactadoBs: event.precioPactadoBs,
        descuentosBs: event.descuentosBs,
        observaciones: event.observaciones,
      );
      return 'Liquidación ${liq.comprobanteLocal} creada por Bs ${liq.totalEsperadoBs.toStringAsFixed(2)}.';
    });
  }

  Future<void> _onActualizarEstadoLiquidacion(
    ActualizarEstadoLiquidacionEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.actualizarEstadoLiquidacion(
        liquidacionId: event.liquidacionId,
        nuevoEstado: event.nuevoEstado,
        perfilSolicitante: state.perfilActivo,
        observaciones: event.observaciones,
      );
      return 'Estado actualizado a ${event.nuevoEstado.etiqueta}.';
    });
  }

  Future<void> _onRegistrarPago(
    RegistrarMovimientoPagoEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.registrarMovimientoPago(
        liquidacionId: event.liquidacionId,
        montoBs: event.montoBs,
        metodoPago: event.metodoPago,
        referenciaComprobante: event.referenciaComprobante,
        perfilSolicitante: state.perfilActivo,
      );
      return 'Pago de Bs ${event.montoBs.toStringAsFixed(2)} registrado con comprobante.';
    });
  }

  Future<void> _onRegistrarLlegada(
    RegistrarLlegadaRutaEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.registrarLlegadaProductor(
        productorId: event.productorId,
        notas: event.notas,
      );
      return 'Llegada al punto de recolección registrada.';
    });
  }

  Future<void> _onRegistrarElaboracion(
    RegistrarElaboracionQueseriaEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      final elab = await _repository.registrarElaboracionQueseria(
        producto: event.producto,
        origenOrdenoId: event.origenOrdenoId,
        litrosLecheUsados: event.litrosLecheUsados,
        cantidadObtenida: event.cantidadObtenida,
        costoLecheBs: event.costoLecheBs,
        costoCuajoCultivosBs: event.costoCuajoCultivosBs,
        costoSalIngredientesBs: event.costoSalIngredientesBs,
        costoEnvasesBs: event.costoEnvasesBs,
        costoManoObraBs: event.costoManoObraBs,
        costoEnergiaGasBs: event.costoEnergiaGasBs,
        mermasCantidad: event.mermasCantidad,
        precioVentaUnitarioBs: event.precioVentaUnitarioBs,
        rendimientoConfigurado: event.rendimientoConfigurado,
        notas: event.notas,
      );
      return 'Lote de ${elab.producto.etiqueta} guardado (${elab.cantidadVendible.toStringAsFixed(1)} ${elab.unidad} vendibles).';
    });
  }

  Future<void> _onDescontarInventario(
    DescontarInventarioQueseriaEvent event,
    Emitter<GestionGanaderaState> emit,
  ) async {
    await _ejecutarSeguro(emit, () async {
      await _repository.descontarInventarioQueseria(
        elaboracionId: event.elaboracionId,
        cantidadVendida: event.cantidadVendida,
      );
      return 'Salida de inventario registrada.';
    });
  }
}
