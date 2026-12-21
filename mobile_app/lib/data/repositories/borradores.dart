import 'dart:convert';
import 'package:drift/drift.dart';
import '../local/app_database.dart';

/// Las claves incluyen la finca y el formulario. Nunca se sincronizan.
class Borradores {
  const Borradores(this.db);
  final AppDatabase db;
  Future<Map<String, String>> leer(String clave) async {
    final fila = await db.customSelect(
        'SELECT datos FROM borradores_campo WHERE clave=?',
        variables: [Variable.withString(clave)]).getSingleOrNull();
    if (fila == null) return {};
    try {
      return (jsonDecode(fila.read<String>('datos')) as Map)
          .cast<String, String>();
    } on FormatException {
      return {};
    }
  }

  Future<void> guardar(String clave, Map<String, String> datos) =>
      db.customStatement(
          'INSERT OR REPLACE INTO borradores_campo VALUES (?, ?, ?)',
          [clave, jsonEncode(datos), DateTime.now().millisecondsSinceEpoch]);
  Future<void> quitar(String clave) =>
      db.customStatement('DELETE FROM borradores_campo WHERE clave=?', [clave]);
}
