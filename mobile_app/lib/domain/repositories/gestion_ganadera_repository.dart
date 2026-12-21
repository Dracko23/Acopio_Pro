import '../models/ganaderia_models.dart';
import '../models/declaracion_entrega_model.dart';
import '../models/perfil_usuario.dart';

/// Contrato puro de dominio para la gestión ganadera integral por perfiles,
/// liquidaciones auditables, quesería artesanal y separación Modo DEMO / Modo Real.
abstract interface class GestionGanaderaRepository {
  Future<ConfiguracionPerfilModel> getConfiguracionPerfil();

  Future<void> guardarConfiguracionPerfil({
    required PerfilUsuario perfil,
    required ModoOperacion modo,
    String? productorActivoId,
  });

  /// Cambia a Modo Operativo Real eliminando únicamente registros marcados como DEMO.
  Future<void> activarModoRealLimpio();

  /// Restaura datos de demostración de Tarija claramente etiquetados como DEMO.
  Future<void> cargarDatosDemoTarija();

  // Compradores y tarifas configurables
  Future<List<CatalogoCompradorModel>> getCompradores();

  Future<void> actualizarTarifaComprador({
    required String compradorId,
    required double nuevaTarifaBs,
    required List<String> criteriosCalidad,
  });

  // Ordeño diario
  Future<List<RegistroOrdenoModel>> getRegistrosOrdeno({String? productorId});

  Future<RegistroOrdenoModel> registrarOrdeno({
    required String productorId,
    required DateTime fechaUtc,
    required TurnoOrdeno turno,
    required double litros,
    required int vacasEnOrdeno,
    required DestinoOrdeno destino,
    String observaciones = '',
  });

  // Declaraciones propias del productor (no son recepciones ni liquidaciones).
  Future<List<DeclaracionEntregaModel>> getDeclaracionesEntrega(
      {String? productorId});

  Future<DeclaracionEntregaModel> registrarDeclaracionEntrega({
    required String productorId,
    required DateTime fechaHoraUtc,
    required double litros,
    String? compradorNombre,
    String? origenOrdenoId,
    double? precioPactadoBs,
    String observaciones = '',
  });

  Future<DeclaracionEntregaModel> actualizarDeclaracionEntrega({
    required String declaracionId,
    required String productorId,
    required DateTime fechaHoraUtc,
    required double litros,
    String? compradorNombre,
    String? origenOrdenoId,
    double? precioPactadoBs,
    String observaciones = '',
  });

  Future<void> anularDeclaracionEntrega({
    required String declaracionId,
    required String productorId,
  });

  Stream<void> observarOrdenos();
  Future<void> editarOrdeno(
      {required String id,
      required String productorId,
      required double litros,
      required double anteriores});
  Future<void> eliminarOrdeno(String ordenoId);

  // Hato individual y eventos sanitarios
  Future<List<AnimalHatoModel>> getAnimales({String? productorId});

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
  });

  Future<List<EventoSanitarioModel>> getEventosSanitarios(
      {String? productorId});

  Future<EventoSanitarioModel> registrarEventoSanitario({
    required String animalId,
    required String productorId,
    required TipoEventoSanitario tipo,
    required DateTime fechaUtc,
    DateTime? proximoEventoUtc,
    required String descripcion,
    bool realizado = true,
  });

  // Gastos del ganado
  Future<List<GastoGanaderoModel>> getGastos({String? productorId});

  Future<GastoGanaderoModel> registrarGasto({
    required String productorId,
    required DateTime fechaUtc,
    required CategoriaGastoGanadero categoria,
    required String descripcion,
    required double montoBs,
  });

  Future<void> eliminarGasto(String gastoId);

  // Liquidaciones y pagos auditables
  Future<List<LiquidacionEntregaModel>> getLiquidaciones({String? productorId});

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
  });

  Future<void> actualizarEstadoLiquidacion({
    required String liquidacionId,
    required EstadoLiquidacion nuevoEstado,
    required PerfilUsuario perfilSolicitante,
    String? observaciones,
  });

  Future<MovimientoPagoModel> registrarMovimientoPago({
    required String liquidacionId,
    required double montoBs,
    required String metodoPago,
    required String referenciaComprobante,
    required PerfilUsuario perfilSolicitante,
    DateTime? fechaPagoUtc,
  });

  // Visitas en ruta (Acopiador)
  Future<List<VisitaRutaAcopiadorModel>> getVisitasRutaHoy();

  Future<VisitaRutaAcopiadorModel> registrarLlegadaProductor({
    required String productorId,
    String notas = '',
  });

  // Elaboraciones de quesería artesanal
  Future<List<ElaboracionQueseriaModel>> getElaboracionesQueseria();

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
  });

  Future<void> descontarInventarioQueseria({
    required String elaboracionId,
    required double cantidadVendida,
  });
}
