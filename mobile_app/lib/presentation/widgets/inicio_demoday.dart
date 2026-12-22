import 'package:lactoruta_tarija/presentation/widgets/vaca_campo.dart';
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
      ('Clima', 'clima', Icons.wb_sunny_outlined),
      ('Alertas', 'avisos', Icons.notifications_outlined),
      if (productor) ...[
        ('Ganado', 'ganado', Icons.agriculture_outlined),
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
        height: 74 + 22 * factor,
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
                                radius: 28,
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
                                child: ruta == 'ganado'
                                    ? const VacaCampo(size: 38)
                                    : Icon(icono, size: 28)),
                            const SizedBox(height: 4),
                            Text(etiqueta,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700))
                          ]))));
            }));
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
  double _dy = 12;
  bool _mini = false;
  bool _cargado = false;
  bool _reparandoPrefs = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      final dxRaw = p.getDouble('lacto.ia.dx');
      final dyRaw = p.getDouble('lacto.ia.posicionVertical');
      final dxValido =
          dxRaw != null && dxRaw.isFinite && dxRaw >= 0 && dxRaw <= 1600;
      final dyValido =
          dyRaw != null && dyRaw.isFinite && dyRaw >= 0 && dyRaw <= 1600;
      setState(() {
        _dx = dxValido ? dxRaw : 16;
        _dy = dyValido ? dyRaw : 12;
        _mini = p.getBool('lacto.ia.mini') ?? false;
        _cargado = true;
      });
      if (!dxValido || !dyValido) {
        _guardar();
      }
    });
  }

  Future<void> _guardar() async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble('lacto.ia.dx', _dx);
    await p.setDouble('lacto.ia.posicionVertical', _dy);
    await p.setBool('lacto.ia.mini', _mini);
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
    final safePad = MediaQuery.paddingOf(context);
    final c = Theme.of(context).colorScheme;
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(builder: (context, constraints) {
      final size = _mini ? 44.0 : 56.0;
      final ancho = _mini
          ? 48.0
          : (MediaQuery.textScalerOf(context).scale(14) < 19 &&
                  constraints.maxWidth >= 320)
              ? 162.0
              : 58.0;
      final minRight = 10.0 + safePad.right;
      final maxRight =
          (constraints.maxWidth - ancho - 10.0 - safePad.left)
              .clamp(minRight, 2000.0);
      final minBottom = 10.0 + safePad.bottom;
      final maxBottom =
          (constraints.maxHeight - size - 80.0 - safePad.top)
              .clamp(minBottom, 2000.0);
      final right = _dx.clamp(minRight, maxRight);
      final bottom = _dy.clamp(minBottom, maxBottom);

      // Si una coordenada guardada quedó fuera de límites (p. ej. cambio de tamaño o rotación),
      // se normaliza y persiste automáticamente para que la burbuja nunca desaparezca.
      if (_cargado &&
          !_reparandoPrefs &&
          ((_dx - right).abs() > 1.0 || (_dy - bottom).abs() > 1.0)) {
        _reparandoPrefs = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _dx = right;
          _dy = bottom;
          _reparandoPrefs = false;
          _guardar();
        });
      }

      return Stack(children: [
        Positioned(
            right: right,
            bottom: bottom,
            child: Opacity(
                opacity: _cargado ? 1 : 0.92,
                child: Tooltip(
                    message:
                        'LactoIA · Arrastra para mover o mantén pulsado para ${_mini ? 'ampliar' : 'minimizar'}',
                    child: GestureDetector(
                        onPanUpdate: (d) {
                          setState(() {
                            _dx = (_dx - d.delta.dx).clamp(minRight, maxRight);
                            _dy = (_dy - d.delta.dy)
                                .clamp(minBottom, maxBottom);
                          });
                        },
                        onPanEnd: (_) => _guardar(),
                        onLongPress: () {
                          setState(() => _mini = !_mini);
                          _guardar();
                        },
                        child: Semantics(
                            button: true,
                            label: 'Preguntar a LactoIA',
                            child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: esOscuro
                                        ? const [
                                            Color(0xFF16805B),
                                            Color(0xFF0F2942),
                                          ]
                                        : const [
                                            Color(0xFF0F2942),
                                            Color(0xFF16805B),
                                          ],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: esOscuro
                                        ? c.primary.withValues(alpha: 0.7)
                                        : Colors.white,
                                    width: 2.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF0F2942)
                                          .withValues(alpha: 0.34),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Material(
                                    type: MaterialType.transparency,
                                    child: InkWell(
                                        customBorder: const StadiumBorder(),
                                        onTap: widget.abrir,
                                        child: SizedBox(
                                            width: ancho,
                                            height: _mini ? 48.0 : size,
                                            child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  SizedBox.square(
                                                      key: const Key(
                                                          'lacto_ia_floating_bubble'),
                                                      dimension: size,
                                                      child: Stack(
                                                          alignment:
                                                              Alignment.center,
                                                          children: [
                                                            VacaCampo(
                                                                size: size - 8),
                                                            Positioned(
                                                                right: 4,
                                                                top: 4,
                                                                child: Container(
                                                                  width: 14,
                                                                  height: 14,
                                                                  decoration:
                                                                      const BoxDecoration(
                                                                    color: Color(
                                                                        0xFFD95D39),
                                                                    shape: BoxShape
                                                                        .circle,
                                                                  ),
                                                                  child: const Icon(
                                                                    Icons
                                                                        .auto_awesome,
                                                                    color: Colors
                                                                        .white,
                                                                    size: 9,
                                                                  ),
                                                                ))
                                                          ])),
                                                  if (ancho > 60)
                                                    const Expanded(
                                                        child: Padding(
                                                            padding:
                                                                EdgeInsets.only(
                                                                    right: 12),
                                                            child: FittedBox(
                                                                fit: BoxFit
                                                                    .scaleDown,
                                                                child: Column(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .center,
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Text(
                                                                        'LactoIA',
                                                                        style: TextStyle(
                                                                            color: Colors
                                                                                .white,
                                                                            fontSize:
                                                                                14,
                                                                            fontWeight:
                                                                                FontWeight.w800)),
                                                                    Text(
                                                                        'Pregúntame',
                                                                        style: TextStyle(
                                                                            color: Colors
                                                                                .white70,
                                                                            fontSize:
                                                                                11,
                                                                            fontWeight:
                                                                                FontWeight.w600)),
                                                                  ],
                                                                ))))
                                                ]))))))))))
      ]);
    });
  }
}
