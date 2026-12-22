import 'dart:async';
import 'dart:convert';
import 'dart:io' show HandshakeException, HttpDate, SocketException, TlsException;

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
  // Los orígenes extra se configuran únicamente si autorizan la sindicación.
  static const _rss = String.fromEnvironment('AGRO_RSS');
  static const _api = String.fromEnvironment('AGRO_JSON');
  static Uri? _origen(String origen) {
    final u = Uri.tryParse(origen.trim());
    return u != null &&
            u.scheme == 'https' &&
            u.host.isNotEmpty &&
            u.userInfo.isEmpty
        ? u
        : null;
  }

  Future<List<NoticiaAgroModel>> _leerApi(Uri u, Duration timeout) async {
    try {
      final r = await _client.get(u).timeout(timeout);
      if (r.statusCode != 200 || r.bodyBytes.length > 2000000) return [];
      return (jsonDecode(utf8.decode(r.bodyBytes)) as List)
          .whereType<Map<String, dynamic>>()
          .map(NoticiaAgroModel.fromJson)
          .where((n) =>
              _valida(n.url) &&
              n.titulo.trim().isNotEmpty &&
              n.fuente.trim().isNotEmpty)
          .take(30)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static String _titulo(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');
  static const _busquedas = [
    'ganadería lechería Tarija Bolivia',
    'agricultura Bolivia',
    'queso OR quesería OR capacitación agropecuaria Bolivia',
  ];

  void dispose() {
    if (_ownsClient) _client.close();
  }

  static const _headersRss = {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 LactoRutaTarija/1.0',
    'Accept': 'application/rss+xml, application/xml, text/xml;q=0.9, */*;q=0.8',
    'Accept-Language': 'es-BO,es-419;q=0.9,es;q=0.8',
  };

  Future<NoticiasAgroResultado> cargarNoticias({
    Duration timeout = const Duration(seconds: 12),
  }) async {
    String? ultimoError;
    void registrarError(Object error) {
      if (error is TimeoutException) {
        ultimoError ??=
            'Tiempo de espera agotado al consultar noticias agropecuarias. Revisa tu conexión y toca Reintentar carga.';
      } else if (error is HandshakeException || error is TlsException) {
        ultimoError ??=
            'Error de certificado seguro (HTTPS) al conectar con las noticias. Revisa la fecha del teléfono e intenta de nuevo.';
      } else if (error is SocketException || error is http.ClientException) {
        ultimoError ??=
            'Sin acceso a internet para cargar noticias. Comprueba Wi-Fi o datos móviles y toca Reintentar carga.';
      } else if (error is int) {
        ultimoError ??=
            'El servicio de noticias respondió HTTP $error. Toca Reintentar carga más tarde.';
      }
    }

    final resultados = await Future.wait(
      [
        for (final busqueda in _busquedas)
          _leerFeed(busqueda, timeout, onError: registrarError),
        for (final rss in _rss.split(',').take(5))
          if (_origen(rss) case final u?)
            _leerFeed('', timeout, origen: u, onError: registrarError),
        if (_origen(_api) case final api?) _leerApi(api, timeout)
      ],
    );
    final noticias = <String, NoticiaAgroModel>{};
    final titulos = <String>{};
    for (final lote in resultados) {
      for (final noticia in lote) {
        final url = Uri.parse(noticia.url).removeFragment().toString();
        final titulo = _titulo(noticia.titulo);
        if (!noticias.containsKey(url) && titulos.add(titulo.toLowerCase())) {
          noticias[url] = NoticiaAgroModel(
              titulo: titulo,
              url: url,
              fuente: _titulo(noticia.fuente),
              publicadaUtc: noticia.publicadaUtc);
        }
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
      throw NoticiasAgroServiceException(
        ultimoError ??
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
    Duration timeout, {
    Uri? origen,
    void Function(Object error)? onError,
  }) async {
    try {
      final uri = origen ??
          Uri.https('news.google.com', '/rss/search', {
            'q': busqueda,
            'hl': 'es-419',
            'gl': 'BO',
            'ceid': 'BO:es-419',
          });
      final response =
          await _client.get(uri, headers: _headersRss).timeout(timeout);
      if (response.statusCode != 200) {
        onError?.call(response.statusCode);
        return const [];
      }
      String xml;
      try {
        xml = utf8.decode(response.bodyBytes);
      } on FormatException {
        xml = response.body;
      }
      final document = XmlDocument.parse(xml);
      return document
          .findAllElements('item')
          .map((item) {
            final title = _text(item, 'title');
            final url = _text(item, 'link');
            final source = _text(item, 'source');
            final fecha = _text(item, 'pubDate');
            DateTime? date = DateTime.tryParse(fecha)?.toUtc();
            if (date == null) {
              try {
                date =
                    HttpDate.parse(fecha.replaceFirst('+0000', 'GMT')).toUtc();
              } on FormatException {
                date = null;
              }
            }
            return NoticiaAgroModel(
              titulo: title,
              url: url,
              fuente: source.isEmpty
                  ? (origen?.host ?? 'Google Noticias · Agro')
                  : source,
              publicadaUtc: date,
            );
          })
          .where((noticia) => noticia.titulo.isNotEmpty && _valida(noticia.url))
          .toList();
    } catch (error) {
      onError?.call(error);
      debugPrint('No se pudo interpretar noticias RSS: $error');
      return const [];
    }
  }

  static bool _valida(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        ['http', 'https'].contains(uri.scheme) &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
  }

  static const _marcadas = 'lactoruta.agro.favoritas.v1';
  Future<List<NoticiaAgroModel>> favoritas() async {
    final prefs = await _preferencias();
    final lista = <NoticiaAgroModel>[];
    for (final raw in prefs.getStringList(_marcadas) ?? const <String>[]) {
      try {
        final item = NoticiaAgroModel.fromJson(jsonDecode(raw));
        if (_valida(item.url)) lista.add(item);
      } catch (_) {
        continue;
      }
    }
    return lista;
  }

  Future<List<NoticiaAgroModel>> marcar(NoticiaAgroModel noticia) async {
    final lista = await favoritas();
    if (!_valida(noticia.url)) throw const FormatException();
    if (lista.any((item) => item.url == noticia.url)) {
      lista.removeWhere((item) => item.url == noticia.url);
    } else {
      if (lista.length >= 60) {
        throw const NoticiasAgroServiceException(
            'Ya tienes 60 noticias. Quita una para guardar otra.');
      }
      lista.insert(0, noticia);
    }
    if (!await (await _preferencias()).setStringList(
        _marcadas, [for (final item in lista) jsonEncode(item.toJson())])) {
      throw StateError('Error de almacenamiento');
    }
    return lista;
  }

  Future<NoticiasAgroResultado?> guardadas() => _leerCache();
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
          .where((n) => _valida(n.url))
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
