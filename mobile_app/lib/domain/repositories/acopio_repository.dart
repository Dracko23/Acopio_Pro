import '../models/entrega_con_calidad.dart';
import '../models/estado_operativo.dart';

/// Contrato puro de dominio para la persistencia del acopio lechero.
///
/// No depende de Flutter, Drift, SQLite ni HTTP.
abstract interface class AcopioRepository {
  Future<List<CentroAcopioModel>> getCentrosAcopio();

  Future<List<RutaAcopioModel>> getRutas();

  Future<List<JornadaModel>> getJornadas();

  Future<List<ProductorModel>> getProductores();

  Future<List<RecolectorModel>> getRecolectores();

  Future<String> inicializarPrimeraFinca({
    required String nombreFinca,
    required String municipio,
  });

  Future<ProductorModel> crearProductorLocal({
    required String rutaAcopioId,
    required String nombreCompleto,
    required String comunidad,
    required String documentoIdentidad,
    String telefono = '',
    String razaPredominante = 'Holstein',
    int totalCabezas = 18,
    int vacasEnOrdeno = 12,
    String estadoSanitarioHato = 'Sano · Libre de Mastitis',
  });

  Future<String> sugerirSiguienteCodigoLote();

  Future<List<EntregaConCalidad>> getEntregasConCalidad();

  Future<String> crearEntrega({
    required String jornadaId,
    required String productorId,
    required String recolectorId,
    required String codigoLoteTrazabilidad,
    required double cantidadLitros,
    required String tipoEnvase,
    required EstadoOperativoEntrega estadoOperativo,
    required String observaciones,
    required double temperaturaCelsius,
    required bool pruebaAlcoholAprobada,
    required double densidad,
    String? motivoRechazo,
    String observacionesCalidad = '',
    DateTime? fechaHoraEntrega,
  });

  Future<void> actualizarEntrega({
    required String entregaId,
    required String controlId,
    required String jornadaId,
    required String productorId,
    required String recolectorId,
    required String codigoLoteTrazabilidad,
    required double cantidadLitros,
    required String tipoEnvase,
    required EstadoOperativoEntrega estadoOperativo,
    required String observaciones,
    required double temperaturaCelsius,
    required bool pruebaAlcoholAprobada,
    required double densidad,
    String? motivoRechazo,
    String observacionesCalidad = '',
  });

  Future<String> registrarControlCalidadAdicional({
    required String entregaId,
    required double temperaturaCelsius,
    required bool pruebaAlcoholAprobada,
    required double densidad,
    required EstadoOperativoEntrega nuevoEstadoOperativo,
    String? motivoRechazo,
    String observaciones = '',
  });

  Future<void> eliminarEntrega(String entregaId);
}
