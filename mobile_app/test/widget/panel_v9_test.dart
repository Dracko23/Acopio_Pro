import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lactoruta_tarija/domain/models/ganaderia_models.dart';
import 'package:lactoruta_tarija/domain/usecases/lacto_ia.dart';
import 'package:lactoruta_tarija/presentation/screens/panel_v9.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> mostrar(WidgetTester t, Widget screen) async {
    await t.binding.setSurfaceSize(const Size(360, 2400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(home: screen));
    await t.pumpAndSettle();
  }

  testWidgets(
      'Panel semanal filtra la finca, cambia de fecha y explica cada barra',
      (t) async {
    final hoy = DateTime(2026, 6, 11, 14);
    RegistroOrdenoModel crear(String finca, int dia, double litros) =>
        RegistroOrdenoModel(
            id: '$dia-$finca',
            productorId: finca,
            fechaUtc: DateTime(2026, 6, dia, 8).toUtc(),
            turno: TurnoOrdeno.manana,
            litros: litros,
            vacasEnOrdeno: 1,
            destino: DestinoOrdeno.porAsignar);
    final r = ResumenFinca(finca: 'a', ahora: hoy, produccion: [
      crear('a', 10, 8),
      crear('a', 11, 12),
      crear('b', 11, 50)
    ]);
    await mostrar(t, PanelV9(r));
    expect(find.text(litros(20)), findsOneWidget);
    expect(find.text('Sin datos'), findsOneWidget);
    await t.tap(find.text('Hoy'));
    await t.pumpAndSettle();
    expect(find.text(litros(12)), findsOneWidget);
    await t.tap(find.text('11/6'));
    await t.pumpAndSettle();
    expect(find.text('Mañana'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets(
      'Precio ponderado de las liquidaciones y saldo sin sumar propuestas',
      (t) async {
    final hoy = DateTime(2026, 6, 11, 14);
    LiquidacionEntregaModel cuenta(String id, double litros, double precio,
            {EstadoLiquidacion estado = EstadoLiquidacion.liquidado}) =>
        LiquidacionEntregaModel(
            id: id,
            entregaId: id,
            productorId: 'a',
            productorNombre: 'Finca',
            compradorId: 'u',
            compradorNombre: 'Centro',
            fechaEntregaUtc: hoy.toUtc(),
            litros: litros,
            precioPactadoBs: precio,
            descuentosBs: 0,
            totalEsperadoBs: litros * precio,
            estado: estado,
            movimientos: const []);
    await mostrar(
        t,
        PanelV9(ResumenFinca(finca: 'a', ahora: hoy, cuentas: [
          cuenta('1', 1, 5),
          cuenta('2', 3, 7),
          cuenta('3', 20, 99, estado: EstadoLiquidacion.pendienteLiquidacion)
        ])));
    expect(find.text(moneda(6.5)), findsOneWidget);
    expect(find.text(moneda(26)), findsNWidgets(2));
    expect(t.takeException(), isNull);
  });
  testWidgets(
      'Comparar dos planes con decimales y recuperar solo el ámbito propio',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    await mostrar(t, const SimuladorCampo(ambito: 'a'));
    Future<void> pulsar(String nombre) async {
      await t.tap(find.text(nombre));
      await t.pumpAndSettle();
    }

    await pulsar('Calcular A');
    expect(find.textContaining('Completa cada importe'), findsOneWidget);
    const numeros = ['10', '4,5', '2', '15', '30'];
    for (int i = 0; i < numeros.length; i++) {
      await t.enterText(find.byType(TextField).at(i), numeros[i]);
    }
    await pulsar('Calcular A');
    expect(find.text(moneda(10)), findsOneWidget);
    await t.enterText(find.byType(TextField).at(1), '6');
    await pulsar('Calcular B');
    expect(find.text(moneda(15)), findsOneWidget);
    for (final ambito in ['b', 'a']) {
      await t.pumpWidget(MaterialApp(
          home: SimuladorCampo(key: ValueKey(ambito), ambito: ambito)));
      await t.pumpAndSettle();
      expect(find.text('Comparación de resultados'),
          ambito == 'a' ? findsOneWidget : findsNothing);
    }
    expect(t.takeException(), isNull);
  });
}
