import '../../models/entrega_con_calidad.dart';
import '../../repositories/acopio_repository.dart';
import '../domain_validation_exception.dart';

/// Parámetros para dar de alta un productor lechero en almacenamiento local.
class RegistrarProductorParams {
  const RegistrarProductorParams({
    required this.rutaAcopioId,
    required this.nombreCompleto,
    required this.comunidad,
    required this.documentoIdentidad,
    this.telefono = '',
    this.razaPredominante = 'Sin registrar',
    this.totalCabezas = 0,
    this.vacasEnOrdeno = 0,
    this.estadoSanitarioHato = 'Sin evaluación registrada',
  });

  final String rutaAcopioId;
  final String nombreCompleto;
  final String comunidad;
  final String documentoIdentidad;
  final String telefono;
  final String razaPredominante;
  final int totalCabezas;
  final int vacasEnOrdeno;
  final String estadoSanitarioHato;
}

/// Resultado de registrar un productor: el nuevo modelo y el catálogo actualizado.
class RegistrarProductorResultado {
  const RegistrarProductorResultado({
    required this.nuevoProductor,
    required this.productores,
  });

  final ProductorModel nuevoProductor;
  final List<ProductorModel> productores;
}

/// Caso de uso para consultar y registrar productores lecheros locales.
class GestionarProductoresUseCase {
  const GestionarProductoresUseCase(this._repository);

  final AcopioRepository _repository;

  Future<List<ProductorModel>> obtenerProductores() {
    return _repository.getProductores();
  }

  Future<RegistrarProductorResultado> registrar(
    RegistrarProductorParams params,
  ) async {
    if (params.nombreCompleto.trim().length < 3 ||
        params.comunidad.trim().isEmpty) {
      throw const DomainValidationException(
        'Ingresa el nombre completo y la comunidad del productor.',
      );
    }

    final nuevo = await _repository.crearProductorLocal(
      rutaAcopioId: params.rutaAcopioId,
      nombreCompleto: params.nombreCompleto,
      comunidad: params.comunidad,
      documentoIdentidad: params.documentoIdentidad,
      telefono: params.telefono,
      razaPredominante: params.razaPredominante,
      totalCabezas: params.totalCabezas,
      vacasEnOrdeno: params.vacasEnOrdeno,
      estadoSanitarioHato: params.estadoSanitarioHato,
    );

    final productores = await _repository.getProductores();
    return RegistrarProductorResultado(
      nuevoProductor: nuevo,
      productores: productores,
    );
  }
}
