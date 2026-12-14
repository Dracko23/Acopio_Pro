import 'dart:isolate';

import '../../repositories/concurrencia_repository.dart';

/// Parámetros de entrada inmutables para el procesamiento paralelo en Isolate.
class ParametrosLoteMasivo {
  const ParametrosLoteMasivo({
    this.cantidadRegistros = 5000,
    this.incluirCorruptos = true,
  });

  final int cantidadRegistros;
  final bool incluirCorruptos;
}

const List<String> _comunidadesTarija = [
  'San Lorenzo',
  'Tomatitas',
  'Coimata',
  'Erquis',
  'Canasmoro',
  'Rancho Norte',
  'Tolomosa',
  'San Jacinto',
  'Padcaya',
];

/// Función pura de nivel superior ejecutada en memoria aislada mediante
/// `Isolate.run()` (Dart 3), sin compartir memoria con el Main Isolate.
///
/// Genera y valida [ParametrosLoteMasivo.cantidadRegistros] registros de acopio
/// lechero de Tarija. Cuando `incluirCorruptos` es `true`, inyecta ~3 % de
/// anomalías controladas (litros <= 0, código de productor vacío o temperatura
/// > 35 °C) y las aísla en [ResultadoProcesamientoIsolate.corruptos] sin
/// interrumpir el lote completo.
ResultadoProcesamientoIsolate procesarLoteMasivoEnIsolate(
  ParametrosLoteMasivo params,
) {
  final cronometro = Stopwatch()..start();
  final validos = <RegistroLoteProcesado>[];
  final corruptos = <RegistroCorruptoDetectado>[];
  var totalLitrosValidos = 0.0;
  var optimosCount = 0;
  var alertaTermicaCount = 0;

  for (var i = 1; i <= params.cantidadRegistros; i++) {
    final codigoLote = 'LR-TJ-BATCH-${i.toString().padLeft(5, '0')}';
    final comunidad = _comunidadesTarija[i % _comunidadesTarija.length];

    // Datos base deterministas del Valle Central de Tarija
    var codigoProductor =
        'PROD-TJ-${((i % 120) + 1).toString().padLeft(3, '0')}';
    var litros = ((i * 19) % 140) + 12.5;
    var temperaturaC = 2.8 + ((i * 7) % 68) / 10.0; // 2.8 °C .. 9.5 °C

    // Inyección controlada (~3 %) de registros corruptos (Control de Error 2)
    if (params.incluirCorruptos && i % 33 == 0) {
      final tipoAnomalia = (i ~/ 33) % 3;
      if (tipoAnomalia == 0) {
        litros = -((i % 25) + 1).toDouble();
      } else if (tipoAnomalia == 1) {
        codigoProductor = '';
      } else {
        temperaturaC = 36.2 + (i % 9);
      }
    }

    // Validación estricta de reglas de dominio (aislamiento sin excepción fatal)
    final motivos = <String>[];
    if (litros <= 0) {
      motivos.add('Litros inválidos (${litros.toStringAsFixed(1)} L <= 0)');
    }
    if (codigoProductor.trim().isEmpty) {
      motivos.add('Código de productor vacío');
    }
    if (temperaturaC > 35.0 || temperaturaC < 0.0) {
      motivos.add(
        'Temperatura fuera de rango físico (${temperaturaC.toStringAsFixed(1)} °C)',
      );
    }

    if (motivos.isNotEmpty) {
      corruptos.add(
        RegistroCorruptoDetectado(
          indiceOriginal: i,
          codigoLote: codigoLote,
          motivoRechazo: motivos.join(' · '),
        ),
      );
      continue;
    }

    // Clasificación térmica según norma sanitaria lechera
    final String clasificacion;
    if (temperaturaC <= 4.0) {
      clasificacion = 'Óptima (<= 4.0 °C)';
      optimosCount++;
    } else if (temperaturaC <= 6.0) {
      clasificacion = 'Aceptable (<= 6.0 °C)';
    } else if (temperaturaC <= 8.0) {
      clasificacion = 'Observada (<= 8.0 °C)';
      alertaTermicaCount++;
    } else {
      clasificacion = 'Alerta térmica (> 8.0 °C)';
      alertaTermicaCount++;
    }

    totalLitrosValidos += litros;
    validos.add(
      RegistroLoteProcesado(
        codigoLote: codigoLote,
        codigoProductor: codigoProductor,
        comunidad: comunidad,
        litros: double.parse(litros.toStringAsFixed(1)),
        temperaturaC: double.parse(temperaturaC.toStringAsFixed(1)),
        clasificacionTermica: clasificacion,
        estadoSync: 'PENDIENTE',
      ),
    );
  }

  cronometro.stop();

  final resumen =
      '${validos.length} válidos (${totalLitrosValidos.toStringAsFixed(1)} L) · '
      '${corruptos.length} corruptos aislados · '
      '$optimosCount óptimos / $alertaTermicaCount con alerta térmica · '
      'CPU Isolate: ${cronometro.elapsedMilliseconds} ms';

  return ResultadoProcesamientoIsolate(
    validos: List.unmodifiable(validos),
    corruptos: List.unmodifiable(corruptos),
    totalLitrosValidos: double.parse(totalLitrosValidos.toStringAsFixed(1)),
    tiempoCpuMs: cronometro.elapsedMilliseconds,
    resumenEstadistico: resumen,
  );
}

/// Caso de uso de dominio que delega el procesamiento intensivo de CPU a un
/// Isolate separado mediante `Isolate.run()`.
class ProcesarLoteMasivoUseCase {
  const ProcesarLoteMasivoUseCase();

  Future<ResultadoProcesamientoIsolate> call(
    ParametrosLoteMasivo params,
  ) {
    return Isolate.run(() => procesarLoteMasivoEnIsolate(params));
  }
}
