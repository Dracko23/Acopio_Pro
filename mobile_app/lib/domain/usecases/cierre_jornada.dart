import '../models/salida_campo.dart';
import 'lacto_ia.dart';

typedef IndicadorCampo = ({
  String etiqueta,
  String valor,
  String detalle,
  String ruta
});

/// Conciliación por fecha del evento y saldos actuales separados de los flujos.
class CierreJornada {
  CierreJornada(this.r, this.inicio, this.fin, Iterable<Salida> movimientos)
      : ventas = movimientos
            .where((v) => v.total > 0 && !v.fecha.isAfter(r.ahora))
            .toList(),
        otros = movimientos
            .where((v) =>
                v.total == 0 && v.unidad == 'L' && !v.fecha.isAfter(r.ahora))
            .toList();
  final ResumenFinca r;
  final DateTime inicio, fin;
  final List<Salida> ventas, otros;
  bool dentro(DateTime f) => !f.isBefore(inicio) && f.isBefore(fin);
  int get vendido =>
      r.confirmadas
          .where((l) => dentro(l.fechaEntregaUtc))
          .fold<int>(0, (n, e) => n + e.totalEsperadoCentavos) +
      ventas.where((v) => dentro(v.fecha)).fold<int>(0, (n, e) => n + e.total);
  int get cobrado =>
      r.pagos
          .where((p) => dentro(p.fechaPagoUtc))
          .fold<int>(0, (n, e) => n + centavos(e.montoBs)) +
      ventas
          .where((v) =>
              v.cobrada != null &&
              dentro(v.cobrada!) &&
              !v.cobrada!.isAfter(r.ahora))
          .fold<int>(0, (n, e) => n + e.total);
  int get gasto => r.gastos
      .where((g) => dentro(g.fechaUtc))
      .fold<int>(0, (n, g) => n + centavos(g.montoBs));
  int get pendiente =>
      r.saldo +
      ventas
          .where((v) => v.cobrada == null)
          .fold<int>(0, (n, e) => n + e.total);
  double get producido => r.producido(inicio, fin);
  double get libres => sumar(r.ordenos, (o) => o.libres);
  List<IndicadorCampo> indicadores() {
    final recibos = r.entregas.where((e) => dentro(e.fechaHoraEntrega));
    final aceptado =
        sumar(recibos.where((e) => e.esAceptada), (e) => e.litrosAceptados);
    final liquidas = r.confirmadas.where((l) => dentro(l.fechaEntregaUtc));
    final facturados = sumar(liquidas, (l) => l.litros);
    final monto = liquidas.fold<int>(0, (n, l) => n + l.totalEsperadoCentavos);
    final hayGastos = r.gastos.any((g) => dentro(g.fechaUtc));
    final directa = sumar(
        ventas.where(
            (e) => dentro(e.fecha) && e.producto.startsWith('Venta directa ·')),
        (v) => v.cantidad);
    final pendientes = sumar(
        r.pendientes.where((p) => dentro(p.fechaHoraUtc)), (p) => p.litros);
    final recibidos = sumar(recibos, (e) => e.cantidadLitros);
    final rechazados = sumar(recibos, (e) => e.rechazoTotal);
    String pct(double n) => recibidos == 0
        ? ''
        : ' (${(n * 100 / recibidos).toStringAsFixed(1)} %)';
    return [
      (
        etiqueta: 'Por cobrar hoy',
        valor: moneda(pendiente / 100),
        detalle:
            'Saldo actual de todos los periodos. Leche liquidada · ${moneda(r.saldo / 100)}. Otras ventas pendientes · ${moneda((pendiente - r.saldo) / 100)}.',
        ruta: 'balance'
      ),
      (
        etiqueta: 'Cobrado',
        valor: moneda(cobrado / 100),
        detalle:
            'Abonos y cobros registrados durante el periodo, incluso de ventas anteriores.',
        ruta: 'balance'
      ),
      (
        etiqueta: 'Vendido',
        valor: moneda(vendido / 100),
        detalle:
            '${moneda(monto / 100)} en liquidaciones confirmadas por fecha de entrega. ${moneda((vendido - monto) / 100)} en otras ventas. Venta directa de leche · ${litros(directa)}.${facturados > 0 ? ' Precio medio ponderado de leche liquidada · ${moneda(monto / 100 / facturados)}/L.' : ''}',
        ruta: 'balance'
      ),
      (
        etiqueta: 'Gastos',
        valor: moneda(gasto / 100),
        detalle: hayGastos
            ? 'Movimiento neto de caja · ${moneda((cobrado - gasto) / 100)}. Solo incluye importes anotados.'
            : 'Faltan gastos para estimar un resultado.',
        ruta: 'gastos'
      ),
      (
        etiqueta: 'Producido',
        valor: litros(producido),
        detalle:
            'Suma de ordeños. Las mediciones individuales se comparan por separado.',
        ruta: 'panel'
      ),
      (
        etiqueta: 'Entregado',
        valor: litros(recibidos),
        detalle:
            'Volumen registrado al recibir. Aparte, ${litros(pendientes)} declarados pendientes de confirmación.',
        ruta: 'entregas'
      ),
      (
        etiqueta: 'Aceptado',
        valor: litros(aceptado),
        detalle:
            'Volumen aceptado en control${pct(aceptado)}. No implica que esté cobrado.',
        ruta: 'entregas'
      ),
      (
        etiqueta: 'Rechazado',
        valor: litros(rechazados),
        detalle:
            'Rechazo registrado${pct(rechazados)}. Se excluye al liquidar.',
        ruta: 'entregas'
      ),
      (
        etiqueta: 'Disponible',
        valor: litros(libres),
        detalle:
            'Saldo de todos los ordeños a la fecha, descontando destinos ya asignados. En el periodo hubo ${litros(sumar(otros.where((v) => dentro(v.fecha)), (v) => v.cantidad))} de consumo familiar o descarte.',
        ruta: 'panel'
      ),
      (
        etiqueta: 'Resultado est.',
        valor: hayGastos && vendido > 0
            ? moneda((vendido - gasto) / 100)
            : 'Sin datos',
        detalle:
            'Ventas menos gastos anotados. Puede faltar parte del costo real. Se requieren ventas y gastos.',
        ruta: 'panel'
      )
    ];
  }
}
