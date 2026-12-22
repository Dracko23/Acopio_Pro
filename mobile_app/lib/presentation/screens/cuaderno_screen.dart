import 'package:flutter/material.dart';
import 'equipo_campo.dart';
import '../../data/repositories/equipo_campo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../data/services/comprobante_pdf_service.dart';
import '../bloc/cuaderno_cubit.dart';
import '../bloc/ganaderia/gestion_ganadera_bloc.dart';

String _bs(num n) => 'Bs ${n.toStringAsFixed(2)}';
String _dia(DateTime d) => DateFormat('dd/MM/yyyy · HH:mm').format(d.toLocal());
void _aviso(BuildContext c, String s) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(s)));

class AgendaCampo extends StatefulWidget {
  const AgendaCampo({super.key});
  @override
  State<AgendaCampo> createState() => _AgendaCampoState();
}

class _AgendaCampoState extends State<AgendaCampo> {
  DateTime? filtro;
  bool incluirHechas = false;
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CuadernoCubit>();
    final g = context.watch<GestionGanaderaBloc>().state;
    final now = DateTime.now();
    bool mostrar(DateTime d) =>
        filtro == null || DateUtils.isSameDay(d.toLocal(), filtro);
    final lista = cubit.state.tareas
        .where((t) => mostrar(t.fecha) && (incluirHechas || !t.hecha));
    final salud = g.eventosProductorActivo
        .where((e) => mostrar(e.proximoEventoUtc ?? e.fechaUtc));
    final entregas = g.declaracionesEntrega.where((d) =>
        d.productorId == cubit.finca && d.pendiente && mostrar(d.fechaHoraUtc));
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
        children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton.icon(
                key: const Key('nueva_tarea'),
                onPressed: cubit.finca.isEmpty
                    ? null
                    : () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        showDragHandle: true,
                        builder: (_) => _Agendar(filtro)),
                icon: const Icon(Icons.add),
                label: const Text('Nueva actividad')),
            OutlinedButton.icon(
                onPressed: () async {
                  final d = await showDatePicker(
                      context: context,
                      initialDate: filtro ?? now,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100));
                  if (d != null && mounted) setState(() => filtro = d);
                },
                icon: const Icon(Icons.calendar_month),
                label: Text(filtro == null
                    ? 'Calendario'
                    : DateFormat('dd/MM/yyyy').format(filtro!))),
            if (filtro != null)
              TextButton(
                  onPressed: () => setState(() => filtro = null),
                  child: const Text('Todas las fechas'))
          ]),
          SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: incluirHechas,
              onChanged: (v) => setState(() => incluirHechas = v),
              title: const Text('Mostrar completadas')),
          if (lista.isEmpty && salud.isEmpty && entregas.isEmpty)
            Text(cubit.finca.isEmpty
                ? 'Configura tu finca para iniciar la agenda.'
                : 'No hay actividades para esta selección. Puedes programar una entrega o un pago.'),
          for (final t in lista)
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${t.tipo} · ${_dia(t.fecha)}',
                              style: TextStyle(
                                  color: !t.hecha && t.fecha.isBefore(now)
                                      ? Theme.of(context).colorScheme.error
                                      : null)),
                          Text(t.titulo,
                              style: Theme.of(context).textTheme.titleMedium),
                          if (t.centavos > 0) Text(_bs(t.centavos / 100)),
                          if (t.hecha)
                            const Text('Completada')
                          else
                            Wrap(children: [
                              if (t.fecha.isAfter(now))
                                IconButton(
                                    tooltip: t.aviso
                                        ? 'Quitar aviso'
                                        : 'Activar aviso',
                                    icon: Icon(t.aviso
                                        ? Icons.notifications_active
                                        : Icons.notifications_off_outlined),
                                    onPressed: () async {
                                      final ok = await cubit.programar(
                                          t.id, t.aviso ? null : t.fecha);
                                      if (!ok && context.mounted) {
                                        _aviso(context,
                                            'Aviso no disponible. La actividad sigue en tu agenda.');
                                      }
                                    }),
                              TextButton.icon(
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: Text(t.tipo == 'Por pagar'
                                      ? 'Confirmar pago'
                                      : 'Completar'),
                                  onPressed: () async {
                                    if (t.tipo == 'Por pagar') {
                                      final si = await showDialog<bool>(
                                          context: context,
                                          builder: (c) => AlertDialog(
                                                  title: Text(
                                                      '¿Registrar ${_bs(t.centavos / 100)} como gasto pagado?'),
                                                  actions: [
                                                    TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(c),
                                                        child: const Text(
                                                            'Cancelar')),
                                                    FilledButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                c, true),
                                                        child: const Text(
                                                            'Confirmar'))
                                                  ]));
                                      if (si != true || !context.mounted) {
                                        return;
                                      }
                                    }
                                    if (t.cuenta != null &&
                                        g.liquidaciones.any((l) =>
                                            l.id == t.cuenta &&
                                            l.saldoPendienteBs > 0)) {
                                      _aviso(context,
                                          'Anota primero el pago en Dinero → Cobros.');
                                      return;
                                    }
                                    try {
                                      await cubit.realizar(t);
                                      if (context.mounted) {
                                        context.read<GestionGanaderaBloc>().add(
                                            const CargarGestionGanaderaEvent());
                                      }
                                    } catch (_) {
                                      if (context.mounted) {
                                        _aviso(context,
                                            'Revisa si ya se completó.');
                                      }
                                    }
                                  })
                            ])
                        ]))),
          for (final d in entregas)
            ListTile(
                leading: const Icon(Icons.local_shipping_outlined),
                title: Text('${d.litros} L por confirmar'),
                subtitle: Text(_dia(d.fechaHoraUtc))),
          for (final e in salud)
            ListTile(
                leading: const Icon(Icons.vaccines_outlined),
                title: Text('${e.animalNombre} · ${e.descripcion}'),
                subtitle: Text(
                    '${e.proximoEventoUtc == null ? "Registro" : "Próximo control"} · ${_dia(e.proximoEventoUtc ?? e.fechaUtc)}'))
        ]);
  }
}

class _Agendar extends StatefulWidget {
  const _Agendar(this.dia);
  final DateTime? dia;
  @override
  State<_Agendar> createState() => _AgendarState();
}

class _AgendarState extends State<_Agendar> {
  late DateTime fecha = widget.dia?.add(const Duration(hours: 8)) ??
      DateTime.now().add(const Duration(hours: 1));
  String tipo = 'Tarea', titulo = '', monto = '';
  String? cuenta, error;
  bool aviso = false, busy = false;
  @override
  Widget build(BuildContext context) {
    final cuentas = context
        .read<GestionGanaderaBloc>()
        .state
        .liquidacionesProductorActivo
        .where((l) => l.saldoPendienteBs > 0);
    return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Nueva actividad',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
              initialValue: tipo,
              isExpanded: true,
              items: [
                for (final s in [
                  'Tarea',
                  'Entrega prevista',
                  'Cobro',
                  'Por pagar',
                  'Ganado'
                ])
                  DropdownMenuItem(value: s, child: Text(s))
              ],
              onChanged: (v) => setState(() {
                    tipo = v!;
                    cuenta = null;
                  })),
          const SizedBox(height: 12),
          TextField(
              key: const Key('titulo_tarea'),
              onChanged: (v) => titulo = v,
              decoration:
                  const InputDecoration(labelText: 'Actividad o persona')),
          if (tipo == 'Por pagar') ...[
            const SizedBox(height: 12),
            TextField(
                onChanged: (v) => monto = v,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Importe a pagar (Bs)'))
          ],
          if (tipo == 'Cobro' && cuentas.isNotEmpty) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
                isExpanded: true,
                decoration:
                    const InputDecoration(labelText: 'Cuenta pendiente'),
                items: [
                  for (final l in cuentas)
                    DropdownMenuItem(
                        value: l.id,
                        child: Text(
                            '${l.compradorNombre} · ${_bs(l.saldoPendienteBs)} · ${l.comprobanteLocal}'))
                ],
                onChanged: (v) => cuenta = v)
          ],
          ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_dia(fecha)),
              leading: const Icon(Icons.event),
              onTap: () async {
                final d = await showDatePicker(
                    context: context,
                    initialDate: fecha,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100));
                if (!context.mounted || d == null) return;
                final h = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(fecha));
                if (h != null && mounted) {
                  setState(() => fecha =
                      d.add(Duration(hours: h.hour, minutes: h.minute)));
                }
              }),
          SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Avisarme en este teléfono'),
              value: aviso,
              onChanged: (v) => setState(() => aviso = v)),
          if (error != null)
            Text(error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      final importe =
                          double.tryParse(monto.replaceAll(',', '.')) ?? 0;
                      if (titulo.trim().isEmpty ||
                          tipo == 'Por pagar' &&
                              (!importe.isFinite || importe < 0.01) ||
                          aviso && !fecha.isAfter(DateTime.now())) {
                        setState(() => error =
                            'Revisa el título, el importe y la hora del aviso.');
                        return;
                      }
                      setState(() => busy = true);
                      try {
                        final ok = await context.read<CuadernoCubit>().agendar(
                            tipo, titulo, fecha, aviso,
                            centavos: tipo == 'Por pagar'
                                ? (importe * 100).round()
                                : 0,
                            cuenta: cuenta);
                        if (context.mounted) {
                          if (!ok) {
                            _aviso(context,
                                'Actividad guardada sin aviso. Revisa los permisos del teléfono.');
                          }
                          Navigator.pop(context);
                        }
                      } catch (_) {
                        if (mounted) {
                          setState(() {
                            busy = false;
                            error =
                                'No se pudo guardar. Revisa si la actividad ya existe.';
                          });
                        }
                      }
                    },
              child: const Text('Guardar actividad'))
        ]));
  }
}

/// Calcula caja con pagos efectivos y mantiene aparte las cuentas pendientes.
class BalanceCampo extends StatefulWidget {
  const BalanceCampo({super.key});
  @override
  State<BalanceCampo> createState() => _BalanceCampoState();
}

class _BalanceCampoState extends State<BalanceCampo> {
  bool semana = true;
  @override
  Widget build(BuildContext context) {
    final g = context.watch<GestionGanaderaBloc>().state;
    final c = context.watch<CuadernoCubit>();
    final hoy = DateUtils.dateOnly(DateTime.now());
    final desde = semana
        ? hoy.subtract(Duration(days: hoy.weekday - 1))
        : DateTime(hoy.year, hoy.month);
    final anterior = semana
        ? desde.subtract(const Duration(days: 7))
        : DateTime(desde.year, desde.month - 1);
    final hasta = hoy.add(const Duration(days: 1));
    bool periodo(DateTime d) => !d.isBefore(desde) && d.isBefore(hasta);
    final cuentas = g.liquidacionesProductorActivo
        .where((l) => !l.esDemo && l.esConfirmada);
    final ingresos = [
      for (final l in cuentas)
        for (final p in l.movimientos)
          (p.fechaPagoUtc, p.montoBs, p.referenciaComprobante),
      for (final v in c.state.ventas)
        if (v.cobrada != null && v.total > 0)
          (v.cobrada!, v.total / 100, v.producto)
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    final gastos = g.gastosProductorActivo.where((e) => !e.esDemo);
    double caja(DateTime ini, DateTime fin) => ingresos
        .where((m) => !m.$1.isBefore(ini) && m.$1.isBefore(fin))
        .fold<double>(0, (s, m) => s + m.$2);
    final ventas = c.state.ventas.where((v) => v.cobrada == null);
    final cobrado = caja(desde, hasta);
    final comparar = caja(anterior, desde);
    final egresos = gastos
        .where((e) => periodo(e.fechaUtc))
        .fold<double>(0, (s, e) => s + e.montoBs);
    final produccion = g.ordenosProductorActivo
        .where((o) => !o.esDemo && periodo(o.fechaUtc))
        .fold<double>(0, (s, o) => s + o.litros);
    final vendida = cuentas.where((l) => periodo(l.fechaEntregaUtc));
    final directas = c.state.ventas.where(
        (v) => v.producto.startsWith('Venta directa ·') && periodo(v.fecha));
    final litros = vendida.fold<double>(0, (s, l) => s + l.litros) +
        directas.fold<double>(0, (s, v) => s + v.cantidad);
    final facturado = vendida.fold<double>(0, (s, l) => s + l.totalEsperadoBs) +
        directas.fold<int>(0, (s, v) => s + v.total) / 100;
    final pendiente =
        cuentas.fold<double>(0, (s, l) => s + l.saldoPendienteBs) +
            ventas.fold<int>(0, (s, v) => s + v.total) / 100;
    final porPagar = c.state.tareas
            .where((t) => !t.hecha && t.tipo == 'Por pagar')
            .fold<int>(0, (s, t) => s + t.centavos) /
        100;
    final filas = <(String, String)>[
      ('Cobros reales', _bs(cobrado)),
      ('Cobros del período anterior', _bs(comparar)),
      ('Gastos registrados', _bs(egresos)),
      ('Flujo de caja', _bs(cobrado - egresos)),
      ('Por cobrar · total', _bs(pendiente)),
      ('Por pagar · total', _bs(porPagar)),
      if (produccion > 0 && egresos > 0)
        ('Costo registrado por litro', _bs(egresos / produccion)),
      if (produccion > 0 && egresos > 0 && litros > 0)
        (
          'Margen estimado por litro',
          _bs(facturado / litros - egresos / produccion)
        ),
      for (final cat in gastos
          .where((e) => periodo(e.fechaUtc))
          .map((e) => e.categoria)
          .toSet())
        (
          cat.etiqueta,
          _bs(gastos
              .where((e) => periodo(e.fechaUtc) && e.categoria == cat)
              .fold<double>(0, (s, e) => s + e.montoBs))
        ),
    ];
    final historial = [
      for (final m in ingresos.where((m) => periodo(m.$1)))
        ('${_dia(m.$1)} · ${m.$3}', _bs(m.$2)),
      for (final l in vendida)
        (
          '${_dia(l.fechaEntregaUtc)} · ${l.compradorNombre}',
          '${_bs(l.precioPactadoBs)}/L'
        )
    ];
    final titulo = DateFormat('dd/MM/yyyy').format(desde);
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (c.finca.isNotEmpty)
        OutlinedButton.icon(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        DirectorioCampo(EquipoCampo(c.repo.db, c.finca)))),
            icon: const Icon(Icons.contacts_outlined),
            label: const Text('Proveedores y personal')),
      if (cuentas.isNotEmpty)
        ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Historial de precios de leche'),
            children: [
              for (final l in (cuentas.toList()
                ..sort(
                    (a, b) => b.fechaEntregaUtc.compareTo(a.fechaEntregaUtc))))
                ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.compradorNombre),
                    subtitle: Text(
                        '${_dia(l.fechaEntregaUtc)} · ${_bs(l.precioPactadoBs)}/L'))
            ]),
      SegmentedButton<bool>(segments: const [
        ButtonSegment(value: true, label: Text('Semana')),
        ButtonSegment(value: false, label: Text('Mes'))
      ], selected: {
        semana
      }, onSelectionChanged: (s) => setState(() => semana = s.first)),
      ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Desde el $titulo'),
          subtitle: const Text(
              'El flujo de caja incluye cobros efectivos menos gastos. El margen estima el precio liquidado menos gastos por litro producido.'),
          trailing: IconButton(
              tooltip: 'Compartir estado de cuenta',
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () async {
                try {
                  final pdf = ComprobantePdfService();
                  final bytes =
                      await pdf.estadoCuenta(titulo, [...filas, ...historial]);
                  await pdf.guardarOCompartir(bytes,
                      nombreArchivo: 'estado_de_cuenta.pdf');
                } catch (_) {
                  if (context.mounted) {
                    _aviso(context, 'No se pudo compartir el documento.');
                  }
                }
              })),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                for (final f in filas)
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(children: [
                        Expanded(child: Text(f.$1)),
                        Text(f.$2,
                            style: const TextStyle(fontWeight: FontWeight.bold))
                      ]))
              ]))),
      for (final v in ventas)
        Card(
            child: ListTile(
                title: Text('${v.producto} · ${v.cantidad} ${v.unidad}'),
                subtitle: Text(
                    'Lote ${v.lote.substring(0, 6)} · ${_bs(v.total / 100)}'),
                trailing: TextButton(
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                          context: context,
                          builder: (b) => AlertDialog(
                                  title: Text(
                                      '¿Recibiste ${_bs(v.total / 100)} por esta venta?'),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(b),
                                        child: const Text('Cancelar')),
                                    FilledButton(
                                        onPressed: () => Navigator.pop(b, true),
                                        child: const Text('Confirmar'))
                                  ]));
                      if (ok == true && context.mounted) {
                        try {
                          await c.cobrar(v.id);
                        } catch (_) {
                          if (context.mounted) {
                            _aviso(context, 'Revisa el estado de esta venta.');
                          }
                        }
                      }
                    },
                    child: const Text('Cobrar')))),
      const SizedBox(height: 12),
      Text('Historial de cobros y precios',
          style: Theme.of(context).textTheme.titleMedium),
      if (historial.isEmpty)
        const Text('Todavía no hay movimientos en este período.'),
      for (final f in historial)
        ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(f.$1),
            subtitle: Text(f.$2))
    ]);
  }
}
