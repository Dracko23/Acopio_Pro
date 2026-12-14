/// Excepción pura de dominio para errores de validación de reglas de negocio.
class DomainValidationException implements Exception {
  const DomainValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}
