import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/main.dart';

void main() {
  testWidgets(
      'LactoRutaApp V3 renderiza los 4 perfiles completos en pantalla Android pequeña (360x800) sin overflow',
      (tester) async {
    // Viewport Android económico (360x800) requerido en Sección 5 y 10
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(LactoRutaApp(database: db));
    await tester.pumpAndSettle();

    // -------------------------------------------------------------------------
    // PERFIL 1: PRODUCTOR GANADERO (Inicio, Ordeño, Hato, Gastos, Pagos)
    // -------------------------------------------------------------------------
    expect(find.text('Mi finca lechera'), findsOneWidget);
    expect(find.byKey(const Key('prod_inicio_resultado_neto')), findsOneWidget);
    expect(find.byKey(const Key('prod_inicio_pendiente_cobro')), findsOneWidget);

    await tester.tap(find.text('Ordeño'));
    await tester.pumpAndSettle();
    expect(find.text('Producción diaria (Ordeño)'), findsOneWidget);

    await tester.tap(find.text('Hato'));
    await tester.pumpAndSettle();
    expect(find.text('Hato y sanidad del ganado'), findsOneWidget);

    await tester.tap(find.text('Gastos'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gastos_costo_real_litro')), findsOneWidget);

    await tester.tap(find.text('Pagos'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pagos_total_por_cobrar')), findsOneWidget);

    // -------------------------------------------------------------------------
    // PERFIL 2: ACOPIADOR / RECOLECTOR (Ruta, Entregas, Resumen, Sincronizar)
    // -------------------------------------------------------------------------
    await tester.tap(find.byKey(const Key('perfil_selector_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('perfil_option_acopiador')));
    await tester.pumpAndSettle();
    expect(find.text('Ruta de recolección de hoy'), findsOneWidget);

    await tester.tap(find.text('Entregas'));
    await tester.pumpAndSettle();
    expect(find.text('Acopio de leche'), findsOneWidget);
    expect(find.text('Importar CSV'), findsOneWidget);

    await tester.tap(find.text('Resumen'));
    await tester.pumpAndSettle();
    expect(find.text('Resumen de ruta'), findsOneWidget);

    await tester.tap(find.text('Sincronizar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('btn_sincronizar_ahora')), findsOneWidget);

    // -------------------------------------------------------------------------
    // PERFIL 3: PLANTA / QUESERÍA (Recepción, Quesería, Sincronizar)
    // -------------------------------------------------------------------------
    await tester.tap(find.byKey(const Key('perfil_selector_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('perfil_option_planta_queseria')));
    await tester.pumpAndSettle();
    expect(find.text('Recepción comercial y liquidaciones'), findsOneWidget);

    await tester.tap(find.text('Quesería'));
    await tester.pumpAndSettle();
    expect(find.text('Quesería artesanal y derivados'), findsOneWidget);

    // -------------------------------------------------------------------------
    // PERFIL 4: APRENDE Y COMIENZA (14 Guías, Glosario, Simulador Bs.)
    // -------------------------------------------------------------------------
    await tester.tap(find.byKey(const Key('perfil_selector_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('perfil_option_aprende')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('aprende_aviso_veterinario')), findsOneWidget);

    await tester.tap(find.text('Glosario'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('glosario_search_field')), findsOneWidget);

    await tester.tap(find.text('Simulador'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('simulador_resultado_mensual')), findsOneWidget);

    // -------------------------------------------------------------------------
    // ESPACIO V4: COMUNIDAD Y TERRITORIO (Comunidad, Asistente, Territorio, Docs)
    // -------------------------------------------------------------------------
    await tester.tap(find.byKey(const Key('perfil_selector_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('perfil_option_ecosistema_rural')));
    await tester.pumpAndSettle();
    expect(find.text('Comunidad Rural de Tarija'), findsOneWidget);

    await tester.tap(find.text('Asistente'));
    await tester.pumpAndSettle();
    expect(find.text('Asistente Rural Inteligente'), findsOneWidget);
    expect(find.byKey(const Key('switch_consentimiento_analitica')), findsOneWidget);
    await tester.tap(find.byKey(const Key('switch_consentimiento_analitica')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Territorio'));
    await tester.pumpAndSettle();
    expect(find.text('Territorio, Agua y Forraje'), findsOneWidget);

    await tester.tap(find.text('Documentos'));
    await tester.pumpAndSettle();
    expect(find.text('Mis Documentos y Normativa'), findsOneWidget);

    // Cambio a Modo Operativo Real desde la cabecera
    await tester.tap(find.byKey(const Key('modo_operacion_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_activar_modo_real')));
    await tester.pumpAndSettle();
    expect(find.text('REAL'), findsOneWidget);

    expect(tester.takeException(), isNull);

    // Desmontar árbol antes de cerrar SQLite
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
