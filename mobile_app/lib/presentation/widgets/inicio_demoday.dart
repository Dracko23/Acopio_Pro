import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/salida_campo.dart';
import '../../domain/usecases/cierre_jornada.dart';
import '../../domain/usecases/lacto_ia.dart';

class MiResumen extends StatefulWidget {
  const MiResumen(this.datos, this.ventas, this.abrir, {super.key});
  final ResumenFinca datos;
  final List<Salida> ventas;
  final ValueChanged<String> abrir;
  @override
  State<MiResumen> createState() => _MiResumenState();
}

class _MiResumenState extends State<MiResumen> {
  int opcion = 0;
  DateTimeRange? personalizada;
  Future<void> elegir(int i) async {
    if (i == 4) {
      final rango = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2000),
          lastDate: widget.datos.hoy,
          initialDateRange: personalizada);
      if (!mounted || rango == null) return;
      personalizada = rango;
    }
    setState(() => opcion = i);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.datos;
    final hoy = r.hoy;
    final inicio = [
      hoy,
      r.semana,
      r.mes,
      DateTime(hoy.year),
      personalizada?.start ?? hoy
    ][opcion];
    final fin =
        (opcion == 4 ? personalizada!.end : hoy).add(const Duration(days: 1));
    final cierre = CierreJornada(r, inicio, fin, widget.ventas);
    final filas = cierre.indicadores();
    final anterior = inicio.subtract(fin.difference(inicio));
    final base = r.producido(anterior, inicio);
    final delta = cierre.producido - base;
    final color = Theme.of(context).colorScheme;
    final grande = MediaQuery.textScalerOf(context).scale(14) > 17;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(
            child: Text('Cierre de jornada',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19))),
        IconButton(
            tooltip: 'Indicadores de mi finca',
            onPressed: () => widget.abrir('panel'),
            icon: const Icon(Icons.insights_rounded))
      ]),
      SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final (i, n)
                in ['Hoy', 'Semana', 'Mes', 'Año', 'Personalizado'].indexed)
              Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                      label: Text(n),
                      showCheckmark: false,
                      selected: opcion == i,
                      onSelected: (_) => elegir(i)))
          ])),
      if (opcion == 4)
        Text(
            '${DateFormat('dd/MM/yy').format(inicio)} – ${DateFormat('dd/MM/yy').format(personalizada!.end)}'),
      const SizedBox(height: 8),
      LayoutBuilder(builder: (context, c) {
        final columnas = c.maxWidth >= 440 && !grande ? 3 : 2;
        final ancho = (c.maxWidth - 10 * (columnas - 1)) / columnas;
        return SizedBox(
            height: grande ? 136 : 110,
            child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filas.length,
                separatorBuilder: (_, index) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final f = filas[i];
                  final fondo = [
                    color.primaryContainer,
                    color.secondaryContainer,
                    color.tertiaryContainer,
                    color.surfaceContainerHighest
                  ][i % 4];
                  final frente = [
                    color.onPrimaryContainer,
                    color.onSecondaryContainer,
                    color.onTertiaryContainer,
                    color.onSurface
                  ][i % 4];
                  return SizedBox(
                      width: ancho,
                      child: Material(
                          color: fondo,
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => detalle(f),
                              child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                            child: Text(f.etiqueta,
                                                style: TextStyle(
                                                    fontSize: 14,
                                                    color: frente,
                                                    fontWeight:
                                                        FontWeight.bold),
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis)),
                                        FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(f.valor,
                                                style: TextStyle(
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.w900,
                                                    color: frente))),
                                        Icon(Icons.arrow_forward_rounded,
                                            color: frente, size: 18)
                                      ])))));
                }));
      }),
      const SizedBox(height: 8),
      Text(
          base > 0 && cierre.producido > 0
              ? 'Producción ${delta >= 0 ? '+' : ''}${litros(delta)} (${(100 * delta / base).toStringAsFixed(1)} %) frente a los ${fin.difference(inicio).inDays} días previos.'
              : 'Para comparar, registra ordeños en este periodo y el anterior.',
          style: Theme.of(context).textTheme.bodyMedium),
      TextButton.icon(
          onPressed: () => widget.abrir('panel'),
          icon: const Icon(Icons.query_stats),
          label: const Text('Ver todos los indicadores'))
    ]);
  }

  Future<void> detalle(IndicadorCampo f) async {
    final abrir = await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (c) => SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(f.etiqueta, style: Theme.of(c).textTheme.titleLarge),
                      Text(f.valor,
                          style: Theme.of(c).textTheme.headlineMedium),
                      const SizedBox(height: 12),
                      Text(f.detalle),
                      const SizedBox(height: 20),
                      FilledButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('Consultar registros'))
                    ]))));
    if (abrir == true && mounted) widget.abrir(f.ruta);
  }
}

class AtajosJornada extends StatelessWidget {
  const AtajosJornada(this.abrir, {required this.productor, super.key});
  final ValueChanged<String> abrir;
  final bool productor;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final elementos = [
      ('Guía', 'guia', Icons.explore_outlined),
      ('Clima', 'clima', Icons.wb_sunny_outlined),
      ('Alertas', 'avisos', Icons.notifications_outlined),
      if (productor) ...[
        ('Ganado', 'ganado', Icons.pets_outlined),
        ('Ventas', 'balance', Icons.store_outlined),
        ('Gasto', 'nuevoGasto', Icons.receipt_long_outlined)
      ],
      ('Mapa', 'mapa', Icons.map_outlined),
      ('Foto', 'foto', Icons.add_a_photo_outlined),
      ('Escanear', 'qr', Icons.qr_code_scanner_rounded),
      ('Pendientes', 'agenda', Icons.event_available),
      ('Comunidad', 'red', Icons.forum_outlined),
      ('Jornada', 'actividad', Icons.history_rounded)
    ];
    final factor = MediaQuery.textScalerOf(context).scale(12) / 12;
    return SizedBox(
        height: 60 + 18 * factor,
        child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: elementos.length,
            separatorBuilder: (_, i) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final (etiqueta, ruta, icono) = elementos[i];
              return Semantics(
                  button: true,
                  child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => abrir(ruta),
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 58),
                          child: Column(children: [
                            CircleAvatar(
                                radius: 24,
                                backgroundColor: [
                                  c.primaryContainer,
                                  c.tertiaryContainer,
                                  c.secondaryContainer
                                ][i % 3],
                                foregroundColor: [
                                  c.onPrimaryContainer,
                                  c.onTertiaryContainer,
                                  c.onSecondaryContainer
                                ][i % 3],
                                child: Icon(icono)),
                            const SizedBox(height: 4),
                            Text(etiqueta,
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700))
                          ]))));
            }));
  }
}

class BotonLactoIA extends StatefulWidget {
  const BotonLactoIA(this.abrir, {super.key});
  final VoidCallback abrir;
  @override
  State<BotonLactoIA> createState() => _BotonLactoIAState();
}

class _BotonLactoIAState extends State<BotonLactoIA> {
  bool mini = false;
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => mini = p.getBool('lacto.burbuja') ?? false);
    });
  }

  Future<void> alternar() async {
    setState(() => mini = !mini);
    await (await SharedPreferences.getInstance())
        .setBool('lacto.burbuja', mini);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Tooltip(
        message:
            'Preguntar a LactoIA. Mantén pulsado para ${mini ? 'ampliar' : 'minimizar'}.',
        child: Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(30),
            color: c.primary,
            child: InkWell(
                onTap: widget.abrir,
                onLongPress: alternar,
                borderRadius: BorderRadius.circular(30),
                child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Stack(clipBehavior: Clip.none, children: [
                            Icon(Icons.spa_rounded, color: c.onPrimary),
                            const Positioned(
                                right: -4,
                                top: -3,
                                child: Icon(Icons.auto_awesome,
                                    size: 12, color: Color(0xffffc469)))
                          ]),
                          if (!mini &&
                              MediaQuery.sizeOf(context).width >= 350 &&
                              MediaQuery.textScalerOf(context).scale(14) <
                                  19) ...[
                            const SizedBox(width: 8),
                            Text('LactoIA',
                                style: TextStyle(
                                    color: c.onPrimary,
                                    fontWeight: FontWeight.w800))
                          ]
                        ]))))));
  }
}

class GuiaCampo extends StatelessWidget {
  const GuiaCampo({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Scaffold(
        appBar: AppBar(title: const Text('Comienza con LactoRuta')),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 740),
                    child:
                        ListView(padding: const EdgeInsets.all(16), children: [
                      Text('Elige una tarea para practicar',
                          style: Theme.of(context).textTheme.titleLarge),
                      const Text(
                          'Los ejemplos no se guardan automáticamente. Usa solo tus datos al confirmar.'),
                      for (final (titulo, ayuda, ruta, icono) in const [
                        (
                          'Mi finca',
                          'Escribe el nombre y el municipio. Si ya tienes una finca, revisa la jornada.',
                          'finca',
                          Icons.agriculture
                        ),
                        (
                          'Primera producción',
                          'Anota los litros medidos y comprueba el turno. El precio se acuerda después.',
                          'ordeno',
                          Icons.water_drop_outlined
                        ),
                        (
                          'Entrega',
                          'Elige el ordeño de origen y los litros entregados. Espera la confirmación del centro.',
                          'declarar',
                          Icons.local_shipping_outlined
                        ),
                        (
                          'Cuánto me deben',
                          'El saldo resta los pagos de las liquidaciones confirmadas.',
                          'pagos',
                          Icons.account_balance_wallet_outlined
                        ),
                        (
                          'Registrar un cobro',
                          'Elige una liquidación, revisa el saldo y anota solo lo recibido.',
                          'anotarPago',
                          Icons.payments_outlined
                        ),
                        (
                          'Foto de un comprobante',
                          'En Cobros, abre el movimiento y elige Foto del recibo.',
                          'pagos',
                          Icons.camera_alt_outlined
                        ),
                        (
                          'Mapa',
                          'Guarda un punto de referencia. Puedes escribir la ubicación si falla el GPS.',
                          'mapa',
                          Icons.map_outlined
                        ),
                        (
                          'Cómo identificar mi ganado con QR',
                          'Cada animal y lote genera un código opaco lr7/ para abrir su ficha o imprimir etiquetas PDF sin internet.',
                          'ganado',
                          Icons.qr_code_2_rounded
                        ),
                        (
                          'Sin internet',
                          'Registra como siempre. Verifica en Actividad que el dato quedó en el teléfono.',
                          'actividad',
                          Icons.offline_pin_outlined
                        ),
                        (
                          'Recuperar pendientes',
                          'Los borradores vuelven al abrir su formulario. Revisa la cuenta para los envíos pendientes.',
                          'sync',
                          Icons.cloud_sync_outlined
                        ),
                        (
                          'Preguntar a LactoIA',
                          'Escribe «¿Cuánto produje hoy?». Mantén pulsada su burbuja para minimizarla.',
                          'lactoia',
                          Icons.spa_outlined
                        ),
                        (
                          'Ponte a prueba',
                          'Recuerda lo aprendido con preguntas cortas y repásalas más tarde.',
                          'activerecall',
                          Icons.school_outlined
                        )
                      ])
                        Card(
                            child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                leading: Icon(icono, color: c.primary),
                                title: Text(titulo),
                                subtitle: Text(ayuda),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.pop(context, ruta)))
                    ])))));
  }
}

/// Burbuja flotante interna y arrastrable de LactoIA con mascota original.
/// Nunca solicita permiso de superposición del sistema ni tapa el teclado.
class LactoIAFlotante extends StatefulWidget {
  const LactoIAFlotante(this.abrir, {super.key});
  final VoidCallback abrir;

  @override
  State<LactoIAFlotante> createState() => _LactoIAFlotanteState();
}

class _LactoIAFlotanteState extends State<LactoIAFlotante> {
  double _dx = 16;
  double _dy = 112;
  bool _mini = false;
  bool _cargado = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _dx = p.getDouble('lacto.ia.dx') ?? 16;
        _dy = p.getDouble('lacto.ia.dy') ?? 112;
        _mini = p.getBool('lacto.ia.mini') ?? false;
        _cargado = true;
      });
    });
  }

  Future<void> _guardar() async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble('lacto.ia.dx', _dx);
    await p.setDouble('lacto.ia.dy', _dy);
    await p.setBool('lacto.ia.mini', _mini);
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(builder: (context, c) {
      final size = _mini ? 44.0 : 56.0;
      final right = _dx.clamp(10.0, (c.maxWidth - size - 10).clamp(10.0, 2000.0));
      final bottom = _dy.clamp(84.0, (c.maxHeight - size - 76).clamp(84.0, 2000.0));
      final scheme = Theme.of(context).colorScheme;
      return Stack(children: [
        Positioned(
          right: right,
          bottom: bottom,
          child: Opacity(
            opacity: _cargado ? 1 : 0.9,
            child: Tooltip(
              message:
                  'LactoIA · Arrastra para mover o mantén pulsado para ${_mini ? 'ampliar' : 'minimizar'}',
              child: GestureDetector(
                onPanUpdate: (d) {
                  setState(() {
                    _dx = (_dx - d.delta.dx)
                        .clamp(10.0, (c.maxWidth - size - 10).clamp(10.0, 2000.0));
                    _dy = (_dy - d.delta.dy)
                        .clamp(84.0, (c.maxHeight - size - 76).clamp(84.0, 2000.0));
                  });
                },
                onPanEnd: (_) => _guardar(),
                onLongPress: () {
                  setState(() => _mini = !_mini);
                  _guardar();
                },
                child: Material(
                  key: const Key('lacto_ia_floating_bubble'),
                  elevation: 5,
                  shape: const CircleBorder(),
                  color: scheme.primary,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: widget.abrir,
                    child: SizedBox(
                      width: size,
                      height: size,
                      child: Padding(
                        padding: EdgeInsets.all(_mini ? 8 : 9),
                        child: CustomPaint(
                          painter: _MascotaVacaPainter(
                            frente: scheme.onPrimary,
                            acento: const Color(0xFFF4B740),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]);
    });
  }
}

class _MascotaVacaPainter extends CustomPainter {
  const _MascotaVacaPainter({required this.frente, required this.acento});
  final Color frente;
  final Color acento;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()..color = frente..style = PaintingStyle.fill;
    final osc = Paint()..color = const Color(0xFF123B56)..style = PaintingStyle.fill;
    final gold = Paint()..color = acento..style = PaintingStyle.fill;
    // Orejas
    canvas.drawOval(Rect.fromLTWH(w * 0.02, h * 0.22, w * 0.26, h * 0.16), p);
    canvas.drawOval(Rect.fromLTWH(w * 0.72, h * 0.22, w * 0.26, h * 0.16), p);
    // Cuernos suaves
    canvas.drawCircle(Offset(w * 0.24, h * 0.16), w * 0.08, gold);
    canvas.drawCircle(Offset(w * 0.76, h * 0.16), w * 0.08, gold);
    // Cabeza
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.18, h * 0.18, w * 0.64, h * 0.56),
        Radius.circular(w * 0.26),
      ),
      p,
    );
    // Hocico
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.56, w * 0.52, h * 0.30),
        Radius.circular(w * 0.14),
      ),
      gold,
    );
    // Ojos y fosas
    canvas.drawCircle(Offset(w * 0.38, h * 0.41), w * 0.055, osc);
    canvas.drawCircle(Offset(w * 0.62, h * 0.41), w * 0.055, osc);
    canvas.drawCircle(Offset(w * 0.40, h * 0.71), w * 0.04, osc);
    canvas.drawCircle(Offset(w * 0.60, h * 0.71), w * 0.04, osc);
  }

  @override
  bool shouldRepaint(covariant _MascotaVacaPainter oldDelegate) =>
      oldDelegate.frente != frente || oldDelegate.acento != acento;
}
