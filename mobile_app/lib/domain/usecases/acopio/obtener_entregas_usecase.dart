import '../../models/entrega_con_calidad.dart';
import '../../repositories/acopio_repository.dart';

/// Instantánea completa de catálogos y entregas cargada desde el repositorio.
class AcopioSnapshot {
  const AcopioSnapshot({
    required this.entregas,
    required this.centros,
    required this.rutas,
    required this.jornadas,
    required this.productores,
    required this.recolectores,
  });

  final List<EntregaConCalidad> entregas;
  final List<CentroAcopioModel> centros;
  final List<RutaAcopioModel> rutas;
  final List<JornadaModel> jornadas;
  final List<ProductorModel> productores;
  final List<RecolectorModel> recolectores;
}

/// Caso de uso: obtiene entregas y catálogos operativos de LactoRuta Tarija
/// ejecutando las lecturas de SQLite en paralelo mediante `Future.wait`.
class ObtenerEntregasUseCase {
  const ObtenerEntregasUseCase(this._repository);

  final AcopioRepository _repository;

  Future<AcopioSnapshot> call() async {
    final resultados = await Future.wait<Object>([
      _repository.getEntregasConCalidad(),
      _repository.getCentrosAcopio(),
      _repository.getRutas(),
      _repository.getJornadas(),
      _repository.getProductores(),
      _repository.getRecolectores(),
    ]);

    return AcopioSnapshot(
      entregas: resultados[0] as List<EntregaConCalidad>,
      centros: resultados[1] as List<CentroAcopioModel>,
      rutas: resultados[2] as List<RutaAcopioModel>,
      jornadas: resultados[3] as List<JornadaModel>,
      productores: resultados[4] as List<ProductorModel>,
      recolectores: resultados[5] as List<RecolectorModel>,
    );
  }

  Future<List<EntregaConCalidad>> soloEntregas() =>
      _repository.getEntregasConCalidad();
}

class CrearJornadaUseCase {
  const CrearJornadaUseCase(this._repository);

  final AcopioRepository _repository;

  Future<void> call({
    required String rutaAcopioId,
    required String recolectorId,
    required DateTime fechaJornada,
    required String turno,
  }) {
    if (rutaAcopioId.trim().isEmpty || recolectorId.trim().isEmpty) {
      throw ArgumentError('Selecciona la ruta y la persona responsable.');
    }
    if (turno.trim().isEmpty) {
      throw ArgumentError('Selecciona el turno de la jornada.');
    }
    return _repository.crearJornada(
      rutaAcopioId: rutaAcopioId,
      recolectorId: recolectorId,
      fechaJornada: fechaJornada,
      turno: turno,
    );
  }
}
