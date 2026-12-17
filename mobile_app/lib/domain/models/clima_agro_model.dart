class ClimaAgroModel {
  const ClimaAgroModel({
    required this.municipio,
    required this.temperaturaC,
    required this.humedadRelativa,
    required this.precipitacionMm,
    required this.vientoKmh,
    required this.maximaC,
    required this.minimaC,
    required this.probabilidadLluvia,
    required this.horaLectura,
    required this.actualizadoUtc,
    this.desdeCache = false,
  });

  final String municipio;
  final double temperaturaC;
  final int humedadRelativa;
  final double precipitacionMm;
  final double vientoKmh;
  final double maximaC;
  final double minimaC;
  final int probabilidadLluvia;
  final DateTime horaLectura;
  final DateTime actualizadoUtc;
  final bool desdeCache;

  double get ith => IndiceConfortGanado.calcular(
        temperaturaC: temperaturaC,
        humedadRelativa: humedadRelativa,
      );

  String get recomendacionGanado => IndiceConfortGanado.recomendacion(ith);

  bool get alertaHelada => minimaC <= 4;

  bool get avisoLluvia => probabilidadLluvia >= 60;

  ClimaAgroModel marcadoDesdeCache() => ClimaAgroModel(
        municipio: municipio,
        temperaturaC: temperaturaC,
        humedadRelativa: humedadRelativa,
        precipitacionMm: precipitacionMm,
        vientoKmh: vientoKmh,
        maximaC: maximaC,
        minimaC: minimaC,
        probabilidadLluvia: probabilidadLluvia,
        horaLectura: horaLectura,
        actualizadoUtc: actualizadoUtc,
        desdeCache: true,
      );
}

class IndiceConfortGanado {
  const IndiceConfortGanado._();

  static double calcular({
    required double temperaturaC,
    required int humedadRelativa,
  }) {
    final humedad = humedadRelativa.clamp(0, 100).toDouble();
    return temperaturaC - (0.55 - 0.0055 * humedad) * (temperaturaC - 14.5);
  }

  static String recomendacion(double ith) {
    if (ith < 68) return 'Confort térmico óptimo para el ganado.';
    if (ith < 72) return 'Calor leve: ofrece agua fresca y sombra.';
    if (ith < 80) {
      return 'Riesgo de estrés térmico: adelanta el ordeño y refresca bebederos.';
    }
    return 'Alerta de calor extremo: evita arrear en las horas de más calor.';
  }
}
