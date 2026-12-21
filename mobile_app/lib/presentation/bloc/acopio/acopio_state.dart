import 'package:equatable/equatable.dart';

import '../../../domain/models/entrega_con_calidad.dart';
import '../../../domain/models/estado_operativo.dart';
import '../../../domain/models/estado_sincronizacion.dart';
import '../../../domain/models/queseria_costos_models.dart';

enum AcopioStatus { inicial, cargando, cargado, guardando, error }

enum FiltroAcopio {
  todos('Todos'),
  aceptadas('Aceptadas'),
  observadas('Observadas'),
  rechazadas('Rechazadas'),
  pendienteRevision('Por revisar'),
  sinEnviar('Sin sincronizar');

  const FiltroAcopio(this.etiqueta);
  final String etiqueta;
}

enum FiltroFecha {
  todas('Todas las fechas'),
  hoy('Hoy'),
  ayer('Ayer');

  const FiltroFecha(this.etiqueta);
  final String etiqueta;
}

class AcopioState extends Equatable {
  const AcopioState({
    this.status = AcopioStatus.inicial,
    this.entregas = const [],
    this.centros = const [],
    this.rutas = const [],
    this.jornadas = const [],
    this.productores = const [],
    this.recolectores = const [],
    this.queryBusqueda = '',
    this.queryProductores = '',
    this.filtroActivo = FiltroAcopio.todos,
    this.filtroFecha = FiltroFecha.todas,
    this.errorMessage,
    this.successMessage,
    this.ultimoProductorCreadoId,
  });

  final AcopioStatus status;
  final List<EntregaConCalidad> entregas;
  final List<CentroAcopioModel> centros;
  final List<RutaAcopioModel> rutas;
  final List<JornadaModel> jornadas;
  final List<ProductorModel> productores;
  final List<RecolectorModel> recolectores;
  final String queryBusqueda;
  final String queryProductores;
  final FiltroAcopio filtroActivo;
  final FiltroFecha filtroFecha;
  final String? errorMessage;
  final String? successMessage;
  final String? ultimoProductorCreadoId;

  JornadaModel? get jornadaActiva {
    final now = DateTime.now();
    final candidatas = jornadas.where((j) {
      final fecha = j.fechaJornada.toLocal();
      return j.estadoJornada == 'ABIERTA' &&
          fecha.year == now.year &&
          fecha.month == now.month &&
          fecha.day == now.day;
    }).toList();
    return candidatas.length == 1 ? candidatas.single : null;
  }

  List<ProductorModel> get productoresFiltrados {
    final q = queryProductores.trim().toLowerCase();
    if (q.isEmpty) return productores;
    return productores.where((p) {
      return p.nombreCompleto.toLowerCase().contains(q) ||
          p.comunidad.toLowerCase().contains(q) ||
          p.codigoProductor.toLowerCase().contains(q) ||
          p.rutaNombre.toLowerCase().contains(q);
    }).toList();
  }

  List<EntregaConCalidad> get entregasFiltradas {
    final q = queryBusqueda.trim().toLowerCase();
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final ayer = hoy.subtract(const Duration(days: 1));

    return entregas.where((e) {
      final matchesFilter = switch (filtroActivo) {
        FiltroAcopio.todos => true,
        FiltroAcopio.aceptadas =>
          e.estadoOperativo == EstadoOperativoEntrega.aceptada,
        FiltroAcopio.observadas =>
          e.estadoOperativo == EstadoOperativoEntrega.observada,
        FiltroAcopio.rechazadas =>
          e.estadoOperativo == EstadoOperativoEntrega.rechazada,
        FiltroAcopio.pendienteRevision =>
          e.estadoOperativo == EstadoOperativoEntrega.pendienteRevision ||
              e.estadoOperativo == EstadoOperativoEntrega.registrada,
        FiltroAcopio.sinEnviar =>
          e.estadoSync != EstadoSincronizacion.sincronizado,
      };
      if (!matchesFilter) return false;

      if (filtroFecha != FiltroFecha.todas) {
        final local = e.fechaHoraEntrega.toLocal();
        final soloFecha = DateTime(local.year, local.month, local.day);
        if (filtroFecha == FiltroFecha.hoy && soloFecha != hoy) return false;
        if (filtroFecha == FiltroFecha.ayer && soloFecha != ayer) return false;
      }

      if (q.isEmpty) return true;
      return e.productorNombre.toLowerCase().contains(q) ||
          e.productorCodigo.toLowerCase().contains(q) ||
          e.comunidad.toLowerCase().contains(q) ||
          e.codigoLoteTrazabilidad.toLowerCase().contains(q) ||
          e.rutaNombre.toLowerCase().contains(q);
    }).toList();
  }

  double get totalLitrosAceptados => entregas.fold(
        0.0,
        (sum, e) => sum + e.litrosAceptados,
      );

  double get totalLitrosRechazados => entregas.fold(
        0.0,
        (sum, e) => sum + e.rechazoTotal,
      );

  int get totalEntregas => entregas.length;

  int get totalSinEnviar => entregas
      .where((e) => e.estadoSync != EstadoSincronizacion.sincronizado)
      .length;

  int get totalAceptadas => entregas
      .where((e) => e.estadoOperativo == EstadoOperativoEntrega.aceptada)
      .length;

  int get totalObservadas => entregas
      .where((e) => e.estadoOperativo == EstadoOperativoEntrega.observada)
      .length;

  int get totalRechazadas => entregas
      .where((e) => e.estadoOperativo == EstadoOperativoEntrega.rechazada)
      .length;

  int get totalPendienteRevision => entregas
      .where(
        (e) =>
            e.estadoOperativo == EstadoOperativoEntrega.pendienteRevision ||
            e.estadoOperativo == EstadoOperativoEntrega.registrada,
      )
      .length;

  int entregasDeProductor(String productorId) =>
      entregas.where((e) => e.productorId == productorId).length;

  double get totalLitrosPlantaIndustrial => entregas.fold(
        0.0,
        (sum, e) =>
            sum +
            (e.destinoSugerido == DestinoLecheTarija.plantaIndustrial
                ? e.litrosAceptados
                : 0.0),
      );

  double get totalLitrosQueseriaArtesanal => entregas.fold(
        0.0,
        (sum, e) =>
            sum +
            (e.destinoSugerido == DestinoLecheTarija.queseriaArtesanal
                ? e.litrosAceptados
                : 0.0),
      );

  double get totalValorLiquidacionBs => entregas.fold(
        0.0,
        (sum, e) => sum + e.montoEstimadoBs,
      );

  int get totalVacasEnOrdeno =>
      productores.fold(0, (sum, p) => sum + p.vacasEnOrdeno);

  int get totalCabezasHato =>
      productores.fold(0, (sum, p) => sum + p.totalCabezas);

  double litrosUtilesDeProductor(String productorId) => entregas
      .where((e) => e.productorId == productorId && !e.esRechazada)
      .fold(0.0, (sum, e) => sum + e.litrosAceptados);

  double saldoPorCobrarProductorBs(String productorId) => entregas
      .where((e) => e.productorId == productorId && !e.esRechazada)
      .fold(0.0, (sum, e) => sum + e.montoEstimadoBs);

  double saldoPendienteSyncProductorBs(String productorId) => entregas
      .where(
        (e) =>
            e.productorId == productorId &&
            !e.esRechazada &&
            e.estaPendienteSync,
      )
      .fold(0.0, (sum, e) => sum + e.montoEstimadoBs);

  AcopioState copyWith({
    AcopioStatus? status,
    List<EntregaConCalidad>? entregas,
    List<CentroAcopioModel>? centros,
    List<RutaAcopioModel>? rutas,
    List<JornadaModel>? jornadas,
    List<ProductorModel>? productores,
    List<RecolectorModel>? recolectores,
    String? queryBusqueda,
    String? queryProductores,
    FiltroAcopio? filtroActivo,
    FiltroFecha? filtroFecha,
    String? errorMessage,
    String? successMessage,
    String? ultimoProductorCreadoId,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return AcopioState(
      status: status ?? this.status,
      entregas: entregas ?? this.entregas,
      centros: centros ?? this.centros,
      rutas: rutas ?? this.rutas,
      jornadas: jornadas ?? this.jornadas,
      productores: productores ?? this.productores,
      recolectores: recolectores ?? this.recolectores,
      queryBusqueda: queryBusqueda ?? this.queryBusqueda,
      queryProductores: queryProductores ?? this.queryProductores,
      filtroActivo: filtroActivo ?? this.filtroActivo,
      filtroFecha: filtroFecha ?? this.filtroFecha,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      ultimoProductorCreadoId:
          ultimoProductorCreadoId ?? this.ultimoProductorCreadoId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        entregas,
        centros,
        rutas,
        jornadas,
        productores,
        recolectores,
        queryBusqueda,
        queryProductores,
        filtroActivo,
        filtroFecha,
        errorMessage,
        successMessage,
        ultimoProductorCreadoId,
      ];
}
