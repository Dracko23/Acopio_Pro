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
    ('ü', 'u'),
  ]) {
    v = v.replaceAll(r.$1, r.$2);
  }
  // Tolerancia básica a errores ortográficos frecuentes en teclado móvil
  v = v
      .replaceAll(RegExp(r'\bproduge\b'), 'produje')
      .replaceAll(RegExp(r'\bdeven\b'), 'deben')
      .replaceAll(RegExp(r'\bbacas\b'), 'vacas')
      .replaceAll(RegExp(r'\bbaca\b'), 'vaca')
      .replaceAll(RegExp(r'\brechas(o|aron|ado|ada|os|as)\b'), 'rechazo')
      .replaceAll(RegExp(r'\bcomprobnte\b'), 'comprobante')
      .replaceAll(RegExp(r'\borden[eé]\b'), 'ordeñe')
      .replaceAll(RegExp(r'\bltrs?\b'), 'litros')
      .replaceAll(RegExp(r'\bbs\.?\b'), 'bolivianos');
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

typedef MedicionAnimalResumen = ({String nombre, String arete, double litros});
typedef FilaDesglose = ({String etiqueta, String valor});
typedef AccionIA = ({String etiqueta, PasoIA paso, String detalle});

/// Vista de solo lectura filtrada por finca. Todas las colecciones de entrada
/// se restringen por id exacto, incluso para un administrador.
class ResumenFinca {
  ResumenFinca({
    required this.finca,
    required this.ahora,
    Iterable<RegistroOrdenoModel> produccion = const [],
    Iterable<EntregaConCalidad> recepciones = const [],
    Iterable<DeclaracionEntregaModel> declaraciones = const [],
    Iterable<LiquidacionEntregaModel> cuentas = const [],
    Iterable<GastoGanaderoModel> costos = const [],
    Iterable<AnimalHatoModel> hato = const [],
    this.medicionesPorAnimal = const [],
    this.avisosPendientes = 0,
  })  : ordenos = produccion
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
            .toList()
          ..sort((a, b) => b.fechaHoraEntrega.compareTo(a.fechaHoraEntrega)),
        pendientes = declaraciones
            .where((e) =>
                finca.isNotEmpty && e.productorId == finca && e.pendiente)
            .toList(),
        liquidaciones = cuentas
            .where(
                (e) => finca.isNotEmpty && e.productorId == finca && !e.esDemo)
            .toList()
          ..sort((a, b) => b.fechaEntregaUtc.compareTo(a.fechaEntregaUtc)),
        gastos = costos
            .where((e) =>
                finca.isNotEmpty &&
                e.productorId == finca &&
                !e.esDemo &&
                !e.fechaUtc.isAfter(ahora))
            .toList()
          ..sort((a, b) => b.fechaUtc.compareTo(a.fechaUtc)),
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
  final List<MedicionAnimalResumen> medicionesPorAnimal;
  final int avisosPendientes;

  DateTime get hoy => diaLocal(ahora);
  DateTime get semana => hoy.subtract(Duration(days: hoy.weekday - 1));
  DateTime get mes => DateTime(hoy.year, hoy.month);

  List<LiquidacionEntregaModel> get confirmadas =>
      liquidaciones.where((e) => e.esConfirmada).toList();

  List<LiquidacionEntregaModel> get sinLiquidar => liquidaciones
      .where((e) => e.estado == EstadoLiquidacion.pendienteLiquidacion)
      .toList();

  double producido(DateTime inicio, [DateTime? fin]) => sumar(
      ordenos.where((o) =>
          !o.fechaUtc.isBefore(inicio) &&
          (fin == null || o.fechaUtc.isBefore(fin))),
      (o) => o.litros);

  int gastoDesde(DateTime inicio) => gastos
      .where((e) => !e.fechaUtc.isBefore(inicio))
      .fold<int>(0, (n, e) => n + centavos(e.montoBs));

  int get saldo =>
      confirmadas.fold<int>(0, (n, e) => n + e.saldoPendienteCentavos);

  List<MovimientoPagoModel> get pagos => confirmadas
      .expand((e) =>
          e.movimientos.where((p) => !p.esDemo && p.liquidacionId == e.id))
      .toList()
    ..sort((a, b) => b.fechaPagoUtc.compareTo(a.fechaPagoUtc));

  int get pagado => pagos.fold<int>(0, (n, p) => n + centavos(p.montoBs));

  int pagadoDesde(DateTime inicio) => pagos
      .where((p) => !p.fechaPagoUtc.isBefore(inicio))
      .fold<int>(0, (n, p) => n + centavos(p.montoBs));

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
  mapa,
  biblioteca,
  avisos,
  comprobante,
  actividad,
}

class RespuestaIA {
  const RespuestaIA(
    this.texto, {
    this.paso,
    this.cantidad,
    this.detalle = '',
    this.desglose = const [],
    this.acciones = const [],
    this.temaContexto = '',
  });

  final String texto, detalle, temaContexto;
  final PasoIA? paso;
  final double? cantidad;
  final List<FilaDesglose> desglose;
  final List<AccionIA> acciones;
}

class LactoIA {
  static const insuficiente =
      'Todavía no tienes registros suficientes para calcularlo.';
  static const preguntas = [
    '¿Cuánto me deben?',
    '¿Cuánto produje hoy?',
    'Registrar ordeño',
    'Consultar entregas',
    'Ver mis gastos',
    'Consultar el clima',
  ];

  static RespuestaIA interpretar(
    String entrada,
    ResumenFinca r, {
    List<String> tareas = const [],
    ClimaAgroModel? clima,
    String contextoAnterior = '',
    int ventasMesCent = 0,
    List<String> manana = const [],
    List<String> personal = const [],
    List<String> insumos = const [],
  }) {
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

    if (tiene(r'^(como|donde).*(primer ordeño|anoto leche|registr.*ordeño)')) {
      return const RespuestaIA(
          'En Hoy, pulsa Anotar ordeño, escribe los litros y revisa el turno. El precio no es obligatorio.',
          paso: PasoIA.ordeno);
    }
    if (tiene(r'^(como|donde).*entrega')) {
      return const RespuestaIA(
          'En Registrar entrega de leche, elige el ordeño, anota los litros y confirma. El centro registra la recepción por separado.',
          paso: PasoIA.entrega);
    }
    // 20. Qué información hay guardada sin internet (antes de la regla genérica offline)
    if (tiene(
        r'informacion.*(guardada|sin internet|offline)|que tengo guardado')) {
      return RespuestaIA(
        'Tienes guardado en este teléfono: ${r.ordenos.length} ordeño(s), ${r.entregas.length} recepción(es), ${r.pendientes.length} entrega(s) por confirmar, ${r.liquidaciones.length} liquidación(es), ${r.gastos.length} gasto(s), ${r.animales.length} animal(es) y 18 fichas de biblioteca offline.',
      );
    }
    if (tiene(r'sin internet|sin señal|sin conexion|offline')) {
      return const RespuestaIA(
          'Tus registros se guardan en el teléfono. Con una cuenta vinculada, al volver la señal abre la app para reintentar los envíos.',
          paso: PasoIA.actividad);
    }
    if (tiene(r'^(gaste|me pagaron|cobre) [-+]?\d')) {
      final dato = RegExp(
              r'^(gaste|me pagaron|cobre) (\d+(?:[.,]\d{1,2})?)(?: bolivianos)?(?: en ([a-zñ ]+))?\.?$')
          .firstMatch(q);
      final n = double.tryParse(dato?.group(2)?.replaceAll(',', '.') ?? '');
      if (n == null || n <= 0 || n > 1000000 || entrada.contains('-')) {
        return const RespuestaIA(
            'Revisa la cantidad. Escribe un solo importe positivo en bolivianos.');
      }
      if (dato!.group(1) == 'gaste') {
        return RespuestaIA(
            'Gasto de ${moneda(n)}. Confirma el concepto antes de guardar.',
            paso: PasoIA.gasto,
            cantidad: n,
            detalle: dato.group(3) ?? '');
      }
      return RespuestaIA(
          'Pago de ${moneda(n)}. Elige la liquidación correcta y revisa el saldo. Aún sin guardar.',
          paso: PasoIA.cobros,
          cantidad: n);
    }
    if (tiene(r'cuanto vendi|ventas del mes')) {
      final cuentas = r.confirmadas.where((l) =>
          !l.fechaEntregaUtc.isBefore(r.mes) &&
          !l.fechaEntregaUtc.isAfter(r.ahora));
      final total = cuentas.fold<int>(
          ventasMesCent, (s, l) => s + l.totalEsperadoCentavos);
      return total == 0
          ? falta
          : RespuestaIA(
              'Ventas de este mes · ${moneda(total / 100)}. Incluye liquidaciones confirmadas y otras ventas registradas.',
              paso: PasoIA.actividad);
    }
    if (tiene('quien.*debe')) {
      final x = <String, int>{};
      for (final l
          in r.confirmadas.where((l) => l.saldoPendienteCentavos > 0)) {
        x[l.compradorNombre] =
            (x[l.compradorNombre] ?? 0) + l.saldoPendienteCentavos;
      }
      return RespuestaIA(
          x.isEmpty
              ? 'No hay liquidaciones confirmadas con saldo.'
              : x.entries
                  .map((e) => '${e.key} · ${moneda(e.value / 100)}')
                  .join('\n'),
          paso: PasoIA.cobros);
    }
    if (tiene('trabajador|jornal')) {
      return RespuestaIA(personal.isEmpty
          ? 'Sin jornales pendientes registrados.'
          : personal.join('\n'));
    }
    if (tiene('insumo|existencias|por terminarse')) {
      return RespuestaIA(insumos.isEmpty
          ? 'Sin insumos registrados por debajo del mínimo.'
          : insumos.join('\n'));
    }
    if (tiene('disponible|litros libres')) {
      return r.ordenos.isEmpty
          ? falta
          : RespuestaIA(
              'Leche disponible · ${litros(sumar(r.ordenos, (o) => o.libres))}.',
              paso: PasoIA.actividad);
    }
    if (tiene(r'pendiente.*mañana|mañana.*pendiente')) {
      return RespuestaIA(
          manana.isEmpty
              ? 'No hay tareas registradas para mañana.'
              : manana.join(' · '),
          paso: PasoIA.agenda);
    }
    if (tiene(
            r'\b(no (anotes|anotar|registrar|registres|agregar)|menos|negativo)\b') ||
        RegExp(r'[-−]\s*\d').hasMatch(entrada)) {
      return const RespuestaIA(
          'Revisa la solicitud. No se modificó ningún registro.');
    }
    // Atajos de botones rápidos exactos
    if (q == 'registrar ordeño' || q == 'registrar ordeno') {
      return const RespuestaIA(
          'Abre el formulario de ordeño para indicar fecha, turno y litros. Aún sin guardar.',
          paso: PasoIA.ordeno);
    }
    if (q == 'consultar entregas') {
      return r.entregas.isEmpty && r.pendientes.isEmpty
          ? const RespuestaIA(
              'Aún no tienes entregas registradas ni pendientes en tu finca.',
              paso: PasoIA.entrega)
          : RespuestaIA(
              'Recibidos ${litros(r.recibidos)} · Aceptados ${litros(r.aceptados)} · Rechazados ${litros(r.rechazados)}. Por confirmar ${litros(r.porConfirmar)}.',
              paso: PasoIA.actividad,
              temaContexto: 'entregas',
            );
    }
    if (q == 'ver mis gastos') {
      return !r.gastos.any((g) => !g.fechaUtc.isBefore(r.mes))
          ? const RespuestaIA(
              'Todavía no registraste gastos este mes en tu finca.',
              paso: PasoIA.gasto)
          : RespuestaIA(
              'Gastos de este mes · ${moneda(r.gastoDesde(r.mes) / 100)}.',
              paso: PasoIA.gasto,
              temaContexto: 'gastos',
            );
    }

    // 25-27. Guías de uso rápidas (antes de captura de escritura)
    if (tiene(r'como (registro|anoto|cargo) (un )?ordeño')) {
      return const RespuestaIA(
        'Para registrar un ordeño: toca «Anotar ordeño» en Inicio o «Registrar», verifica fecha y turno, escribe los litros y guarda. Funciona sin internet.',
        paso: PasoIA.ordeno,
      );
    }
    if (tiene(r'como (registro|declaro|anoto) (una )?entrega')) {
      return const RespuestaIA(
        'Para registrar una entrega: toca «Registrar entrega de leche», elige el ordeño de origen, indica comprador y litros. No genera deuda hasta que el centro la acepte y liquide.',
        paso: PasoIA.entrega,
      );
    }
    if (tiene(r'como (consulto|veo|reviso) mis pagos')) {
      return const RespuestaIA(
        'Ve a Negocio → Dinero → Cobros (o pulsa «Cobros» en Inicio). Ahí verás tus liquidaciones confirmadas, pagos parciales y saldo exacto en Bs.',
        paso: PasoIA.cobros,
      );
    }

    // Ayuda directa de QR de ganado y etiquetas PDF (sin inventar registros)
    if (tiene(r'\b(qr|codigo qr|etiqueta|escanear|escaneo)\b')) {
      final total = r.animales.length;
      final resumen = total == 0
          ? 'Todavía no registraste animales en esta finca.'
          : 'Tienes $total animal(es) registrado(s) en esta finca listos para generar su QR.';
      return RespuestaIA(
        '$resumen En Ganado puedes abrir la ficha de cada vaca para ver su código QR (lr7/a/…) y exportar su etiqueta o planilla en PDF. Usa el botón Escanear para leer el QR sin internet y abrir su ficha al instante.',
        paso: PasoIA.animal,
      );
    }

    // Ayuda directa de Mapa, GPS y búsqueda de ubicación
    if (tiene(r'\b(mapa|ubicacion|gps|google maps|coordenada|donde estoy)\b')) {
      return const RespuestaIA(
        'En el Mapa de campo puedes ver tu ubicación automática en azul (si tienes el permiso activo), buscar comunidades o direcciones de Tarija con sugerencias, cambiar entre Calles, Satélite y Sin señal (límites de GeoBolivia), guardar tu finca y abrir la ruta en Google Maps.',
        paso: PasoIA.mapa,
      );
    }

    // Acciones de registro mediante conversación (SIEMPRE requieren confirmación humana)
    if (tiene(
        r'\b(registrar|registra|anotar|anota|agregar|agrega|quiero guardar|quiero declarar|hoy ordeñe|ordeñe \d)\b')) {
      if (tiene('recordatorio|actividad|tarea')) {
        return RespuestaIA('Revisa la tarea y el horario antes de guardarla.',
            paso: PasoIA.agenda, detalle: q.contains('mañana') ? 'mañana' : '');
      }
      if (tiene('animal|vaca|arete|terner|toro')) {
        return const RespuestaIA(
            'Abre el registro de ganado para confirmar nombre, arete y raza. Todavía no se ha guardado.',
            paso: PasoIA.animal);
      }
      final cifras =
          RegExp(r'[-+]?\d+(?:[.,]\d+)*').allMatches(entrada).toList();
      final valor = cifras.length == 1
          ? double.tryParse(cifras.single.group(0)!.replaceAll(',', '.'))
          : null;
      if (tiene('entrega')) {
        if (cifras.isNotEmpty &&
            (valor == null || !valor.isFinite || valor <= 0)) {
          return const RespuestaIA(
              'Indica una cantidad positiva de litros para declarar tu entrega.');
        }
        return RespuestaIA(
            valor == null
                ? 'Abre la entrega para confirmar comprador y litros. Todavía no se ha guardado.'
                : 'Entrega de ${litros(valor)}. Confirma comprador y ordeño de origen en el formulario. Todavía no se ha guardado.',
            paso: PasoIA.entrega,
            cantidad: valor);
      }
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
        final turnoTxt = q.contains('tarde')
            ? 'tarde'
            : (q.contains('mañana') ? 'mañana' : '');
        return RespuestaIA(
            'Ordeño de ${litros(valor)}${turnoTxt.isEmpty ? '' : ' ($turnoTxt)'}. Confirma fecha y turno en el formulario. Aún sin guardar.',
            paso: PasoIA.ordeno,
            cantidad: valor,
            detalle: turnoTxt);
      }
      return const RespuestaIA(
          'Indica si quieres anotar un ordeño, una entrega o un gasto.');
    }

    // 19. Clima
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

    // Último ordeño
    if (tiene('ultimo ordeño|ultima vez que ordeñe')) {
      if (r.ordenos.isEmpty) return falta;
      final o = r.ordenos.first;
      return RespuestaIA(
          'Último ordeño · ${DateFormat('dd/MM/yyyy HH:mm').format(o.fechaUtc.toLocal())} · ${litros(o.litros)}.');
    }

    // 21. Costo por litro
    if (tiene(r'\b(cuesta|costo|coste)\b.*litro')) {
      return r.costoLitro == null
          ? const RespuestaIA(
              'Todavía no tienes costos suficientes registrados para calcular el costo por litro.')
          : RespuestaIA(
              'Este mes, ${moneda(r.costoLitro!)} por litro según los gastos registrados. Es una estimación.');
    }

    // 22. Producción promedio
    if (tiene(r'promedio')) {
      if (r.ordenos.isEmpty) return falta;
      final diasUnicos =
          r.ordenos.map((o) => diaLocal(o.fechaUtc)).toSet().length;
      final total = sumar(r.ordenos, (o) => o.litros);
      final prom = total / diasUnicos;
      return RespuestaIA(
          'Tu producción promedio es ${litros(prom)} por día registrado (${litros(total)} en $diasUnicos día(s)).');
    }

    // 23. Qué animal produjo más
    if (tiene(r'(animal|vaca).*((mas|mayor).*produ|produ.*(mas|mayor))')) {
      if (r.medicionesPorAnimal.isEmpty) {
        return const RespuestaIA(
            'Todavía no tienes mediciones individuales por animal registradas para comparar.');
      }
      final top =
          r.medicionesPorAnimal.reduce((a, b) => a.litros >= b.litros ? a : b);
      return RespuestaIA(
        'Mayor producción individual registrada: ${top.nombre} (${top.arete}) con ${litros(top.litros)}.',
        paso: PasoIA.animal,
      );
    }

    // 04-07 + contexto conversacional ("¿y ayer?", "¿y este mes?")
    final esSeguimientoProd = contextoAnterior == 'produccion' &&
        tiene(r'^(y )?(ayer|hoy|esta semana|este mes)\??$');
    if (tiene(r'\b(produje|produccion|ordeñe|produci|produjimos)\b') ||
        esSeguimientoProd) {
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
              '${ayer ? 'Ayer' : semana ? 'Desde el lunes' : mes ? 'Este mes' : 'Hoy'} registraste ${litros(n)} de producción.',
              temaContexto: 'produccion',
            );
    }

    // 18. Último comprobante / recibos
    if (tiene('comprobante|recibo')) {
      if (r.pagos.isNotEmpty) {
        final p = r.pagos.first;
        return RespuestaIA(
            'Último cobro · ${p.referenciaComprobante} · ${moneda(p.montoBs)} · ${DateFormat('dd/MM/yyyy').format(p.fechaPagoUtc.toLocal())}.',
            paso: PasoIA.cobros,
            acciones: const [
              (
                etiqueta: 'Consultar movimientos',
                paso: PasoIA.cobros,
                detalle: ''
              ),
            ]);
      }
      if (r.confirmadas.isNotEmpty &&
          r.confirmadas.first.comprobanteLocal.isNotEmpty) {
        final l = r.confirmadas.first;
        return RespuestaIA(
            'Tu última liquidación tiene el comprobante ${l.comprobanteLocal} (${moneda(l.totalEsperadoBs)}, aún sin pago registrado).',
            paso: PasoIA.cobros,
            acciones: const [
              (etiqueta: 'Ver detalle', paso: PasoIA.cobros, detalle: ''),
            ]);
      }
      return falta;
    }

    // 17. Cuándo recibí mi último pago
    if (tiene(r'cuando.*ultimo pago|fecha.*ultimo pago|ultimo pago')) {
      if (r.pagos.isEmpty) {
        return const RespuestaIA('Todavía no registras pagos recibidos.');
      }
      final p = r.pagos.first;
      return RespuestaIA(
        'Tu último pago fue el ${DateFormat('dd/MM/yyyy').format(p.fechaPagoUtc.toLocal())}: ${moneda(p.montoBs)} (${p.metodoPago}, recibo ${p.referenciaComprobante}).',
        paso: PasoIA.cobros,
      );
    }

    // 01 & 03. ¿Cuánto me deben? / ¿Cuál es mi saldo? (fuente única con desglose)
    if (tiene('me deben|deuda|saldo|por cobrar')) {
      if (r.liquidaciones.isEmpty) return falta;
      if (r.confirmadas.isEmpty && r.sinLiquidar.isNotEmpty) {
        final est =
            r.sinLiquidar.fold<int>(0, (n, e) => n + e.totalEsperadoCentavos) /
                100.0;
        return RespuestaIA(
          'Aún no tienes deudas confirmadas. Tienes ${r.sinLiquidar.length} entrega(s) pendiente(s) de liquidación (estimación por confirmar: ${moneda(est)}).',
          paso: PasoIA.cobros,
          acciones: const [
            (etiqueta: 'Ver detalle', paso: PasoIA.cobros, detalle: ''),
          ],
        );
      }
      final saldoBs = r.saldo / 100.0;
      if (r.saldo == 0) {
        return const RespuestaIA(
          'No tienes cobros pendientes para este período.',
          paso: PasoIA.cobros,
          acciones: [
            (
              etiqueta: 'Consultar movimientos',
              paso: PasoIA.cobros,
              detalle: ''
            ),
          ],
        );
      }
      final pendientes =
          r.confirmadas.where((l) => l.saldoPendienteCentavos > 0).toList();
      final desglose = <FilaDesglose>[];
      if (pendientes.length == 1) {
        final l = pendientes.first;
        desglose.addAll([
          (etiqueta: 'Comprador', valor: l.compradorNombre),
          (etiqueta: 'Leche aceptada', valor: litros(l.litros)),
          (etiqueta: 'Precio por litro', valor: moneda(l.precioPactadoBs)),
          (etiqueta: 'Total liquidado', valor: moneda(l.totalEsperadoBs)),
          (etiqueta: 'Pagos registrados', valor: moneda(l.totalPagadoBs)),
          (etiqueta: 'Saldo pendiente', valor: moneda(l.saldoPendienteBs)),
        ]);
      } else {
        for (final l in pendientes.take(5)) {
          desglose.add((
            etiqueta: '${l.compradorNombre} (${litros(l.litros)})',
            valor: moneda(l.saldoPendienteBs),
          ));
        }
        final totalLiq =
            pendientes.fold<int>(0, (n, l) => n + l.totalEsperadoCentavos) /
                100.0;
        final totalPag =
            pendientes.fold<int>(0, (n, l) => n + l.totalPagadoCentavos) /
                100.0;
        desglose.addAll([
          (etiqueta: 'Total liquidado', valor: moneda(totalLiq)),
          (etiqueta: 'Pagos registrados', valor: moneda(totalPag)),
          (etiqueta: 'Saldo pendiente', valor: moneda(saldoBs)),
        ]);
      }
      final tieneComp =
          pendientes.any((l) => l.comprobanteLocal.trim().isNotEmpty);
      return RespuestaIA(
        'Tienes ${moneda(saldoBs)} pendientes de cobro.',
        paso: PasoIA.cobros,
        desglose: desglose,
        acciones: [
          (etiqueta: 'Ver detalle', paso: PasoIA.cobros, detalle: ''),
          if (tieneComp)
            (
              etiqueta: 'Ver comprobante',
              paso: PasoIA.comprobante,
              detalle: pendientes.first.entregaId
            ),
          (etiqueta: 'Consultar movimientos', paso: PasoIA.cobros, detalle: ''),
        ],
      );
    }

    // 29. ¿Cuánto dinero ingresó este mes?
    if (tiene(r'dinero ingreso|ingresos? (de )?este mes|ingrese este mes')) {
      final mesPagos = r.pagadoDesde(r.mes);
      return mesPagos <= 0
          ? const RespuestaIA('Todavía no registras cobros recibidos este mes.')
          : RespuestaIA(
              'Este mes ingresaron ${moneda(mesPagos / 100)} en cobros registrados de leche.',
              paso: PasoIA.cobros,
            );
    }

    if (tiene('mostra.*cobros|ver.*cobros')) {
      return const RespuestaIA('Revisa tus liquidaciones y sus comprobantes.',
          paso: PasoIA.cobros);
    }

    // 02. ¿Cuánto me pagaron?
    if (tiene('pagaron|recibi de pago|cobrado|cobre')) {
      return r.pagos.isEmpty
          ? falta
          : RespuestaIA(
              'Cobraste ${moneda(r.pagado / 100)} en ${r.pagos.length} pagos de leche.',
              paso: PasoIA.cobros);
    }

    // 09. ¿Cuánto me rechazaron?
    if (tiene('rechazar|rechazad|rechazo')) {
      return r.entregas.isEmpty
          ? falta
          : RespuestaIA(
              'Rechazo registrado · ${litros(r.rechazados)} en el historial de recepciones.');
    }

    // 10. ¿Cuánto me aceptaron?
    if (tiene(r'aceptaron|aceptada|aceptados')) {
      return r.entregas.isEmpty
          ? falta
          : RespuestaIA(
              'Leche aceptada registrada · ${litros(r.aceptados)} (rechazados ${litros(r.rechazados)}).');
    }

    // 11. ¿Cuál fue mi última entrega?
    if (tiene(r'ultima entrega')) {
      if (r.entregas.isEmpty && r.pendientes.isEmpty) return falta;
      if (r.entregas.isNotEmpty) {
        final e = r.entregas.first;
        return RespuestaIA(
          'Última entrega recibida (${DateFormat('dd/MM/yyyy').format(e.fechaHoraEntrega.toLocal())}): ${litros(e.cantidadLitros)} · ${litros(e.litrosAceptados)} aceptados · ${litros(e.rechazoTotal)} rechazados · lote ${e.codigoLoteTrazabilidad}.',
          paso: PasoIA.actividad,
        );
      }
      final d = r.pendientes.first;
      return RespuestaIA(
        'Última entrega declarada (sin confirmar): ${litros(d.litros)} el ${DateFormat('dd/MM/yyyy').format(d.fechaHoraUtc.toLocal())}.',
        paso: PasoIA.actividad,
      );
    }

    // 24. ¿Qué entrega sigue pendiente?
    if (tiene(r'entrega.*pendiente|sigue pendiente')) {
      if (r.pendientes.isEmpty) {
        return const RespuestaIA(
            'No tienes entregas declaradas pendientes de recepción.');
      }
      final d = r.pendientes.first;
      return RespuestaIA(
        'Tienes ${r.pendientes.length} entrega(s) por confirmar (${litros(r.porConfirmar)} en total). La más reciente: ${litros(d.litros)} del ${DateFormat('dd/MM/yyyy').format(d.fechaHoraUtc.toLocal())}.',
        paso: PasoIA.actividad,
      );
    }

    // 08. ¿Cuánto entregué?
    if (tiene('entregue|litros entregados')) {
      return r.entregas.isEmpty && r.pendientes.isEmpty
          ? falta
          : RespuestaIA(
              'Recibidos ${litros(r.recibidos)} · Aceptados ${litros(r.aceptados)} · Rechazados ${litros(r.rechazados)}. Por confirmar ${litros(r.porConfirmar)}.');
    }

    // 30. ¿Cuál fue mi último gasto?
    if (tiene(r'ultimo gasto')) {
      if (r.gastos.isEmpty) return falta;
      final g = r.gastos.first;
      return RespuestaIA(
        'Último gasto · ${DateFormat('dd/MM/yyyy').format(g.fechaUtc.toLocal())} · ${moneda(g.montoBs)} · ${g.descripcion} (${g.categoria.etiqueta}).',
        paso: PasoIA.gasto,
      );
    }

    // 15. ¿Cuánto gasté en alimentación / forraje?
    if (tiene(r'gast.*(aliment|forraj|alfalfa|balancead|sal|suplement)')) {
      final alim = r.gastos.where((g) {
        final d = normalizar('${g.categoria.etiqueta} ${g.descripcion}');
        return g.categoria == CategoriaGastoGanadero.forraje ||
            d.contains('aliment') ||
            d.contains('forraj') ||
            d.contains('alfalfa') ||
            d.contains('balancead') ||
            d.contains('sal');
      });
      if (alim.isEmpty) {
        return const RespuestaIA(
            'Todavía no registraste gastos de alimentación o forraje.');
      }
      final tot = alim.fold<int>(0, (n, g) => n + centavos(g.montoBs)) / 100.0;
      return RespuestaIA(
        'Gastos en alimentación/forraje · ${moneda(tot)} en ${alim.length} registro(s).',
        paso: PasoIA.gasto,
      );
    }

    // 14. ¿Cuánto gasté?
    if (tiene('gaste|gastos del mes|cuanto gaste')) {
      return !r.gastos.any((g) => !g.fechaUtc.isBefore(r.mes))
          ? falta
          : RespuestaIA(
              'Gastos de este mes · ${moneda(r.gastoDesde(r.mes) / 100)}.');
    }

    // 28. ¿Tengo avisos pendientes?
    if (tiene('avisos? pendientes?|notificaciones?|tengo avisos')) {
      return r.avisosPendientes > 0
          ? RespuestaIA(
              'Tienes ${r.avisosPendientes} aviso(s) pendiente(s) por revisar.',
              paso: PasoIA.avisos)
          : const RespuestaIA('No tienes avisos pendientes en este momento.',
              paso: PasoIA.avisos);
    }

    // 16. ¿Qué actividades tengo pendientes?
    if (tiene('actividades|tareas pendientes')) {
      return RespuestaIA(
          tareas.isEmpty
              ? 'No hay actividades pendientes en la agenda.'
              : 'Pendientes · ${tareas.take(8).join(' · ')}',
          paso: PasoIA.agenda);
    }

    // 12-13. Vacas / animales registrados
    if (tiene('cuantas vacas')) {
      if (r.animales.isEmpty) {
        return const RespuestaIA(
            'No tienes animales registrados todavía en tu finca.',
            paso: PasoIA.animal);
      }
      final ordeno = r.animales
          .where((a) => a.estadoProductivo == EstadoProductivoAnimal.enOrdeno)
          .length;
      return RespuestaIA(
        'Tienes ${r.animales.length} animal(es) registrado(s) en tu finca ($ordeno en ordeño).',
        paso: PasoIA.animal,
      );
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
