import 'dart:math' as math;
import 'package:intl/intl.dart';
import '../models/ganaderia_models.dart';
import '../models/declaracion_entrega_model.dart';
import '../models/entrega_con_calidad.dart';
import '../models/clima_agro_model.dart';

String normalizar(String t) {
  var v = t.toLowerCase();
  for (final r in [
    ('á', 'a'),
    ('é', 'e'),
    ('í', 'i'),
    ('ó', 'o'),
    ('ú', 'u'),
    ('ü', 'u')
  ]) {
    v = v.replaceAll(r.$1, r.$2);
  }
  return v.replaceAll(RegExp(r'[^a-zñ0-9.,]+'), ' ').trim();
}

String litros(num n) => '${NumberFormat('0.##', 'es').format(n)} L';
String moneda(num n) => 'Bs ${NumberFormat('#,##0.00', 'es').format(n)}';
DateTime diaLocal(DateTime d) {
  final x = d.toLocal();
  return DateTime(x.year, x.month, x.day);
}

double sumar<T>(Iterable<T> datos, num Function(T) obtener) =>
    datos.fold<double>(0, (n, e) => n + obtener(e));
int centavos(num bs) => (bs * 100).round();

/// Una vista de solo lectura. El ámbito se determina antes de interpretar texto.
/// Todas las colecciones de entrada se filtran por id, incluso para un administrador.
class ResumenFinca {
  ResumenFinca(
      {required this.finca,
      required this.ahora,
      Iterable<RegistroOrdenoModel> produccion = const [],
      Iterable<EntregaConCalidad> recepciones = const [],
      Iterable<DeclaracionEntregaModel> declaraciones = const [],
      Iterable<LiquidacionEntregaModel> cuentas = const [],
      Iterable<GastoGanaderoModel> costos = const [],
      Iterable<AnimalHatoModel> hato = const []})
      : ordenos = produccion
            .where((e) =>
                finca.isNotEmpty &&
                e.productorId == finca &&
                !e.esDemo &&
                !e.fechaUtc.isAfter(ahora))
            .toList()
          ..sort((a, b) => b.fechaUtc.compareTo(a.fechaUtc)),
        entregas = recepciones
            .where((e) =>
                finca.isNotEmpty &&
                e.productorId == finca &&
                !e.fechaHoraEntrega.isAfter(ahora))
            .toList(),
        pendientes = declaraciones
            .where((e) =>
                finca.isNotEmpty && e.productorId == finca && e.pendiente)
            .toList(),
        liquidaciones = cuentas
            .where(
                (e) => finca.isNotEmpty && e.productorId == finca && !e.esDemo)
            .toList(),
        gastos = costos
            .where((e) =>
                finca.isNotEmpty &&
                e.productorId == finca &&
                !e.esDemo &&
                !e.fechaUtc.isAfter(ahora))
            .toList(),
        animales = hato
            .where(
                (e) => finca.isNotEmpty && e.productorId == finca && !e.esDemo)
            .toList();
  final String finca;
  final DateTime ahora;
  final List<RegistroOrdenoModel> ordenos;
  final List<EntregaConCalidad> entregas;
  final List<DeclaracionEntregaModel> pendientes;
  final List<LiquidacionEntregaModel> liquidaciones;
  final List<GastoGanaderoModel> gastos;
  final List<AnimalHatoModel> animales;
  DateTime get hoy => diaLocal(ahora);
  DateTime get semana => hoy.subtract(Duration(days: hoy.weekday - 1));
  DateTime get mes => DateTime(hoy.year, hoy.month);
  double producido(DateTime inicio, [DateTime? fin]) => sumar(
      ordenos.where((o) =>
          !o.fechaUtc.isBefore(inicio) &&
          (fin == null || o.fechaUtc.isBefore(fin))),
      (o) => o.litros);
  int gastoDesde(DateTime inicio) => gastos
      .where((e) => !e.fechaUtc.isBefore(inicio))
      .fold<int>(0, (n, e) => n + centavos(e.montoBs));
  int get saldo =>
      liquidaciones.fold<int>(0, (n, e) => n + centavos(e.saldoPendienteBs));
  List<MovimientoPagoModel> get pagos => liquidaciones
      .expand((e) =>
          e.movimientos.where((p) => !p.esDemo && p.liquidacionId == e.id))
      .toList()
    ..sort((a, b) => b.fechaPagoUtc.compareTo(a.fechaPagoUtc));
  int get pagado => pagos.fold<int>(0, (n, p) => n + centavos(p.montoBs));
  double get aceptados =>
      sumar(entregas.where((e) => e.esAceptada), (e) => e.litrosAceptados);
  double get rechazados => sumar(entregas, (e) => e.rechazoTotal);
  double get recibidos => sumar(entregas, (e) => e.cantidadLitros);
  double get porConfirmar => sumar(pendientes, (d) => d.litros);
  double? get costoLitro =>
      producido(mes) > 0 && gastos.any((e) => !e.fechaUtc.isBefore(mes))
          ? gastoDesde(mes) / 100 / producido(mes)
          : null;
}

enum PasoIA {
  ordeno,
  gasto,
  entrega,
  cobros,
  animal,
  agenda,
  clima,
  biblioteca
}

class RespuestaIA {
  const RespuestaIA(this.texto, {this.paso, this.cantidad, this.detalle = ''});
  final String texto, detalle;
  final PasoIA? paso;
  final double? cantidad;
}

class LactoIA {
  static const insuficiente =
      'Todavía no tienes registros suficientes para calcularlo.';
  static const preguntas = [
    '¿Cuánto produje hoy?',
    '¿Cuánto me deben?',
    '¿Cuánto me pagaron?',
    '¿Qué actividades tengo pendientes?',
    '¿Cuánto cuesta producir un litro?',
    '¿Cómo estará el clima?'
  ];
  static RespuestaIA interpretar(String entrada, ResumenFinca r,
      {List<String> tareas = const [], ClimaAgroModel? clima}) {
    final q = normalizar(entrada);
    const falta = RespuestaIA(insuficiente);
    if (q.isEmpty || q.length > 420) {
      return const RespuestaIA('Escribe una pregunta breve.');
    }
    if (RegExp(
            r'\b(otra finca|otros productores|otro productor|sql|select|delete|update|insert|drop|eliminar|borrar|anular|transferir)\b')
        .hasMatch(q)) {
      return const RespuestaIA(
          'Solo puedo consultar tu finca y abrir formularios para que los revises.');
    }
    if (r.finca.isEmpty) {
      return const RespuestaIA(
          'Selecciona tu finca antes de consultar registros.',
          paso: PasoIA.biblioteca);
    }
    bool tiene(String pat) => RegExp(pat).hasMatch(q);
    if (tiene(
        r'\b(registrar|registra|anotar|anota|agregar|agrega|quiero guardar)\b')) {
      if (tiene('recordatorio|actividad|tarea')) {
        return RespuestaIA('Revisa la tarea y el horario antes de guardarla.',
            paso: PasoIA.agenda, detalle: q.contains('mañana') ? 'mañana' : '');
      }
      if (tiene('entrega')) {
        return const RespuestaIA(
            'Abre la entrega para confirmar comprador y litros. Todavía no se ha guardado.',
            paso: PasoIA.entrega);
      }
      final cifras =
          RegExp(r'[-+]?\d+(?:[.,]\d+)*').allMatches(entrada).toList();
      final valor = cifras.length == 1
          ? double.tryParse(cifras.single.group(0)!.replaceAll(',', '.'))
          : null;
      if (valor == null ||
          !valor.isFinite ||
          valor <= 0 ||
          valor > 1000000 ||
          tiene(r'\d+[.,]\d{3,}|menos |negativo|no registrar|no anotar')) {
        return const RespuestaIA(
            'Indica una sola cantidad positiva, con hasta dos decimales, y su unidad.');
      }
      if (tiene(r'\bgasto\b') && !tiene('litro')) {
        final item = RegExp(r'\ben (.+)')
                .firstMatch(q)
                ?.group(1)
                ?.replaceAll(RegExp(r'\.$'), '') ??
            '';
        return RespuestaIA(
            'Gasto de ${moneda(valor)}${item.isEmpty ? '' : ' en $item'}. Revisa el concepto y la categoría. Aún sin guardar.',
            paso: PasoIA.gasto,
            cantidad: valor,
            detalle: item);
      }
      if (tiene(r'\b(litros?|leche|ordeño|l)\b') &&
          !tiene('gasto|pago|boliviano')) {
        return RespuestaIA(
            'Ordeño de ${litros(valor)}. Confirma fecha y turno en el formulario. Aún sin guardar.',
            paso: PasoIA.ordeno,
            cantidad: valor);
      }
      return const RespuestaIA(
          'Indica si quieres anotar un ordeño, una entrega o un gasto.');
    }
    if (tiene('clima|lluvia|pronostico|tiempo')) {
      if (clima == null) {
        return const RespuestaIA(
            'No hay una lectura local disponible. Puedes elegir un lugar.',
            paso: PasoIA.clima);
      }
      final edad = r.ahora.difference(clima.actualizadoUtc).inMinutes;
      return RespuestaIA(
          '${clima.municipio} · Open-Meteo · ${DateFormat('dd/MM HH:mm').format(clima.actualizadoUtc.toLocal())}. ${edad >= 360 || edad < 0 ? 'Consulta vencida. Actualiza el pronóstico.' : 'Lectura de ${clima.temperaturaC} °C. Probabilidad de lluvia ${clima.probabilidadLluvia} %.'}',
          paso: PasoIA.clima);
    }
    if (tiene('ultimo ordeño|ultima vez que ordeñe')) {
      if (r.ordenos.isEmpty) return falta;
      final o = r.ordenos.first;
      return RespuestaIA(
          'Último ordeño · ${DateFormat('dd/MM/yyyy HH:mm').format(o.fechaUtc.toLocal())} · ${litros(o.litros)}.');
    }
    if (tiene(r'\b(cuesta|costo|coste)\b.*litro')) {
      return r.costoLitro == null
          ? falta
          : RespuestaIA(
              'Este mes, ${moneda(r.costoLitro!)} por litro según los gastos registrados. Es una estimación.');
    }
    if (tiene(r'\b(produje|produccion|ordeñe|produci|produjimos)\b')) {
      final ayer = q.contains('ayer'),
          semana = q.contains('semana'),
          mes = q.contains('mes');
      final inicio = ayer
          ? r.hoy.subtract(const Duration(days: 1))
          : semana
              ? r.semana
              : mes
                  ? r.mes
                  : r.hoy;
      final n = r.producido(inicio, ayer ? r.hoy : null);
      return n <= 0
          ? falta
          : RespuestaIA(
              '${ayer ? 'Ayer' : semana ? 'Desde el lunes' : mes ? 'Este mes' : 'Hoy'} registraste ${litros(n)} de producción.');
    }
    if (tiene('comprobante|recibo')) {
      if (r.pagos.isEmpty) return falta;
      final p = r.pagos.first;
      return RespuestaIA(
          'Último cobro · ${p.referenciaComprobante} · ${moneda(p.montoBs)} · ${DateFormat('dd/MM/yyyy').format(p.fechaPagoUtc.toLocal())}.',
          paso: PasoIA.cobros);
    }
    if (tiene('me deben|deuda|saldo|por cobrar')) {
      return r.liquidaciones.isEmpty
          ? falta
          : RespuestaIA(
              'Por cobrar en liquidaciones de leche · ${moneda(r.saldo / 100)}.',
              paso: PasoIA.cobros);
    }
    if (tiene('mostra.*cobros|ver.*cobros')) {
      return const RespuestaIA('Revisa tus liquidaciones y sus comprobantes.',
          paso: PasoIA.cobros);
    }
    if (tiene('pagaron|recibi de pago|cobrado|cobre')) {
      return r.pagos.isEmpty
          ? falta
          : RespuestaIA(
              'Cobraste ${moneda(r.pagado / 100)} en ${r.pagos.length} pagos de leche.',
              paso: PasoIA.cobros);
    }
    if (tiene('rechazar|rechazad|rechazo')) {
      return r.entregas.isEmpty
          ? falta
          : RespuestaIA(
              'Rechazo registrado · ${litros(r.rechazados)} en el historial de recepciones.');
    }
    if (tiene('entregue|litros entregados|aceptaron')) {
      return r.entregas.isEmpty && r.pendientes.isEmpty
          ? falta
          : RespuestaIA(
              'Recibidos ${litros(r.recibidos)} · Aceptados ${litros(r.aceptados)} · Rechazados ${litros(r.rechazados)}. Por confirmar ${litros(r.porConfirmar)}.');
    }
    if (tiene('gaste|gastos del mes')) {
      return !r.gastos.any((g) => !g.fechaUtc.isBefore(r.mes))
          ? falta
          : RespuestaIA(
              'Gastos de este mes · ${moneda(r.gastoDesde(r.mes) / 100)}.');
    }
    if (tiene('actividades|tareas pendientes')) {
      return RespuestaIA(
          tareas.isEmpty
              ? 'No hay actividades pendientes en la agenda.'
              : 'Pendientes · ${tareas.take(8).join(' · ')}',
          paso: PasoIA.agenda);
    }
    if (tiene('animal|vaca|arete|ganado registrado')) {
      final id = RegExp(r'(?:numero|arete|vaca) ([a-z0-9]+)$')
          .firstMatch(q.replaceAll('.', ''))
          ?.group(1);
      final lista = r.animales
          .where(
              (a) => id == null || a.codigoIdentificacion.toLowerCase() == id)
          .toList();
      return RespuestaIA(
          lista.isEmpty
              ? 'No encontré animales con esos datos en tu finca.'
              : '${lista.length} en tu finca · ${lista.take(10).map((a) => '${a.nombre} (${a.codigoIdentificacion})').join(', ')}',
          paso: PasoIA.animal,
          detalle: id ?? '');
    }
    return const RespuestaIA('Consulta una ficha de la biblioteca local.',
        paso: PasoIA.biblioteca);
  }
}

typedef Escenario = ({
  double ingresos,
  double costo,
  double resultado,
  int? equilibrio
});
Escenario simular(
    {required double precio,
    required double cantidad,
    required double variable,
    required double fijo}) {
  if ([precio, cantidad, variable, fijo]
      .any((n) => !n.isFinite || n < 0 || n > 1e9)) {
    throw const FormatException('Usa valores positivos o cero.');
  }
  final ingresos = precio * cantidad, costo = fijo + variable * cantidad;
  return (
    ingresos: ingresos,
    costo: costo,
    resultado: ingresos - costo,
    equilibrio: precio <= variable
        ? null
        : math.max(0, (fijo / (precio - variable)).ceil())
  );
}
