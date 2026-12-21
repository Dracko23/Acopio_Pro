import 'dart:math' as math;
import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/cuaderno_repository.dart';
import '../../data/services/captura_campo.dart';
import '../../domain/models/ganaderia_models.dart';
import '../../domain/usecases/lacto_ia.dart';

typedef _Lote = ({
  DateTime fecha,
  String producto,
  double cantidad,
  double leche
});
typedef _Detalles = ({List<_Lote> lotes, List<Medicion> medidas});

/// Los filtros se aplican dentro de la finca que autorizó la pantalla anterior.
class PanelV9 extends StatefulWidget {
  const PanelV9(this.r, {super.key});
  final ResumenFinca r;
  @override
  State<PanelV9> createState() => _PanelState();
}

class _PanelState extends State<PanelV9> {
  ResumenFinca get r => widget.r;
  late DateTime desde = r.semana, hasta = r.hoy;
  String animal = '', centro = '', comprador = '', producto = '';
  late Future<_Detalles> detalles = _leer();
  Future<_Detalles> _leer() async {
    final db = context.read<CapturaCampo?>()?.db;
    if (db == null || r.finca.isEmpty) {
      return (lotes: <_Lote>[], medidas: <Medicion>[]);
    }
    final medidas = r.animales.any((x) => x.id == animal)
        ? await CuadernoRepository(db).historial(animal)
        : <Medicion>[];
    final filas = await db.customSelect('''
    SELECT e.fecha_utc,e.producto,e.unidad,e.cantidad_obtenida,e.litros_leche_usados
    FROM elaboraciones_queseria e JOIN finca_lote f ON f.elaboracion_id=e.id
    WHERE f.productor_id=? AND e.es_demo=0 AND e.fecha_utc<=?
   ''', variables: [
      Variable.withString(r.finca),
      Variable.withInt(r.ahora.millisecondsSinceEpoch)
    ]).get();
    return (
      medidas: medidas,
      lotes: [
        for (final f in filas)
          (
            fecha:
                DateTime.fromMillisecondsSinceEpoch(f.read<int>('fecha_utc')),
            producto:
                "${f.read<String>('producto')} · ${f.read<String>('unidad')}",
            cantidad: f.read<double>('cantidad_obtenida'),
            leche: f.read<double>('litros_leche_usados')
          )
      ]
    );
  }

  String fecha(DateTime d) => '${d.day}/${d.month}/${d.year}';
  Future<void> elegir() async {
    final nuevo = await showDateRangePicker(
        context: context,
        firstDate: DateTime(1900),
        lastDate: r.hoy,
        initialDateRange: DateTimeRange(start: desde, end: hasta),
        helpText: 'Elige las fechas');
    if (mounted && nuevo != null) {
      setState(() {
        desde = nuevo.start;
        hasta = nuevo.end;
      });
    }
  }

  Widget filtro(String texto, String actual, Map<String, String> opciones,
      ValueChanged<String> aplicar) {
    if (opciones.isEmpty) return const SizedBox.shrink();
    return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: DropdownButtonFormField<String>(
            key: ValueKey((texto, actual)),
            value: actual,
            isExpanded: true,
            decoration: InputDecoration(
                labelText: texto, border: const OutlineInputBorder()),
            items: [
              const DropdownMenuItem(value: '', child: Text('Todos')),
              for (final e in opciones.entries)
                if (e.key.isNotEmpty)
                  DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value, overflow: TextOverflow.ellipsis))
            ],
            onChanged: (v) => setState(() => aplicar(v ?? ''))));
  }

  @override
  Widget build(BuildContext context) {
    final fin = hasta.add(const Duration(days: 1));
    bool enPeriodo(DateTime d) =>
        !d.isBefore(desde) && d.isBefore(fin) && !d.isAfter(r.ahora);
    final dias = fin.difference(desde).inDays;
    final total = r.producido(desde, fin),
        previo = r.producido(desde.subtract(Duration(days: dias)), desde);
    final serie = <DateTime, double>{};
    for (final o in r.ordenos.where((e) => enPeriodo(e.fechaUtc))) {
      serie.update(diaLocal(o.fechaUtc), (n) => n + o.litros,
          ifAbsent: () => o.litros);
    }
    final centros = {for (final e in r.entregas) e.id: e.centroAcopioNombre};
    final clientes = {
      for (final c in r.liquidaciones) c.entregaId: c.compradorId
    };
    bool admite(String id) =>
        (centro.isEmpty || centros[id] == centro) &&
        (comprador.isEmpty || clientes[id] == comprador);
    final entregas =
        r.entregas.where((e) => admite(e.id) && enPeriodo(e.fechaHoraEntrega));
    final recibida = sumar(entregas, (e) => e.cantidadLitros),
        rechazo = sumar(entregas, (e) => e.rechazoTotal);
    final aceptada =
        sumar(entregas.where((e) => e.esAceptada), (e) => e.litrosAceptados);
    final cuentas = r.liquidaciones.where((e) =>
        admite(e.entregaId) &&
        !e.fechaEntregaUtc.isAfter(r.ahora) &&
        e.fechaEntregaUtc.isBefore(fin));
    final liquidadas = cuentas
        .where((e) => enPeriodo(e.fechaEntregaUtc) && _liquidada(e.estado));
    final vendidos = sumar(liquidadas, (e) => e.litros);
    final precio = vendidos > 0
        ? sumar(liquidadas, (e) => e.litros * e.precioPactadoBs) / vendidos
        : null;
    final ingresos =
        liquidadas.fold<int>(0, (n, e) => n + centavos(e.totalEsperadoBs));
    int cobro = 0, pendiente = 0;
    final vistos = <String>{};
    for (final c in cuentas) {
      int pagado = 0;
      for (final p in c.movimientos) {
        if (p.esDemo ||
            p.liquidacionId != c.id ||
            p.fechaPagoUtc.isAfter(r.ahora) ||
            !p.fechaPagoUtc.isBefore(fin) ||
            !vistos.add(p.id)) {
          continue;
        }
        pagado += centavos(p.montoBs);
        if (enPeriodo(p.fechaPagoUtc)) cobro += centavos(p.montoBs);
      }
      if (_liquidada(c.estado)) {
        pendiente += math.max(0, centavos(c.totalEsperadoBs) - pagado);
      }
    }
    final gastos = r.gastos.where((e) => enPeriodo(e.fechaUtc));
    final costo = gastos.fold<int>(0, (n, e) => n + centavos(e.montoBs)) / 100;
    final porLitro = total <= 0 || gastos.isEmpty ? null : costo / total;
    final filtros = centro.isNotEmpty || comprador.isNotEmpty;
    return Scaffold(
        appBar: AppBar(title: const Text('Mis resultados')),
        body: SafeArea(
            child: ListView(padding: const EdgeInsets.all(16), children: [
          Text('Solo tu finca activa · Para cambiarla, vuelve a Mi finca.',
              style: Theme.of(context).textTheme.bodyMedium),
          Wrap(spacing: 8, children: [
            for (final op in [
              ('Hoy', r.hoy),
              ('Semana', r.semana),
              ('Mes', r.mes)
            ])
              ChoiceChip(
                  label: Text(op.$1),
                  selected: desde == op.$2 && hasta == r.hoy,
                  onSelected: (_) => setState(() {
                        desde = op.$2;
                        hasta = r.hoy;
                      })),
          ]),
          OutlinedButton.icon(
              onPressed: elegir,
              icon: const Icon(Icons.date_range),
              label: Text('${fecha(desde)} – ${fecha(hasta)}')),
          _Grupo('Producción de leche', Icons.water_drop_outlined, [
            Text(litros(total),
                style: Theme.of(context).textTheme.headlineMedium),
            Text(previo > 0
                ? '${total >= previo ? '+' : ''}${((total - previo) / previo * 100).toStringAsFixed(1)} % frente a los $dias días anteriores (${litros(previo)}).'
                : 'Sin producción anterior para comparar.'),
            if (serie.isEmpty)
              const Text('Sin ordeños en estas fechas.')
            else
              _grafica(serie),
            filtro('Animal', animal, {
              for (final a in r.animales)
                a.id: '${a.nombre} · ${a.codigoIdentificacion}'
            }, (v) {
              animal = v;
              detalles = _leer();
            }),
            if (animal.isNotEmpty)
              FutureBuilder<_Detalles>(
                  future: detalles,
                  builder: (_, s) {
                    if (s.hasError) {
                      return const Text('No pude leer las mediciones.');
                    }
                    if (s.connectionState != ConnectionState.done) {
                      return const LinearProgressIndicator();
                    }
                    final lista =
                        s.requireData.medidas.where((m) => enPeriodo(m.dia));
                    return Text(lista.isEmpty
                        ? 'Sin mediciones para este animal.'
                        : 'Animal · ${litros(sumar(lista, (m) => m.litros))} en ${lista.length} mediciones. Ya se cuenta en la finca si se registró el ordeño.');
                  }),
          ]),
          _Grupo('Acopio y cobros', Icons.local_shipping_outlined, [
            filtro('Centro', centro, {for (final c in centros.values) c: c},
                (v) => centro = v),
            filtro(
                'Comprador',
                comprador,
                {
                  for (final c in r.liquidaciones)
                    c.compradorId: c.compradorNombre
                },
                (v) => comprador = v),
            if (comprador.isNotEmpty)
              const Text('Solo entregas con comprador vinculado.'),
            _dato('Entrega registrada', litros(recibida)),
            _dato('Aceptada', litros(aceptada)),
            _dato(
                'Rechazada',
                recibida > 0
                    ? '${litros(rechazo)} · ${(100 * rechazo / recibida).toStringAsFixed(1)} %'
                    : '—'),
            if (recibida > aceptada + rechazo + 0.001)
              _dato('Por revisar', litros(recibida - aceptada - rechazo)),
            _dato('Precio ponderado por litro',
                precio == null ? '—' : moneda(precio)),
            _dato('Liquidado por entregas del período', moneda(ingresos / 100)),
            _dato('Cobrado en estas fechas', moneda(cobro / 100)),
            _dato('Por cobrar al cierre', moneda(pendiente / 100)),
            const Text(
                'El saldo incluye liquidaciones anteriores. Los cobros se cuentan por fecha de pago.'),
          ]),
          _Grupo('Costos de la finca', Icons.account_balance_wallet_outlined, [
            _dato('Gastos anotados',
                gastos.isEmpty ? 'Sin datos' : moneda(costo)),
            _dato('Costo estimado por litro',
                porLitro == null ? '—' : moneda(porLitro)),
            _dato(
                'Margen estimado por litro',
                porLitro == null || precio == null
                    ? '—'
                    : moneda(precio - porLitro)),
            if (!filtros && gastos.isNotEmpty)
              _dato(
                  'Cobros de leche menos gastos', moneda(cobro / 100 - costo)),
            Text(porLitro == null
                ? 'Para estimar el costo, anota los gastos y los ordeños.'
                : 'El margen compara el precio pactado antes de descuentos con el costo por litro de toda la finca. Solo toma los gastos anotados. La utilidad final puede cambiar.'),
          ]),
          FutureBuilder<_Detalles>(
              future: detalles,
              builder: (_, s) {
                final lotes = s.data?.lotes ?? <_Lote>[];
                final grupos = {for (final l in lotes) l.producto: l.producto};
                final elegidos = lotes.where((l) =>
                    enPeriodo(l.fecha) &&
                    (producto.isEmpty || l.producto == producto));
                return _Grupo(
                    'Rendimiento de quesería', Icons.inventory_2_outlined, [
                  if (s.hasError)
                    const Text('No se pudieron leer los lotes.')
                  else if (!s.hasData)
                    const LinearProgressIndicator()
                  else ...[
                    filtro('Producto y unidad', producto, grupos,
                        (v) => producto = v),
                    if (elegidos.isEmpty)
                      const Text('Sin lotes para estas fechas.'),
                    for (final p in elegidos.map((e) => e.producto).toSet())
                      _rendimiento(p, elegidos.where((l) => l.producto == p)),
                    if (elegidos.isNotEmpty)
                      const Text(
                          'Unidades obtenidas por cada 10 litros usados.'),
                  ]
                ]);
              }),
        ])));
  }

  bool _liquidada(EstadoLiquidacion e) =>
      e == EstadoLiquidacion.liquidado ||
      e == EstadoLiquidacion.pagadoParcialmente ||
      e == EstadoLiquidacion.pagado;
  Widget _rendimiento(String p, Iterable<_Lote> lotes) {
    final leche = sumar(lotes, (l) => l.leche);
    return _dato(
        p,
        leche > 0
            ? (sumar(lotes, (l) => l.cantidad) * 10 / leche).toStringAsFixed(2)
            : '—');
  }

  Widget _grafica(Map<DateTime, double> serie) {
    final maximo = serie.values.reduce(math.max);
    final dias = serie.keys.toList()..sort();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Toca una barra para ver los ordeños del día.'),
      SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final d in dias)
              Semantics(
                  label: '${fecha(d)}, ${litros(serie[d]!)}',
                  button: true,
                  child: InkWell(
                      onTap: () => showModalBottomSheet<void>(
                          context: context,
                          showDragHandle: true,
                          useSafeArea: true,
                          builder: (ctx) => SafeArea(
                                  child: ListView(shrinkWrap: true, children: [
                                ListTile(
                                    title: Text(fecha(d)),
                                    subtitle:
                                        Text('Total · ${litros(serie[d]!)}')),
                                for (final o in r.ordenos
                                    .where((e) => diaLocal(e.fechaUtc) == d))
                                  ListTile(
                                      title: Text(o.turno.etiqueta),
                                      subtitle: Text(litros(o.litros)))
                              ]))),
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 54),
                          child: Column(children: [
                            SizedBox(
                                height: 100,
                                child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                        width: 28,
                                        height: maximo > 0
                                            ? 96 * serie[d]! / maximo
                                            : 1,
                                        decoration: BoxDecoration(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            borderRadius:
                                                const BorderRadius.vertical(
                                                    top:
                                                        Radius.circular(6)))))),
                            Text('${d.day}/${d.month}')
                          ]))))
          ]))
    ]);
  }
}

Widget _dato(String etiqueta, String valor) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: 12, children: [
      Text(etiqueta),
      Text(valor, style: const TextStyle(fontWeight: FontWeight.bold))
    ]));

class _Grupo extends StatelessWidget {
  const _Grupo(this.titulo, this.icono, this.hijos);
  final IconData icono;
  final String titulo;
  final List<Widget> hijos;
  @override
  Widget build(BuildContext context) => Card(
      margin: const EdgeInsets.only(top: 14),
      child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Icon(icono, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(titulo,
                      style: Theme.of(context).textTheme.titleLarge))
            ]),
            const SizedBox(height: 10),
            ...hijos
          ])));
}

class SimuladorCampo extends StatefulWidget {
  const SimuladorCampo({super.key, required this.ambito});
  final String ambito;
  @override
  State<SimuladorCampo> createState() => _Plan();
}

class _Plan extends State<SimuladorCampo> {
  static const campos = [
    'Unidades a producir',
    'Precio por unidad (Bs)',
    'Costo por unidad (Bs)',
    'Gastos fijos del mes (Bs)',
    'Equipos e inversión inicial (Bs)'
  ];
  static const pasos = [
    'Definir el producto y la unidad de venta',
    'Revisar agua, insumos, herramientas y tiempo',
    'Consultar precios y costos con proveedores',
    'Acordar con quién vender y cómo cobrar',
    'Anotar la primera producción en Mi finca'
  ];
  final entradas = List.generate(campos.length, (_) => TextEditingController());
  final hechos = <String>{};
  final planes = <String, List<double>>{};
  String get clave => 'plan.v9.${widget.ambito}';
  String? aviso;
  bool listo = false;
  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    for (final c in entradas) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (!mounted) return;
      hechos.addAll(p.getStringList('$clave.pasos') ?? []);
      for (final id in ['A', 'B']) {
        final v = p.getStringList('$clave.$id')?.map(double.parse).toList();
        if (v != null &&
            v.length == campos.length &&
            v.every((n) => n.isFinite && n >= 0 && n <= 1e9)) {
          planes[id] = v;
        }
      }
    } catch (_) {
      aviso = 'No pude leer tu plan. Puedes volver a calcularlo.';
    }
    if (mounted) setState(() => listo = true);
  }

  Future<void> _guardar(String id, List<String> datos) async {
    try {
      final p = await SharedPreferences.getInstance();
      if (await p.setStringList('$clave.$id', datos)) return;
    } catch (_) {/* Se conserva en pantalla. */}
    if (mounted) {
      setState(() =>
          aviso = 'No se guardó en el teléfono. Revisa el espacio disponible.');
    }
  }

  void calcular(String id) {
    final v = <double>[];
    for (final c in entradas) {
      final n = double.tryParse(c.text.trim().replaceAll(',', '.'));
      if (n == null || !n.isFinite || n < 0 || n > 1e9) {
        setState(() => aviso =
            'Completa cada importe con un número entre 0 y 1 000 000 000.');
        return;
      }
      v.add(n);
    }
    setState(() {
      planes[id] = v;
      aviso = null;
    });
    _guardar(id, v.map((e) => e.toString()).toList());
  }

  Escenario resultado(List<double> v) =>
      simular(cantidad: v[0], precio: v[1], variable: v[2], fijo: v[3]);
  Widget resumen(String id, List<double> v) {
    final s = resultado(v);
    return _Grupo('Plan $id · un mes', Icons.assessment_outlined, [
      Text('${v[0]} unidades a ${moneda(v[1])} cada una.'),
      _dato('Ventas previstas', moneda(s.ingresos)),
      _dato('Costo mensual', moneda(s.costo)),
      _dato('Resultado estimado', moneda(s.resultado)),
      _dato('Inversión y primer mes', moneda(v[4] + s.costo)),
      _dato(
          'Unidades para cubrir gastos',
          s.equilibrio?.toString() ??
              'El precio no supera el costo por unidad.'),
      TextButton(
          onPressed: () {
            for (int i = 0; i < v.length; i++) {
              entradas[i].text = v[i].toString();
            }
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Plan $id cargado en la calculadora.')));
          },
          child: Text('Editar plan $id'))
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Quiero comenzar')),
      body: SafeArea(
          child: !listo
              ? const LinearProgressIndicator()
              : ListView(padding: const EdgeInsets.all(16), children: [
                  const Text(
                      'Haz un plan con tus propios precios. Estas cuentas se guardan en el teléfono y quedan separadas de tus ventas.'),
                  const ExpansionTile(
                      title: Text('Primeros pasos y ejemplos'),
                      leading: Icon(Icons.menu_book_outlined),
                      children: [
                        ListTile(
                            title: Text('1. Elige tu unidad'),
                            subtitle: Text(
                                'Por ejemplo, litros de leche o kilos de queso. Usa la misma unidad en todo el plan.')),
                        ListTile(
                            title: Text('2. Separa tus gastos'),
                            subtitle: Text(
                                'Cada envase suma un costo por unidad. El alquiler mensual es fijo. Una máquina es inversión inicial.')),
                        ListTile(
                            title: Text('3. Lleva tu registro'),
                            subtitle: Text(
                                'Completa Mi finca, registra el ordeño y su destino. Cuando entregues, guarda tu comprobante y anota el pago al recibirlo.')),
                        ListTile(
                            title: Text('4. Revisa el punto de equilibrio'),
                            subtitle: Text(
                                'Indica cuántas unidades necesitas vender en el mes para cubrir los costos de ese mes. La inversión inicial va aparte.'))
                      ]),
                  _Grupo('Plan para un mes', Icons.calculate_outlined, [
                    const Text(
                        'Supón que vendes todo lo producido. Usa 0 si un gasto no corresponde.'),
                    for (int i = 0; i < campos.length; i++)
                      Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: TextField(
                              controller: entradas[i],
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: InputDecoration(
                                  label: Text(campos[i], maxLines: 2),
                                  border: const OutlineInputBorder()),
                              textInputAction: i == campos.length - 1
                                  ? TextInputAction.done
                                  : TextInputAction.next)),
                    if (aviso != null)
                      Semantics(
                          liveRegion: true,
                          child: Text(aviso!,
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.error))),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, children: [
                      for (final id in ['A', 'B'])
                        FilledButton.tonal(
                            onPressed: () => calcular(id),
                            child: Text('Calcular $id'))
                    ]),
                    const Text(
                        'Cambia un valor y calcula el otro plan para comparar. Calcular de nuevo reemplaza ese plan.')
                  ]),
                  if (planes.length == 2)
                    _Grupo('Comparación de resultados', Icons.compare_arrows, [
                      _dato(
                          'Plan B menos plan A',
                          moneda(resultado(planes['B']!).resultado -
                              resultado(planes['A']!).resultado)),
                    ]),
                  for (final id in ['A', 'B'])
                    if (planes[id] != null) resumen(id, planes[id]!),
                  _Grupo('Mis objetivos', Icons.flag_outlined, [
                    for (final p in pasos)
                      CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: hechos.contains(p),
                          title: Text(p),
                          onChanged: (v) {
                            setState(() {
                              if (v == true) {
                                hechos.add(p);
                              } else {
                                hechos.remove(p);
                              }
                            });
                            _guardar('pasos', hechos.toList());
                          }),
                    FilledButton.icon(
                        onPressed: () => Navigator.pop(context, 'agenda'),
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: const Text('Abrir mi agenda'))
                  ])
                ])));
}
