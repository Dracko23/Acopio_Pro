import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/clima_agro_model.dart';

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

  static const Map<String, ({double lat, double lon})> _municipios = {
    'San Lorenzo': (lat: -21.4167, lon: -64.7500),
    // Comunidades de instalaciones anteriores dentro de San Lorenzo.
    'Erquis': (lat: -21.4167, lon: -64.7500),
    'Cercado': (lat: -21.5355, lon: -64.7296),
    'Padcaya': (lat: -21.8833, lon: -64.7167),
    'Uriondo': (lat: -21.6944, lon: -64.6553),
    'Entre Ríos': (lat: -21.5264, lon: -64.1731),
    'Villa Montes': (lat: -21.2625, lon: -63.4694),
  };

  static const String fuente = 'Open-Meteo';

  void dispose() {
    if (_ownsClient) _client.close();
  }

  Future<ClimaAgroModel> obtenerClima(
    String municipio, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final lugar = _municipios[municipio];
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
          'Open-Meteo respondió ${response.statusCode}.',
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
      throw ClimaServiceException(
        'No se pudo actualizar el clima y todavía no hay una lectura guardada: $error',
      );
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
