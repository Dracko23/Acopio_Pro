import 'package:flutter/services.dart';
import 'package:drift/drift.dart';
import '../local/app_database.dart';

class CapturaCampo {
  const CapturaCampo(this.db);
  final AppDatabase db;
  static const canal = MethodChannel('lactoruta/campo');
  static Future<T?> obtener<T>(String tipo, {bool archivo = false}) =>
      canal.invokeMethod<T>(
          tipo, {'archivo': archivo}).timeout(const Duration(minutes: 2));

  static Future<bool> abrirAjustes() async {
    try {
      return (await canal.invokeMethod<bool>('abrirAjustes')) == true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> abrirUbicacion() async {
    try {
      return (await canal.invokeMethod<bool>('abrirUbicacion')) == true;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, bool>> estadoDictado() async {
    try {
      return await canal.invokeMapMethod<String, bool>('estadoDictado') ??
          const {};
    } catch (_) {
      return const {};
    }
  }

  Future<void> guardar(String id, Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > 6000000) throw const FormatException();
    await db.customStatement(
        'INSERT OR REPLACE INTO evidencias_locales(clave,foto) VALUES (?,?)',
        [id, bytes]);
  }

  Future<Uint8List?> foto(String id) async => (await db.customSelect(
          'SELECT foto FROM evidencias_locales WHERE clave=?',
          variables: [Variable.withString(id)]).getSingleOrNull())
      ?.read<Uint8List>('foto');

  Future<void> guardarAudio(String clave, Uint8List audio) async {
    if (audio.length < 100 || audio.length > 500000) {
      throw const FormatException();
    }
    await db.customStatement(
        'INSERT OR REPLACE INTO notas_audio VALUES (?,?)', [clave, audio]);
  }

  Future<Uint8List?> audio(String clave) async =>
      (await db.customSelect('SELECT audio FROM notas_audio WHERE clave=?',
              variables: [Variable.withString(clave)]).getSingleOrNull())
          ?.read<Uint8List>('audio');
  Future<void> quitarAudio(String clave) =>
      db.customStatement('DELETE FROM notas_audio WHERE clave=?', [clave]);

  static ({String? monto, String? referencia}) sugerir(String texto) {
    final monto = RegExp(
            r'\b(?:total|importe|monto)\s*[:=]?\s*(?:Bs\.?\s*)?(\d+(?:[.,]\d{1,2})?)(?![\d.,])',
            caseSensitive: false)
        .firstMatch(texto)
        ?.group(1);
    final ref = RegExp(
            r'\b(?:recibo|referencia|comprobante|ref)\s*(?:n[°ºo.]*)?\s*[:#-]?\s*([A-Za-z0-9-]*\d[A-Za-z0-9-]*)',
            caseSensitive: false)
        .firstMatch(texto)
        ?.group(1);
    return (monto: monto?.replaceAll(',', '.'), referencia: ref);
  }
}
