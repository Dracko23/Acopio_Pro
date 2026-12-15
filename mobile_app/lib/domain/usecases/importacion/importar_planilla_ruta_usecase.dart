import 'dart:convert';
import 'dart:isolate';

import '../../models/estado_operativo.dart';
import '../../models/importacion_planilla_models.dart';

/// Parámetros transferibles a `Isolate.run()` para validar una planilla real.
class ParametrosValidacionPlanilla {
  const ParametrosValidacionPlanilla({
    required this.contenido,
    required this.productoresPorCodigo,
  });

  /// Texto CSV o arreglo JSON con filas de entregas de ruta.
  final String contenido;

  /// Mapa normalizado `CODIGO_PRODUCTOR (UPPER) -> productorId (UUID SQLite)`.
  final Map<String, String> productoresPorCodigo;
}

/// Función pura de nivel superior ejecutada en un Isolate separado (`Isolate.run()`).
///
/// Soporta:
/// - **CSV** (separado por `,` o `;`, encabezado opcional):
///   `codigo_productor,litros,temperatura_c,tipo_envase[,prueba_alcohol,densidad,observaciones]`
/// - **JSON** (arreglo de objetos con claves equivalentes).
///
/// Reglas de dominio:
/// - Productor registrado en SQLite (`productoresPorCodigo`).
/// - `0 < cantidadLitros <= 2500`.
/// - `0.0 <= temperaturaCelsius <= 35.0`.
/// - `tipoEnvase` permitido: `Bidón`, `Tanque` o `Balde`.
/// - Aísla filas inconsistentes en [ResultadoValidacionPlanilla.incidencias]
///   sin abortar las entregas válidas.
ResultadoValidacionPlanilla parsearYValidarPlanillaEnIsolate(
  ParametrosValidacionPlanilla params,
) {
  final cronometro = Stopwatch()..start();
  final texto = params.contenido.trim();

  if (texto.isEmpty) {
    cronometro.stop();
    return ResultadoValidacionPlanilla(
      validas: const [],
      incidencias: const [
        IncidenciaImportacion(
          numeroFila: 1,
          contenidoCrudo: '',
          motivo: 'La planilla está vacía. Ingresa al menos una fila de entrega.',
        ),
      ],
      totalLitrosValidos: 0.0,
      tiempoProcesamientoMs: cronometro.elapsedMilliseconds,
    );
  }

  final validas = <FilaPlanillaValidada>[];
  final incidencias = <IncidenciaImportacion>[];
  var totalLitrosValidos = 0.0;

  if (texto.startsWith('[')) {
    _procesarJson(
      texto: texto,
      productoresPorCodigo: params.productoresPorCodigo,
      validas: validas,
      incidencias: incidencias,
    );
  } else {
    _procesarCsv(
      texto: texto,
      productoresPorCodigo: params.productoresPorCodigo,
      validas: validas,
      incidencias: incidencias,
    );
  }

  for (final fila in validas) {
    totalLitrosValidos += fila.cantidadLitros;
  }

  cronometro.stop();
  return ResultadoValidacionPlanilla(
    validas: List.unmodifiable(validas),
    incidencias: List.unmodifiable(incidencias),
    totalLitrosValidos: double.parse(totalLitrosValidos.toStringAsFixed(1)),
    tiempoProcesamientoMs: cronometro.elapsedMilliseconds,
  );
}

void _procesarJson({
  required String texto,
  required Map<String, String> productoresPorCodigo,
  required List<FilaPlanillaValidada> validas,
  required List<IncidenciaImportacion> incidencias,
}) {
  final dynamic decodificado;
  try {
    decodificado = jsonDecode(texto);
  } on FormatException catch (e) {
    incidencias.add(
      IncidenciaImportacion(
        numeroFila: 1,
        contenidoCrudo: texto.length > 80 ? '${texto.substring(0, 80)}...' : texto,
        motivo: 'JSON mal formado: ${e.message}',
      ),
    );
    return;
  }

  if (decodificado is! List) {
    incidencias.add(
      const IncidenciaImportacion(
        numeroFila: 1,
        contenidoCrudo: 'JSON',
        motivo: 'El archivo JSON debe contener una lista de entregas [...].',
      ),
    );
    return;
  }

  for (var i = 0; i < decodificado.length; i++) {
    final numeroFila = i + 1;
    final item = decodificado[i];
    if (item is! Map) {
      incidencias.add(
        IncidenciaImportacion(
          numeroFila: numeroFila,
          contenidoCrudo: item.toString(),
          motivo: 'Elemento JSON inválido (se esperaba un objeto).',
        ),
      );
      continue;
    }

    final codigo =
        (item['codigo_productor'] ?? item['codigoProductor'] ?? '').toString();
    final litrosStr =
        (item['litros'] ?? item['cantidad_litros'] ?? item['cantidadLitros'] ?? '')
            .toString();
    final tempStr = (item['temperatura_c'] ??
            item['temperaturaCelsius'] ??
            item['temperatura'] ??
            '')
        .toString();
    final envaseStr =
        (item['tipo_envase'] ?? item['tipoEnvase'] ?? item['envase'] ?? '')
            .toString();
    final alcoholRaw = item['prueba_alcohol'] ?? item['pruebaAlcoholAprobada'];
    final densidadStr = (item['densidad'] ?? '').toString();
    final obs = (item['observaciones'] ?? '').toString();

    _validarYClasificarFila(
      numeroFila: numeroFila,
      contenidoCrudo: jsonEncode(item),
      codigoProductorRaw: codigo,
      litrosRaw: litrosStr,
      tempRaw: tempStr,
      envaseRaw: envaseStr,
      alcoholRaw: alcoholRaw?.toString() ?? '',
      densidadRaw: densidadStr,
      observacionesRaw: obs,
      productoresPorCodigo: productoresPorCodigo,
      validas: validas,
      incidencias: incidencias,
    );
  }
}

void _procesarCsv({
  required String texto,
  required Map<String, String> productoresPorCodigo,
  required List<FilaPlanillaValidada> validas,
  required List<IncidenciaImportacion> incidencias,
}) {
  final lineas = texto
      .split(RegExp(r'\r?\n'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  for (var i = 0; i < lineas.length; i++) {
    final numeroFila = i + 1;
    final linea = lineas[i];
    final delimitador = linea.contains(';') ? ';' : ',';
    final cols = linea.split(delimitador).map((c) => c.trim()).toList();

    // Saltar fila de encabezado si existe
    if (i == 0 &&
        cols.isNotEmpty &&
        (cols[0].toLowerCase().contains('codigo') ||
            cols[0].toLowerCase().contains('productor'))) {
      continue;
    }

    if (cols.length < 4) {
      incidencias.add(
        IncidenciaImportacion(
          numeroFila: numeroFila,
          contenidoCrudo: linea,
          motivo:
              'Columnas insuficientes (mínimo 4: codigo_productor, litros, temperatura_c, tipo_envase).',
        ),
      );
      continue;
    }

    _validarYClasificarFila(
      numeroFila: numeroFila,
      contenidoCrudo: linea,
      codigoProductorRaw: cols[0],
      litrosRaw: cols[1],
      tempRaw: cols[2],
      envaseRaw: cols[3],
      alcoholRaw: cols.length > 4 ? cols[4] : '',
      densidadRaw: cols.length > 5 ? cols[5] : '',
      observacionesRaw: cols.length > 6 ? cols.sublist(6).join(', ') : '',
      productoresPorCodigo: productoresPorCodigo,
      validas: validas,
      incidencias: incidencias,
    );
  }
}

void _validarYClasificarFila({
  required int numeroFila,
  required String contenidoCrudo,
  required String codigoProductorRaw,
  required String litrosRaw,
  required String tempRaw,
  required String envaseRaw,
  required String alcoholRaw,
  required String densidadRaw,
  required String observacionesRaw,
  required Map<String, String> productoresPorCodigo,
  required List<FilaPlanillaValidada> validas,
  required List<IncidenciaImportacion> incidencias,
}) {
  final motivos = <String>[];

  final codigoNorm = codigoProductorRaw.trim().toUpperCase();
  final productorId = productoresPorCodigo[codigoNorm];
  if (codigoNorm.isEmpty) {
    motivos.add('Código de productor vacío');
  } else if (productorId == null) {
    motivos.add('Productor "$codigoNorm" no existe en el catálogo local');
  }

  final litros = double.tryParse(litrosRaw.replaceAll(',', '.'));
  if (litros == null || litros <= 0 || litros > 2500) {
    motivos.add('Litros fuera de rango permitido (0 < L <= 2500)');
  }

  final temp = double.tryParse(tempRaw.replaceAll(',', '.'));
  if (temp == null || temp < 0.0 || temp > 35.0) {
    motivos.add('Temperatura fuera de rango físico (0.0 a 35.0 °C)');
  }

  final envaseNormalizado = _normalizarTipoEnvase(envaseRaw);
  if (envaseNormalizado == null) {
    motivos.add(
      'Tipo de envase no permitido ("${envaseRaw.trim()}"; usar Bidón, Tanque o Balde)',
    );
  }

  final densidad = densidadRaw.trim().isEmpty
      ? 1.031
      : double.tryParse(densidadRaw.replaceAll(',', '.'));
  if (densidad == null || densidad < 1.015 || densidad > 1.045) {
    motivos.add('Densidad fuera de rango (1.015 a 1.045 g/mL)');
  }

  final alcoholAprobado = _parsearAlcohol(alcoholRaw);

  if (motivos.isNotEmpty) {
    incidencias.add(
      IncidenciaImportacion(
        numeroFila: numeroFila,
        contenidoCrudo: contenidoCrudo,
        motivo: motivos.join(' · '),
      ),
    );
    return;
  }

  final EstadoOperativoEntrega estadoOperativo;
  String? motivoRechazo;
  if (!alcoholAprobado) {
    estadoOperativo = EstadoOperativoEntrega.rechazada;
    motivoRechazo = 'Coagulación en prueba de alcohol (planilla de ruta)';
  } else if (temp! > 10.0) {
    estadoOperativo = EstadoOperativoEntrega.rechazada;
    motivoRechazo =
        'Temperatura crítica (${temp.toStringAsFixed(1)} °C > 10.0 °C)';
  } else if (temp > 6.0) {
    estadoOperativo = EstadoOperativoEntrega.observada;
  } else {
    estadoOperativo = EstadoOperativoEntrega.aceptada;
  }

  validas.add(
    FilaPlanillaValidada(
      numeroFila: numeroFila,
      productorId: productorId!,
      codigoProductor: codigoNorm,
      cantidadLitros: double.parse(litros!.toStringAsFixed(1)),
      temperaturaCelsius: double.parse(temp!.toStringAsFixed(1)),
      tipoEnvase: envaseNormalizado!,
      pruebaAlcoholAprobada: alcoholAprobado,
      densidad: double.parse(densidad!.toStringAsFixed(3)),
      estadoOperativo: estadoOperativo,
      observaciones: observacionesRaw.trim().isEmpty
          ? 'Importado desde planilla de ruta'
          : observacionesRaw.trim(),
      motivoRechazo: motivoRechazo,
    ),
  );
}

String? _normalizarTipoEnvase(String raw) {
  final limpio = raw.trim();
  if (limpio.isEmpty) return null;
  final lower = limpio.toLowerCase();
  if (lower.contains('plast') ||
      lower.contains('agroquim') ||
      lower.contains('reciclad')) {
    return null;
  }
  if (lower.contains('bidón') || lower.contains('bidon')) {
    return limpio.length > 6 ? limpio : 'Bidón Acero Inoxidable';
  }
  if (lower.contains('tanque')) {
    return limpio.length > 7 ? limpio : 'Tanque Frío Móvil';
  }
  if (lower.contains('balde')) {
    return limpio.length > 6 ? limpio : 'Balde Sanitario Acero';
  }
  return null;
}

bool _parsearAlcohol(String raw) {
  final v = raw.trim().toLowerCase();
  if (v.isEmpty) return true;
  if (v == 'false' || v == 'no' || v == '0' || v.contains('coag') || v.contains('rechaz')) {
    return false;
  }
  return true;
}

/// Caso de uso de dominio que ejecuta la validación pesada de planillas CSV/JSON
/// en un hilo paralelo mediante `Isolate.run()`.
class ImportarPlanillaRutaUseCase {
  const ImportarPlanillaRutaUseCase();

  Future<ResultadoValidacionPlanilla> validarEnSegundoPlano(
    ParametrosValidacionPlanilla params,
  ) {
    return Isolate.run(() => parsearYValidarPlanillaEnIsolate(params));
  }
}
