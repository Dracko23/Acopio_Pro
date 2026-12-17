import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xml/xml.dart';

import '../local/app_database.dart';
import '../../domain/models/noticia_agro_model.dart';

class NoticiasAgroServiceException implements Exception {
  const NoticiasAgroServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}

class NoticiasAgroService {
  NoticiasAgroService({
    AppDatabase? database,
    http.Client? client,
    Future<SharedPreferences> Function()? preferencias,
  })  : _database = database,
        _client = client ?? http.Client(),
        _ownsClient = client == null,
        _preferencias = preferencias ?? SharedPreferences.getInstance;

  final http.Client _client;
  final AppDatabase? _database;
  final bool _ownsClient;
  final Future<SharedPreferences> Function() _preferencias;

  static const _cacheKey = 'lactoruta.noticias_agro.v1';
  static const _busquedas = [
    'ganadería lechería Tarija Bolivia',
    'agricultura Bolivia',
  ];

  void dispose() {
    if (_ownsClient) _client.close();
  }

  Future<NoticiasAgroResultado> cargarNoticias({
    Duration timeout = const Duration(seconds: 12),
  }) async {
    final resultados = await Future.wait(
      _busquedas.map((busqueda) => _leerFeed(busqueda, timeout)),
    );
    final noticias = <String, NoticiaAgroModel>{};
    for (final lote in resultados) {
      for (final noticia in lote) {
        noticias.putIfAbsent(noticia.url, () => noticia);
      }
    }
    final ordenadas = noticias.values.toList()
      ..sort((a, b) {
        final fechaA = a.publicadaUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
        final fechaB = b.publicadaUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
        return fechaB.compareTo(fechaA);
      });

    if (ordenadas.isEmpty) {
      final cache = await _leerCache();
      if (cache != null) return cache;
      throw const NoticiasAgroServiceException(
        'No se pudieron cargar noticias y todavía no hay publicaciones guardadas.',
      );
    }

    final resultado = NoticiasAgroResultado(
      noticias: ordenadas.take(20).toList(),
      actualizadoUtc: DateTime.now().toUtc(),
      desdeCache: false,
    );
    await _guardarCache(resultado);
    return resultado;
  }

  Future<List<NoticiaAgroModel>> _leerFeed(
    String busqueda,
    Duration timeout,
  ) async {
    try {
      final uri = Uri.https('news.google.com', '/rss/search', {
        'q': busqueda,
        'hl': 'es-419',
        'gl': 'BO',
        'ceid': 'BO:es-419',
      });
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) return const [];
      final document = XmlDocument.parse(response.body);
      return document
          .findAllElements('item')
          .map((item) {
            final title = _text(item, 'title');
            final url = _text(item, 'link');
            final source = _text(item, 'source');
            final date = DateTime.tryParse(_text(item, 'pubDate'))?.toUtc();
            return NoticiaAgroModel(
              titulo: title,
              url: url,
              fuente: source.isEmpty ? 'Google Noticias · Agro' : source,
              publicadaUtc: date,
            );
          })
          .where((noticia) =>
              noticia.titulo.isNotEmpty && noticia.url.startsWith('http'))
          .toList();
    } catch (error) {
      debugPrint('No se pudo interpretar noticias RSS: $error');
      return const [];
    }
  }

  static String _text(XmlElement element, String name) =>
      element.findElements(name).firstOrNull?.innerText.trim() ?? '';

  Future<void> _guardarCache(NoticiasAgroResultado resultado) async {
    final payload = jsonEncode({
      'actualizadoUtc': resultado.actualizadoUtc?.toIso8601String(),
      'noticias':
          resultado.noticias.map((noticia) => noticia.toJson()).toList(),
    });
    if (_database case final database?) {
      await database.customInsert(
        'INSERT INTO noticias_agro_cache (id, payload, actualizado_ms) '
        'VALUES (?, ?, ?) ON CONFLICT(id) DO UPDATE SET '
        'payload = excluded.payload, actualizado_ms = excluded.actualizado_ms',
        variables: [
          Variable.withString('rss'),
          Variable.withString(payload),
          Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        ],
      );
      return;
    }
    final prefs = await _preferencias();
    await prefs.setString(_cacheKey, payload);
  }

  Future<NoticiasAgroResultado?> _leerCache() async {
    try {
      String? raw;
      if (_database case final database?) {
        final row = await database
            .customSelect(
              "SELECT payload FROM noticias_agro_cache WHERE id = 'rss'",
            )
            .getSingleOrNull();
        raw = row?.read<String>('payload');
      } else {
        final prefs = await _preferencias();
        raw = prefs.getString(_cacheKey);
      }
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final noticias = (json['noticias'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(NoticiaAgroModel.fromJson)
          .toList();
      if (noticias.isEmpty) return null;
      return NoticiasAgroResultado(
        noticias: noticias,
        actualizadoUtc:
            DateTime.tryParse(json['actualizadoUtc'] as String? ?? '')?.toUtc(),
        desdeCache: true,
      );
    } catch (_) {
      return null;
    }
  }
}
