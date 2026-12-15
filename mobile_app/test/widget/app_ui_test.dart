import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/main.dart';

void main() {
  testWidgets(
      'LactoRutaApp V2 renderiza las 5 pestañas agro-lecheras sin overflow ni textos cortados',
      (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(LactoRutaApp(database: db));
    await tester.pumpAndSettle();

    // 1. Pestaña Inicio (Tablero del Valle)
    expect(find.text('LactoRuta Tarija'), findsOneWidget);
    expect(find.text('Valor a liquidar hoy'), findsOneWidget);
    expect(find.text('Registrar entrega'), findsOneWidget);

    // 2. Pestaña Acopio + búsqueda por comunidad tarijeña
    await tester.tap(find.text('Acopio'));
    await tester.pumpAndSettle();
    expect(find.text('Acopio de leche'), findsOneWidget);
    expect(find.text('Importar CSV'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('registros_search_field')),
      'Erquis',
    );
    await tester.pumpAndSettle();
    expect(find.text('Juan Carlos Méndez'), findsOneWidget);

    // 3. Pestaña Hato (Hato y Fincas + liquidaciones en Bs.)
    await tester.tap(find.text('Hato'));
    await tester.pumpAndSettle();
    expect(find.text('Hato y Fincas'), findsOneWidget);
    expect(find.text('Saldo por cobrar'), findsAtLeast(1));

    // 4. Pestaña Quesería (Calculadora Queso/Yogurt + SQLite + Costos Bs/L)
    await tester.tap(find.text('Quesería'));
    await tester.pumpAndSettle();
    expect(find.text('Quesería y Costos'), findsOneWidget);
    expect(find.byKey(const Key('queseria_resultado_cantidad')), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('btn_guardar_lote_queseria')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_guardar_lote_queseria')));
    await tester.pumpAndSettle();
    expect(find.text('Bitácora local de quesería (SQLite)'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Costos Bs/L'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('costos_resultado_bs_l')), findsOneWidget);

    // 5. Pestaña Sincronizar (3 Nodos Híbridos)
    await tester.tap(find.text('Sincronizar'));
    await tester.pumpAndSettle();
    expect(find.text('Sincronización'), findsOneWidget);
    expect(find.byKey(const Key('btn_sincronizar_ahora')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Desmonta el árbol para liberar streams Drift antes de db.close()
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
