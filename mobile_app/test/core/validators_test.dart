import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/core/utils/lote_generator.dart';
import 'package:lactoruta_tarija/core/utils/validators.dart';
import 'package:lactoruta_tarija/domain/models/estado_operativo.dart';

void main() {
  group('LactoValidators y LoteGenerator', () {
    test('valida litros positivos y rechaza cero o negativos', () {
      expect(LactoValidators.validateLitros(null), isNotNull);
      expect(LactoValidators.validateLitros(0), isNotNull);
      expect(LactoValidators.validateLitros(-12.5), isNotNull);
      expect(LactoValidators.validateLitros(5001), isNotNull);
      expect(LactoValidators.validateLitros(85.5), isNull);
    });

    test('clasifica estado operativo según parámetros configurables', () {
      expect(
        LactoValidators.clasificarEstadoOperativo(
          temperaturaC: 4.0,
          pruebaAlcoholAprobada: true,
          densidad: 1.031,
        ),
        EstadoOperativoEntrega.aceptada,
      );
      expect(
        LactoValidators.clasificarEstadoOperativo(
          temperaturaC: 8.7,
          pruebaAlcoholAprobada: true,
          densidad: 1.030,
        ),
        EstadoOperativoEntrega.observada,
      );
      expect(
        LactoValidators.clasificarEstadoOperativo(
          temperaturaC: 11.2,
          pruebaAlcoholAprobada: true,
          densidad: 1.030,
        ),
        EstadoOperativoEntrega.rechazada,
      );
      expect(
        LactoValidators.clasificarEstadoOperativo(
          temperaturaC: 5.0,
          pruebaAlcoholAprobada: false,
          densidad: 1.030,
        ),
        EstadoOperativoEntrega.rechazada,
      );
    });

    test('exige motivo de rechazo cuando corresponde', () {
      expect(
        LactoValidators.validateMotivoRechazo(
          temperaturaC: 11.0,
          pruebaAlcoholAprobada: true,
          motivo: '',
        ),
        isNotNull,
      );
      expect(
        LactoValidators.validateMotivoRechazo(
          temperaturaC: 5.0,
          pruebaAlcoholAprobada: false,
          motivo: 'Coaguló prueba de alcohol',
        ),
        isNull,
      );
    });

    test('rechaza envases plásticos reciclados o de agroquímicos', () {
      expect(
        LactoValidators.validateTipoEnvase('Bidón plástico reciclado'),
        isNotNull,
      );
      expect(
        LactoValidators.validateTipoEnvase('Bidón Acero Inoxidable'),
        isNull,
      );
    });

    test('genera y valida código de lote LR-TJ-AAAAMMDD-NNN', () {
      final lote = LoteGenerator.generarCodigoLote(
        fecha: DateTime(2026, 12, 9),
        correlativo: 7,
      );
      expect(lote, 'LR-TJ-20261209-007');
      expect(LactoValidators.validateCodigoLote(lote), isNull);
      expect(LactoValidators.validateCodigoLote('INVALIDO'), isNotNull);
    });

    test('bloquea revelar Active Recall con menos de 2 caracteres', () {
      expect(LactoValidators.puedeRevelarRecall(''), isFalse);
      expect(LactoValidators.puedeRevelarRecall('a'), isFalse);
      expect(LactoValidators.puedeRevelarRecall('4 °C'), isTrue);
    });
  });
}
