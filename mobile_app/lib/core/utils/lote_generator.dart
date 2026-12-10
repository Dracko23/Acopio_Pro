class LoteGenerator {
  LoteGenerator._();

  /// Genera un identificador único de trazabilidad para LactoRuta Tarija:
  /// `LR-TJ-AAAAMMDD-NNN`.
  static String generarCodigoLote({
    required DateTime fecha,
    required int correlativo,
  }) {
    final yyyy = fecha.year.toString().padLeft(4, '0');
    final mm = fecha.month.toString().padLeft(2, '0');
    final dd = fecha.day.toString().padLeft(2, '0');
    final nnn = correlativo.toString().padLeft(3, '0');
    return 'LR-TJ-$yyyy$mm$dd-$nnn';
  }
}
