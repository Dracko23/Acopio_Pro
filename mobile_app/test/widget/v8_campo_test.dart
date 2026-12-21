import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lactoruta_tarija/data/repositories/acopio_repository_impl.dart';
import 'package:lactoruta_tarija/data/repositories/borradores.dart';
import 'test_app_factory.dart';

void main() {
  for (final size in const [
    Size(320, 640),
    Size(360, 800),
    Size(412, 915),
    Size(768, 1024),
    Size(1024, 768),
    Size(1366, 768)
  ]) {
    testWidgets('V8 · $size en claro y oscuro, teclado y recuperación',
        (t) async {
      setTestViewport(t, size);
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final db = emptyTestDatabase();
      addTearDown(db.close);
      final id = await AcopioRepositoryImpl(database: db)
          .inicializarPrimeraFinca(nombreFinca: 'V8', municipio: 'San Lorenzo');
      SharedPreferences.setMockInitialValues(
          {...testSharedPreferences, 'lactoruta.setup.productor.v1': id});
      await t.pumpWidget(testLactoRutaApp(db));
      await t.pumpAndSettle();
      Future<void> toca(Finder f) async {
        await t.ensureVisible(f.last);
        await t.pumpAndSettle();
        await t.tap(f.last);
        await t.pumpAndSettle();
      }

      await toca(find.byKey(const Key('home_primary_action')));
      final litros = find.byKey(const Key('ordeno_litros_field'));
      t.view.viewInsets = FakeViewPadding(bottom: size.height * .36);
      await t.pumpAndSettle();
      await t.enterText(litros, '18,5');
      await t.pumpAndSettle();
      expect(t.getBottomLeft(find.byKey(const Key('btn_guardar_ordeno'))).dy,
          lessThanOrEqualTo(size.height * .64));
      expect((await Borradores(db).leer('ordeno/$id'))['litros'], '18,5');
      t.view.resetViewInsets();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      await t.pumpAndSettle();
      await toca(find.byKey(const Key('home_primary_action')));
      expect(find.text('18,5'), findsOneWidget);
      await toca(find.byKey(const Key('btn_guardar_ordeno')));
      expect(await Borradores(db).leer('ordeno/$id'), isEmpty);
      await toca(find.text('Mi campo'));
      expect(find.text('Ganado'), findsWidgets);
      await toca(find.text('Ganado'));
      expect(t.takeException(), isNull);
    });
  }
}
