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

/// Caso de uso: obtiene entregas y catálogos operativos de LactoRuta Tarija.
class ObtenerEntregasUseCase {
  const ObtenerEntregasUseCase(this._repository);

  final AcopioRepository _repository;

  Future<AcopioSnapshot> call() async {
    final entregas = await _repository.getEntregasConCalidad();
    final centros = await _repository.getCentrosAcopio();
    final rutas = await _repository.getRutas();
    final jornadas = await _repository.getJornadas();
    final productores = await _repository.getProductores();
    final recolectores = await _repository.getRecolectores();

    return AcopioSnapshot(
      entregas: entregas,
      centros: centros,
      rutas: rutas,
      jornadas: jornadas,
      productores: productores,
      recolectores: recolectores,
    );
  }

  Future<List<EntregaConCalidad>> soloEntregas() =>
      _repository.getEntregasConCalidad();
}
