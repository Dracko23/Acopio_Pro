import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../test/widget/test_app_factory.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Finca aislada, declaración y consulta de historial', (t) async {
    SharedPreferences.setMockInitialValues({});
    final db = emptyTestDatabase();
    addTearDown(db.close);
    await t.pumpWidget(testLactoRutaApp(db));
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Finder campo(String k) => find.byKey(Key(k));
    await t.enterText(campo('setup_name_field'), 'Laboratorio');
    await tap(campo('setup_start_button'));
    await tap(find.text('Registrar entrega de leche'));
    await t.enterText(campo('declaracion_litros_field'), '25');
    await tap(campo('guardar_declaracion_button'));
    await tap(find.byTooltip('Actividad').evaluate().isEmpty
        ? find.text('Actividad').last
        : find.byTooltip('Actividad').last);
    expect(find.text('Entrega declarada'), findsOneWidget);
    expect((await db.select(db.entregasDeclaradas).get()).single.litros, 25);
    expect(await db.select(db.entregasLeche).get(), isEmpty);
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
  });
}
