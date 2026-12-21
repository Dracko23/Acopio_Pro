import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';

void main() {
  test('Migrar solamente una copia temporal de la base respaldada', () async {
    final origen = File(Platform.environment['LAB_RESPALDO']!);
    final temp = await Directory.systemTemp.createTemp('v62-');
    addTearDown(() => temp.delete(recursive: true));
    final copia = await origen.copy('${temp.path}/copia.sqlite');
    final sql = sqlite3.open(copia.path, mode: OpenMode.readOnly);
    final antes = {
      for (final t in [
        'productores',
        'entregas_leche',
        'controles_calidad',
        'registros_ordeno'
      ])
        t: sql.select('SELECT COUNT(*) n FROM $t').single['n']
    };
    sql.dispose();
    final db =
        AppDatabase.forTesting(NativeDatabase(copia), seedDemoData: false);
    addTearDown(db.close);
    expect(
        (await db.customSelect('PRAGMA user_version').getSingle())
            .data
            .values
            .single,
        5);
    expect(
        (await db.customSelect('PRAGMA integrity_check').getSingle())
            .data
            .values
            .single,
        'ok');
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    for (final e in antes.entries) {
      expect(
          (await db.customSelect('SELECT COUNT(*) n FROM ${e.key}').getSingle())
              .data['n'],
          e.value);
    }
  });
}
