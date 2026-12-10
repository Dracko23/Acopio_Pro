import '../../domain/models/estado_operativo.dart';

enum NivelCadenaFrio {
  optimo,
  aceptable,
  precaucion,
  alerta,
  rechazoCritico,
}

/// Validadores y reglas configurables de referencia para LactoRuta Tarija.
///
/// IMPORTANTE: Los umbrales numéricos (temperatura, alcohol y densidad) se
/// utilizan como **ejemplos de demostración configurables** en Etapa 1 y no
/// sustituyen el reglamento oficial de cada centro de acopio o normativa
/// SENASAG/IBNORCA vigente.
class LactoValidators {
  LactoValidators._();

  static const List<String> envasesPermitidos = [
    'Bidón Acero Inoxidable',
    'Bidón Aluminio Alimenticio',
    'Tanque Enfriador Inox',
  ];

  static const double tempOptimaMax = 4.0;
  static const double tempAceptableMax = 6.0;
  static const double tempAlertaMin = 8.0;
  static const double tempRechazoCriticoMin = 10.0;

  static const double densidadNormalMin = 1.028;
  static const double densidadNormalMax = 1.033;
  static const double densidadPermitidaMin = 1.015;
  static const double densidadPermitidaMax = 1.045;

  static String? validateLitros(double? litros) {
    if (litros == null) return 'Ingresa la cantidad de litros entregados.';
    if (litros <= 0) return 'La cantidad de litros debe ser mayor a 0.';
    if (litros > 5000) return 'El volumen supera el límite operativo (5000 L).';
    return null;
  }

  static String? validateTemperatura(double? temperaturaC) {
    if (temperaturaC == null) return 'Ingresa la temperatura medida en °C.';
    if (temperaturaC < -2.0 || temperaturaC > 45.0) {
      return 'Ingresa una temperatura entre -2,0 °C y 45,0 °C.';
    }
    return null;
  }

  static String? validateDensidad(double? densidad) {
    if (densidad == null) return 'Ingresa la densidad medida.';
    if (densidad < densidadPermitidaMin || densidad > densidadPermitidaMax) {
      return 'La densidad debe estar entre 1,015 y 1,045 g/mL.';
    }
    return null;
  }

  static bool esDensidadNormal(double densidad) =>
      densidad >= densidadNormalMin && densidad <= densidadNormalMax;

  static NivelCadenaFrio evaluarCadenaFrio(double temperaturaC) {
    if (temperaturaC <= tempOptimaMax) return NivelCadenaFrio.optimo;
    if (temperaturaC <= tempAceptableMax) return NivelCadenaFrio.aceptable;
    if (temperaturaC <= tempAlertaMin) return NivelCadenaFrio.precaucion;
    if (temperaturaC <= tempRechazoCriticoMin) return NivelCadenaFrio.alerta;
    return NivelCadenaFrio.rechazoCritico;
  }

  static String etiquetaCadenaFrio(NivelCadenaFrio nivel) {
    switch (nivel) {
      case NivelCadenaFrio.optimo:
        return 'Óptima de referencia (hasta 4,0 °C)';
      case NivelCadenaFrio.aceptable:
        return 'Aceptable de referencia (hasta 6,0 °C)';
      case NivelCadenaFrio.precaucion:
        return 'Precaución (6,1 a 8,0 °C)';
      case NivelCadenaFrio.alerta:
        return 'Alerta térmica (más de 8,0 °C)';
      case NivelCadenaFrio.rechazoCritico:
        return 'Rechazo sugerido (más de 10,0 °C)';
    }
  }

  static bool requiereRechazoObligatorio({
    required double temperaturaC,
    required bool pruebaAlcoholAprobada,
  }) {
    return !pruebaAlcoholAprobada || temperaturaC > tempRechazoCriticoMin;
  }

  static bool requiereConfirmacionActiva({
    required double temperaturaC,
    required bool pruebaAlcoholAprobada,
  }) {
    return !pruebaAlcoholAprobada || temperaturaC > tempAlertaMin;
  }

  /// Sugiere la clasificación operativa de la entrega según el control de calidad.
  static EstadoOperativoEntrega clasificarEstadoOperativo({
    required double temperaturaC,
    required bool pruebaAlcoholAprobada,
    required double densidad,
  }) {
    if (requiereRechazoObligatorio(
      temperaturaC: temperaturaC,
      pruebaAlcoholAprobada: pruebaAlcoholAprobada,
    )) {
      return EstadoOperativoEntrega.rechazada;
    }
    if (temperaturaC > tempAlertaMin || !esDensidadNormal(densidad)) {
      return EstadoOperativoEntrega.observada;
    }
    return EstadoOperativoEntrega.aceptada;
  }

  static String? validateMotivoRechazo({
    required double temperaturaC,
    required bool pruebaAlcoholAprobada,
    required String? motivo,
    EstadoOperativoEntrega? estadoOperativo,
  }) {
    final debeJustificar = requiereRechazoObligatorio(
          temperaturaC: temperaturaC,
          pruebaAlcoholAprobada: pruebaAlcoholAprobada,
        ) ||
        estadoOperativo == EstadoOperativoEntrega.rechazada;
    if (!debeJustificar) return null;
    if (motivo == null || motivo.trim().length < 5) {
      return 'Escribe el motivo del rechazo (mínimo 5 caracteres).';
    }
    return null;
  }

  static String? validateTipoEnvase(String? envase) {
    if (envase == null || envase.trim().isEmpty) {
      return 'Selecciona el tipo de envase utilizado.';
    }
    final lower = envase.toLowerCase();
    if (lower.contains('plast') ||
        lower.contains('plást') ||
        lower.contains('agroqu') ||
        lower.contains('bidón reciclado')) {
      return 'No se permiten envases plásticos reciclados ni de agroquímicos.';
    }
    return null;
  }

  static bool puedeRevelarRecall(String respuestaUsuario) {
    return respuestaUsuario.trim().length >= 2;
  }

  static String? validateCodigoLote(String? codigo) {
    if (codigo == null || codigo.trim().isEmpty) {
      return 'El código de lote es obligatorio.';
    }
    final regex = RegExp(r'^LR-TJ-\d{8}-\d{3}$|^TAR-SL-\d{8}-\d{3}$');
    if (!regex.hasMatch(codigo.trim())) {
      return 'Usa el formato LR-TJ-AAAAMMDD-NNN (o TAR-SL-AAAAMMDD-NNN).';
    }
    return null;
  }
}
