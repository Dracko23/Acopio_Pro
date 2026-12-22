import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/clima_agro_model.dart';
import 'historico_clima.dart';

class ClimaServiceException implements Exception {
  const ClimaServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ClimaService {
  ClimaService({
    http.Client? client,
    Future<SharedPreferences> Function()? preferencias,
  })  : _client = client ?? http.Client(),
        _ownsClient = client == null,
        _preferencias = preferencias ?? SharedPreferences.getInstance;

  final http.Client _client;
  final bool _ownsClient;
  final Future<SharedPreferences> Function() _preferencias;

  Future<List<String>> historial() async =>
      (await _preferencias()).getStringList('tiempo.historial') ?? [];
  static const Map<String, ({double lat, double lon})> municipios = {
    'San Lorenzo': (lat: -21.4167, lon: -64.7500),
    // Comunidades de instalaciones anteriores dentro de San Lorenzo.
    'Erquis': (lat: -21.4167, lon: -64.7500),
    'Cercado': (lat: -21.5355, lon: -64.7296),
    'Padcaya': (lat: -21.8833, lon: -64.7167),
    'Uriondo': (lat: -21.6944, lon: -64.6553),
    'Entre Ríos': (lat: -21.5264, lon: -64.1731),
    'Villa Montes': (lat: -21.2625, lon: -63.4694),
  };

  Future<({Map<String, dynamic> datos, DateTime guardado, bool cache})>
      pronostico(double lat, double lon, {String? lugar}) async {
    final prefs = await _preferencias();
    final key =
        'pronostico.${lat.toStringAsFixed(3)}.${lon.toStringAsFixed(3)}';
    try {
      final r = await _client
          .get(Uri.https('api.open-meteo.com', '/v1/forecast', {
            'latitude': lat.toStringAsFixed(3),
            'longitude': lon.toStringAsFixed(3),
            'timezone': 'America/La_Paz',
            'past_days': '1',
            'forecast_days': '7',
            'current':
                'temperature_2m,relative_humidity_2m,wind_speed_10m,wind_gusts_10m,precipitation,apparent_temperature',
            'hourly':
                'temperature_2m,precipitation_probability,precipitation,soil_temperature_0cm,soil_moisture_0_to_1cm',
            'daily':
                'temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,sunrise,sunset,shortwave_radiation_sum,uv_index_max,et0_fao_evapotranspiration'
          }))
          .timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) {
        throw ClimaServiceException(
          'El servidor de clima (Open-Meteo) respondió HTTP ${r.statusCode}. Intenta de nuevo en unos momentos.',
        );
      }
      final datos = jsonDecode(r.body) as Map<String, dynamic>;
      if (datos['current']?['time'] == null ||
          datos['daily']?['time'] is! List ||
          datos['hourly']?['time'] is! List) {
        throw const ClimaServiceException(
          'Respuesta incompleta de Open-Meteo. Toca Reintentar carga.',
        );
      }
      final ahora = DateTime.now();
      final keys =
          prefs.getKeys().where((s) => s.startsWith('pronostico.')).toList();
      if (keys.length >= 12 && !keys.contains(key)) {
        await prefs.remove(keys.first);
      }
      await prefs.setString(key,
          jsonEncode({'hora': ahora.millisecondsSinceEpoch, 'datos': datos}));
      try {
        final municipio =
            municipios.containsKey(lugar) ? lugar : 'Lugar consultado';
        final temp = datos['current']['temperature_2m'];
        final texto =
            '$municipio · ${ahora.day}/${ahora.month}/${ahora.year} · ${ahora.hour.toString().padLeft(2, '0')}:${ahora.minute.toString().padLeft(2, '0')}${temp is num ? ' · $temp °C' : ''}';
        final lista = await historial();
        await prefs.setStringList('tiempo.historial',
            [texto, ...lista.where((v) => v != texto)].take(12).toList());
      } catch (_) {
        /* La falta de espacio para el historial no invalida la lectura. */
      }
      return (datos: datos, guardado: ahora, cache: false);
    } catch (error) {
      final raw = prefs.getString(key);
      if (raw != null) {
        final data = jsonDecode(raw);
        return (
          datos: data['datos'] as Map<String, dynamic>,
          guardado: DateTime.fromMillisecondsSinceEpoch(data['hora']),
          cache: true
        );
      }
      if (error is ClimaServiceException) rethrow;
      throw ClimaServiceException(_mensajeRed(error));
    }
  }

  static String _claveSerie(double lat, double lon) {
    if (!lat.isFinite || !lon.isFinite || lat.abs() > 90 || lon.abs() > 180) {
      throw const ClimaServiceException('Revisa la ubicación elegida.');
    }
    return 'clima.era5.v1.${lat.toStringAsFixed(2)}.${lon.toStringAsFixed(2)}';
  }

  Future<SerieClima?> historicoGuardado(double lat, double lon) async {
    final clave = _claveSerie(lat, lon);
    try {
      final copia = (await _preferencias()).getString(clave);
      return copia == null ? null : SerieClima.leer(copia);
    } catch (_) {
      return null;
    }
  }

  /// Una sola consulta iniciada por el usuario. El resumen más reciente queda
  /// disponible al reabrir la misma zona, incluso después de cambiar de año.
  Future<SerieClima> historico(double lat, double lon,
      {required int anios, DateTime? ahora}) async {
    final clave = _claveSerie(lat, lon);
    if (anios < 2 || anios > 5) {
      throw const ClimaServiceException('Elige de 2 a 5 años.');
    }
    final consulta = ahora ?? DateTime.now();
    // Bolivia UTC-4. El archivo de reanálisis llega con varios días de retraso.
    final hasta =
        consulta.toUtc().subtract(const Duration(days: 7, hours: 4)).year - 1;
    final desde = hasta - anios + 1;
    final url = Uri.https('archive-api.open-meteo.com', '/v1/archive', {
      'latitude': lat.toStringAsFixed(2),
      'longitude': lon.toStringAsFixed(2),
      'models': 'era5',
      'timezone': 'America/La_Paz',
      'start_date': '$desde-01-01',
      'end_date': '$hasta-12-31',
      'daily':
          'temperature_2m_mean,temperature_2m_min,temperature_2m_max,precipitation_sum',
    });
    final SerieClima serie;
    try {
      final r = await _client.get(url).timeout(const Duration(seconds: 30));
      if (r.statusCode != 200 || r.bodyBytes.length > 1024 * 1024) {
        throw const FormatException();
      }
      serie = await compute(resumirEra5,
          (json: r.body, desde: desde, hasta: hasta, consulta: consulta));
    } catch (_) {
      throw const ClimaServiceException(
          'No se obtuvo una serie completa. Comprueba la señal e intenta de nuevo.');
    }
    try {
      final prefs = await _preferencias();
      if (!await prefs.setString(clave, serie.codificar())) {
        throw const FormatException();
      }
      final otras = prefs
          .getKeys()
          .where((k) => k.startsWith('clima.era5.v1.') && k != clave)
          .toList();
      for (final k in otras.skip(11)) {
        await prefs.remove(k);
      }
    } catch (_) {
      throw const ClimaServiceException(
          'No se pudo guardar el historial. Revisa el espacio del teléfono.');
    }
    return serie;
  }

  static const String fuente = 'Open-Meteo';

  void dispose() {
    if (_ownsClient) _client.close();
  }

  static String _mensajeRed(Object error) {
    if (error is TimeoutException) {
      return 'Open-Meteo tardó demasiado en responder (tiempo agotado). Revisa tu Wi-Fi o datos y toca Reintentar carga.';
    }
    if (error is HandshakeException || error is TlsException) {
      return 'Error de certificado seguro (HTTPS) al conectar con Open-Meteo. Verifica la fecha y hora del teléfono e intenta de nuevo.';
    }
    if (error is SocketException || error is http.ClientException) {
      return 'Sin conexión a internet para consultar Open-Meteo. Verifica Wi-Fi/datos y toca Reintentar carga.';
    }
    return 'No se pudo consultar el pronóstico por ahora. Revisa tu conexión y toca Reintentar carga.';
  }

  static ({String nombre, double lat, double lon})? _resolverMunicipio(
      String municipio) {
    final exacto = municipios[municipio];
    if (exacto != null) {
      return (nombre: municipio, lat: exacto.lat, lon: exacto.lon);
    }
    final norm = municipio.trim().toLowerCase();
    for (final e in municipios.entries) {
      if (e.key.toLowerCase() == norm || norm.contains(e.key.toLowerCase())) {
        return (nombre: e.key, lat: e.value.lat, lon: e.value.lon);
      }
    }
    return null;
  }

  Future<ClimaAgroModel> obtenerClima(
    String municipio, {
    Duration timeout = const Duration(seconds: 12),
  }) async {
    final lugar = _resolverMunicipio(municipio);
    if (lugar == null) {
      throw ClimaServiceException('No hay coordenadas para $municipio.');
    }

    try {
      final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': lugar.lat.toString(),
        'longitude': lugar.lon.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,precipitation,wind_speed_10m',
        'daily':
            'temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        'timezone': 'America/La_Paz',
      });
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw ClimaServiceException(
          'Open-Meteo respondió HTTP ${response.statusCode}.',
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final current = json['current'] as Map<String, dynamic>?;
      final daily = json['daily'] as Map<String, dynamic>?;
      if (current == null || daily == null) {
        throw const ClimaServiceException(
            'La respuesta del clima está incompleta.');
      }

      final model = ClimaAgroModel(
        municipio: municipio,
        temperaturaC: _number(current['temperature_2m'], 'temperatura'),
        humedadRelativa:
            _number(current['relative_humidity_2m'], 'humedad').round(),
        precipitacionMm: _number(current['precipitation'], 'precipitación'),
        vientoKmh: _number(current['wind_speed_10m'], 'viento'),
        maximaC: _firstNumber(daily['temperature_2m_max'], 'máxima'),
        minimaC: _firstNumber(daily['temperature_2m_min'], 'mínima'),
        probabilidadLluvia:
            _firstNumber(daily['precipitation_probability_max'], 'lluvia')
                .round(),
        horaLectura: DateTime.tryParse(current['time'] as String? ?? '') ??
            DateTime.now(),
        actualizadoUtc: DateTime.now().toUtc(),
      );
      await _guardarCache(model);
      return model;
    } catch (error) {
      final cached = await _leerCache(municipio);
      if (cached != null) return cached.marcadoDesdeCache();
      if (error is ClimaServiceException) rethrow;
      throw ClimaServiceException(_mensajeRed(error));
    }
  }

  Future<void> _guardarCache(ClimaAgroModel model) async {
    final prefs = await _preferencias();
    await prefs.setString(
        _cacheKey(model.municipio),
        jsonEncode({
          'municipio': model.municipio,
          'temperaturaC': model.temperaturaC,
          'humedadRelativa': model.humedadRelativa,
          'precipitacionMm': model.precipitacionMm,
          'vientoKmh': model.vientoKmh,
          'maximaC': model.maximaC,
          'minimaC': model.minimaC,
          'probabilidadLluvia': model.probabilidadLluvia,
          'horaLectura': model.horaLectura.toIso8601String(),
          'actualizadoUtc': model.actualizadoUtc.toIso8601String(),
        }));
  }

  Future<ClimaAgroModel?> _leerCache(String municipio) async {
    try {
      final prefs = await _preferencias();
      final raw = prefs.getString(_cacheKey(municipio));
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return ClimaAgroModel(
        municipio: json['municipio'] as String,
        temperaturaC: _number(json['temperaturaC'], 'temperatura'),
        humedadRelativa: _number(json['humedadRelativa'], 'humedad').round(),
        precipitacionMm: _number(json['precipitacionMm'], 'precipitación'),
        vientoKmh: _number(json['vientoKmh'], 'viento'),
        maximaC: _number(json['maximaC'], 'máxima'),
        minimaC: _number(json['minimaC'], 'mínima'),
        probabilidadLluvia:
            _number(json['probabilidadLluvia'], 'lluvia').round(),
        horaLectura: DateTime.parse(json['horaLectura'] as String),
        actualizadoUtc:
            DateTime.parse(json['actualizadoUtc'] as String).toUtc(),
        desdeCache: true,
      );
    } catch (error) {
      debugPrint('No se pudo leer la caché del clima: $error');
      return null;
    }
  }

  static String _cacheKey(String municipio) =>
      'lactoruta.clima.v1.${municipio.toLowerCase().replaceAll(' ', '_')}';

  static double _firstNumber(Object? value, String field) {
    if (value is! List || value.isEmpty) {
      throw ClimaServiceException('Falta el dato diario de $field.');
    }
    return _number(value.first, field);
  }

  static double _number(Object? value, String field) {
    final result = value is num ? value.toDouble() : double.tryParse('$value');
    if (result == null || !result.isFinite) {
      throw ClimaServiceException('El dato de $field no es válido.');
    }
    return result;
  }
}
