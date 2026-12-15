import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/data/repositories/queseria_repository_impl.dart';
import 'package:lactoruta_tarija/domain/models/queseria_costos_models.dart';
import 'package:lactoruta_tarija/domain/usecases/queseria/calculador_queseria_costos_usecase.dart';

void main() {
  group('CalculadorQueseriaCostosUseCase (Dominio Agro-Lechero Tarija)', () {
    test('Enrutamiento sanitario inteligente: Planta, Quesería y Rechazo', () {
      expect(
        CalculadorQueseriaCostosUseCase.determinarDestino(
          temperaturaCelsius: 4.5,
          pruebaAlcoholAprobada: true,
        ),
        DestinoLecheTarija.plantaIndustrial,
      );

      expect(
        CalculadorQueseriaCostosUseCase.determinarDestino(
          temperaturaCelsius: 7.4,
          pruebaAlcoholAprobada: true,
        ),
        DestinoLecheTarija.queseriaArtesanal,
      );

      expect(
        CalculadorQueseriaCostosUseCase.determinarDestino(
          temperaturaCelsius: 10.2,
          pruebaAlcoholAprobada: true,
        ),
        DestinoLecheTarija.rechazada,
      );

      expect(
        CalculadorQueseriaCostosUseCase.determinarDestino(
          temperaturaCelsius: 4.0,
          pruebaAlcoholAprobada: false,
        ),
        DestinoLecheTarija.rechazada,
      );
    });

    test('Calculadora de Queso Criollo ajusta sólidos por raza Jersey vs Holstein',
        () {
      final holstein = CalculadorQueseriaCostosUseCase.calcularTransformacion(
        litrosDisponibles: 90,
        producto: ProductoDerivadoLacteo.quesoCriollo,
        precioVentaUnitarioBs: 38.0,
        razaHato: 'Holstein',
      );
      final jersey = CalculadorQueseriaCostosUseCase.calcularTransformacion(
        litrosDisponibles: 90,
        producto: ProductoDerivadoLacteo.quesoCriollo,
        precioVentaUnitarioBs: 38.0,
        razaHato: 'Jersey',
      );

      expect(holstein.cantidadObtenida, closeTo(10.0, 0.05));
      expect(holstein.litrosSuero, closeTo(76.5, 0.1));
      expect(jersey.cantidadObtenida, greaterThan(holstein.cantidadObtenida));
      expect(jersey.gananciaNetaBs, greaterThan(holstein.gananciaNetaBs));
    });

    test('Hoja de Costos Bs/L detecta déficit real cuando el costo supera tarifa',
        () {
      final deficit = CalculadorQueseriaCostosUseCase.calcularCostoPorLitro(
        costoForrajeDiaBs: 28,
        costoBalanceadoDiaBs: 20,
        costoSanidadSalesDiaBs: 6,
        costoManoObraServiciosDiaBs: 10,
        litrosPorVacaDia: 10.0,
        precioPlantaBs: 4.20,
      );
      expect(deficit.costoPorLitroBs, closeTo(6.40, 0.01));
      expect(deficit.estaEnPerdida, isTrue);
      expect(deficit.margenNetoPorLitroBs, lessThan(0));

      final rentable = CalculadorQueseriaCostosUseCase.calcularCostoPorLitro(
        costoForrajeDiaBs: 18,
        costoBalanceadoDiaBs: 12,
        costoSanidadSalesDiaBs: 4,
        costoManoObraServiciosDiaBs: 6,
        litrosPorVacaDia: 14.0,
        precioPlantaBs: 4.50,
      );
      expect(rentable.costoPorLitroBs, closeTo(2.86, 0.02));
      expect(rentable.estaEnPerdida, isFalse);
      expect(rentable.margenNetoPorLitroBs, greaterThan(1.0));
    });
  });

  group('QueseriaRepositoryImpl (Persistencia SQLite offline bitacora_queseria)',
      () {
    test('Guarda y consulta lotes de transformación artesanal en SQLite',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final repo = QueseriaRepositoryImpl(database: db);
      final calc = CalculadorQueseriaCostosUseCase.calcularTransformacion(
        litrosDisponibles: 120,
        producto: ProductoDerivadoLacteo.quesoChaqueno,
        precioVentaUnitarioBs: 46.0,
        razaHato: 'Pardo Suizo',
      );

      final guardado = await repo.guardarLoteTransformacion(calc);
      expect(guardado.id, isNotEmpty);
      expect(guardado.litrosUsados, 120.0);

      final bitacora = await repo.getBitacoraTransformacion();
      expect(bitacora, hasLength(1));
      expect(bitacora.first.productoNombre, 'Queso Chaqueño Maduro');
      expect(bitacora.first.cantidadObtenida, calc.cantidadObtenida);
    });
  });
}
