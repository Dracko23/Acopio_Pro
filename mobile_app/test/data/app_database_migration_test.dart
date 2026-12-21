import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test('migración v2→v3 conserva datos y agrega origen_ordeno_id', () async {
    final directory = await Directory.systemTemp.createTemp('lactoruta-v2-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/legacy.sqlite');

    final v3 =
        AppDatabase.forTesting(NativeDatabase(file), seedDemoData: false);
    await v3.customStatement('''
      INSERT INTO centros_acopio (id, nombre_centro, ubicacion, capacidad_litros)
      VALUES ('legacy-center', 'Centro existente', 'San Lorenzo', 5000)
    ''');
    await v3.close();

    final legacy = sqlite.sqlite3.open(file.path);
    legacy.execute('ALTER TABLE entregas_leche DROP COLUMN origen_ordeno_id');
    legacy.execute('PRAGMA user_version = 2');
    legacy.dispose();

    final upgraded =
        AppDatabase.forTesting(NativeDatabase(file), seedDemoData: false);
    addTearDown(upgraded.close);

    final center = await upgraded.select(upgraded.centrosAcopio).getSingle();
    expect(center.nombreCentro, 'Centro existente');
    expect(center.ubicacion, 'San Lorenzo');
    final columns =
        await upgraded.customSelect('PRAGMA table_info(entregas_leche)').get();
    expect(
        columns
            .any((column) => column.read<String>('name') == 'origen_ordeno_id'),
        isTrue);
  });

  test('migración v3→v4 conserva operación y crea declaraciones aparte',
      () async {
    final directory = await Directory.systemTemp.createTemp('lactoruta-v3-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/legacy.sqlite');

    final v4 =
        AppDatabase.forTesting(NativeDatabase(file), seedDemoData: false);
    await v4.customStatement('''
      INSERT INTO centros_acopio (id, nombre_centro, ubicacion, capacidad_litros)
      VALUES ('legacy-center-v3', 'Centro existente', 'San Lorenzo', 5000)
    ''');
    await v4.close();

    final legacy = sqlite.sqlite3.open(file.path);
    legacy.execute('DROP TABLE entregas_declaradas');
    legacy.execute('PRAGMA user_version = 3');
    legacy.dispose();

    final upgraded =
        AppDatabase.forTesting(NativeDatabase(file), seedDemoData: false);
    addTearDown(upgraded.close);

    final center = await (upgraded.select(upgraded.centrosAcopio)
          ..where((row) => row.id.equals('legacy-center-v3')))
        .getSingle();
    expect(center.nombreCentro, 'Centro existente');
    final declarationTable = await upgraded.customSelect('''
      SELECT name FROM sqlite_master
      WHERE type = 'table' AND name = 'entregas_declaradas'
    ''').get();
    expect(declarationTable, hasLength(1));
    final declarations = await upgraded
        .customSelect('SELECT COUNT(*) AS total FROM entregas_declaradas')
        .getSingle();
    expect(declarations.read<int>('total'), 0);
  });
}
