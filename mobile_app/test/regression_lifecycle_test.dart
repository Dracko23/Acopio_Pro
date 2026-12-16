import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/data/local/app_database.dart';
import 'package:lactoruta_tarija/main.dart';

void main() {
  testWidgets('Repro A: Desktop 1280x720 -> resize across 520px', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(LactoRutaApp(database: db));
    await tester.pumpAndSettle();

    // Simular cambio de tamaño de ventana en Linux desktop (400 -> 1280 -> 400 -> 1024)
    tester.view.physicalSize = const Size(1280, 720);
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Repro B: Desktop 1280x720 switching profiles, tabs, modals & snackbars',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(LactoRutaApp(database: db));
    await tester.pumpAndSettle();

    // 1. Navegar pestañas Perfil 1 + abrir y guardar modal en Ordeño (dispara SnackBar)
    await tester.tap(find.text('Ordeño'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fab_nuevo_ordeno')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('ordeno_litros_field')), '45');
    await tester.tap(find.byKey(const Key('btn_guardar_ordeno')));
    await tester.pumpAndSettle();

    // Cambiar de pestaña con SnackBar activo!
    await tester.tap(find.text('Hato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gastos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pagos'));
    await tester.pumpAndSettle();

    // 2. Cambiar a Acopiador y abrir modal de recepción rápida
    await tester.tap(find.byKey(const Key('perfil_selector_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('perfil_option_acopiador')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Entregas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resumen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sincronizar'));
    await tester.pumpAndSettle();

    // 3. Cambiar a Planta / Quesería y abrir modal Nuevo lote
    await tester.tap(find.byKey(const Key('perfil_selector_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('perfil_option_planta_queseria')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quesería'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fab_nueva_elaboracion')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_guardar_elaboracion')));
    await tester.pumpAndSettle();

    // 4. Cambiar a Aprende -> volver a Productor -> cambiar a Modo Real -> volver a Modo DEMO
    await tester.tap(find.byKey(const Key('perfil_selector_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('perfil_option_aprende')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Glosario'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simulador'));
    await tester.pumpAndSettle();

    // 5. Cambiar a Comunidad y Territorio (V4), publicar aporte con modal y navegar 4 pestañas
    await tester.tap(find.byKey(const Key('perfil_selector_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('perfil_option_ecosistema_rural')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_nueva_publicacion_comunidad')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('com_titulo_field')),
      'Conservación de agua en atajado',
    );
    await tester.enterText(
      find.byKey(const Key('com_problema_field')),
      'Evaporación rápida en primavera',
    );
    await tester.enterText(
      find.byKey(const Key('com_solucion_field')),
      'Sombra perimetral y limpieza de sedimentos',
    );
    await tester.ensureVisible(find.byKey(const Key('btn_confirmar_publicacion')));
    await tester.tap(find.byKey(const Key('btn_confirmar_publicacion')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Asistente'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Territorio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Documentos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('modo_operacion_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_activar_modo_real')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('perfil_selector_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('perfil_option_productor')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Repro C: Reconstrucción de LactoRutaApp (simula hot reload / parent rebuild)',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(LactoRutaApp(database: db));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ordeño'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hato'));
    await tester.pumpAndSettle();

    // Parent rebuild
    await tester.pumpWidget(LactoRutaApp(database: db));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
