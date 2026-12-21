import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../local/app_database.dart';
import 'borradores.dart';

typedef ContactoCampo = ({
  String id,
  String nombre,
  String tipo,
  String detalle,
  String telefono,
  bool activo
});

class EquipoCampo {
  const EquipoCampo(this.db, this.finca);
  final AppDatabase db;
  final String finca;
  String clave(String tipo, String? id) =>
      'contacto:$finca:$tipo:${id ?? "alta"}';
  Future<List<ContactoCampo>> leer() async {
    final filas = await db.customSelect(
        'SELECT * FROM equipo_campo WHERE finca=? ORDER BY activo DESC,nombre COLLATE NOCASE',
        variables: [Variable.withString(finca)]).get();
    return [
      for (final r in filas)
        (
          id: r.read<String>('id'),
          nombre: r.read<String>('nombre'),
          tipo: r.read<String>('tipo'),
          telefono: r.read<String>('telefono'),
          detalle: r.read<String>('detalle'),
          activo: r.read<int>('activo') == 1
        )
    ];
  }

  Future<void> guardar(
          {String? id,
          required String tipo,
          required String nombre,
          required String detalle,
          required String telefono}) =>
      db.transaction(() async {
        final n = nombre.trim().replaceAll(RegExp(r'\s+'), ' ');
        final t = telefono.trim();
        if (finca.isEmpty ||
            !['Personal', 'Proveedor'].contains(tipo) ||
            n.isEmpty ||
            n.length > 100 ||
            detalle.length > 180 ||
            (t.isNotEmpty && !RegExp(r'^\+?[0-9 ()-]{5,23}$').hasMatch(t)) ||
            t.isNotEmpty && t.replaceAll(RegExp('[^0-9]'), '').length < 5) {
          throw const FormatException('Revisa el nombre y el teléfono.');
        }
        final actuales = await leer();
        if (actuales.any((a) =>
            a.tipo == tipo &&
            a.nombre.toLowerCase() == n.toLowerCase() &&
            a.id != id)) {
          throw const FormatException(
              'Ese nombre ya figura en la lista. Revisa los archivados.');
        }
        if (id == null) {
          await db.customStatement(
              'INSERT INTO equipo_campo (id,finca,tipo,nombre,detalle,telefono) VALUES(?,?,?,?,?,?)',
              [const Uuid().v4(), finca, tipo, n, detalle.trim(), t]);
        } else {
          if (!actuales.any((a) => a.id == id && a.tipo == tipo)) {
            throw const FormatException('No se encontró en esta finca.');
          }
          await db.customStatement(
              'UPDATE equipo_campo SET nombre=?,detalle=?,telefono=? WHERE id=? AND finca=?',
              [n, detalle.trim(), t, id, finca]);
        }
        await Borradores(db).quitar(clave(tipo, id));
      });
  Future<void> activar(String id, bool activo) async {
    final n = await db.customUpdate(
        'UPDATE equipo_campo SET activo=? WHERE id=? AND finca=?',
        variables: [
          Variable.withInt(activo ? 1 : 0),
          Variable.withString(id),
          Variable.withString(finca)
        ]);
    if (n != 1) throw const FormatException('No se encontró en esta finca.');
  }
}
