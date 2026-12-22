import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/usecases/lacto_ia.dart';
import '../../data/repositories/bitacora_v9.dart';
import '../../data/services/captura_campo.dart';

class LactoIAScreen extends StatefulWidget {
  const LactoIAScreen({
    super.key,
    required this.libro,
    required this.consultar,
    required this.vigente,
    this.recomendaciones = const [],
  });

  final BitacoraV9 libro;
  final RespuestaIA Function(String pregunta, String contextoAnterior)
      consultar;
  final bool Function() vigente;
  final List<({String titulo, String mensaje, String fuente})> recomendaciones;

  @override
  State<LactoIAScreen> createState() => _LactoIAScreenState();
}

class _LactoIAScreenState extends State<LactoIAScreen> {
  static const voz = MethodChannel('lactoruta/lectura');
  final texto = TextEditingController();
  final desplazamiento = ScrollController();
  final pares = <Intercambio>[];
  final respuestas = <RespuestaIA?>[];
  bool ocupado = true, escuchando = false, hablando = false;
  bool mostrarRecomendaciones = false;
  String _contexto = '';
  late final biblioteca = BibliotecaLocal(widget.libro.db);
  List<Ficha> fuentes = [];

  @override
  void initState() {
    super.initState();
    iniciar();
  }

  Future<void> iniciar() async {
    try {
      final rows = await widget.libro.historial();
      if (mounted && widget.vigente()) {
        pares.addAll(rows.reversed);
        respuestas.addAll(List.filled(rows.length, null));
      }
    } catch (_) {
      mensaje('No se pudo recuperar la conversación.');
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  void mensaje(String m) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    }
  }

  Future<void> preguntar(String t) async {
    final q = t.trim();
    if (q.isEmpty || ocupado || escuchando) return;
    if (!widget.vigente()) {
      mensaje('Vuelve a abrir tu finca.');
      return;
    }
    setState(() => ocupado = true);
    await parar();
    if (!mounted || !widget.vigente()) return;
    try {
      var r = widget.consultar(q, _contexto);
      fuentes = [];
      if (r.paso == PasoIA.biblioteca && r.desglose.isEmpty) {
        fuentes = await biblioteca.buscar(q);
        if (fuentes.isEmpty) {
          r = const RespuestaIA(
            'No encontré una ficha que respalde esa respuesta. Puedes revisar la biblioteca.',
            paso: PasoIA.biblioteca,
          );
        } else {
          final f = fuentes.first;
          r = RespuestaIA(
            "${f['contenido']}\n\nFuente · ${f['fuente']}",
            paso: PasoIA.biblioteca,
          );
        }
      }
      if (!mounted || !widget.vigente()) return;
      final par = (pregunta: q, respuesta: r.texto, hora: DateTime.now());
      _contexto = r.temaContexto;
      pares.insert(0, par);
      respuestas.insert(0, r);
      if (pares.length > 30) {
        pares.removeLast();
        respuestas.removeLast();
      }
      texto.clear();
      if (desplazamiento.hasClients) desplazamiento.jumpTo(0);
      await widget.libro.anotar(par);
    } catch (_) {
      mensaje('No se pudo completar o guardar la consulta.');
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<void> dictar() async {
    if (escuchando || ocupado) return;
    setState(() => escuchando = true);
    await parar();
    try {
      final t = await CapturaCampo.obtener<String>('dictar');
      if (mounted && widget.vigente() && t != null && t.trim().isNotEmpty) {
        final valor = t.trim().characters.take(420).toString();
        texto.value = TextEditingValue(
          text: valor,
          selection: TextSelection.collapsed(offset: valor.length),
        );
        mensaje('Revisa el dictado y pulsa Enviar.');
      } else {
        mensaje('No se detectó voz. Puedes escribir.');
      }
    } on PlatformException catch (e) {
      final msg = e.message ??
          'El dictado a texto requiere micrófono y servicio de voz de Google (o internet en Android 10). Puedes escribir tu consulta.';
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(msg),
            action: e.code == 'permiso_bloqueado'
                ? const SnackBarAction(
                    label: 'Abrir ajustes',
                    onPressed: CapturaCampo.abrirAjustes,
                  )
                : null,
          ));
      }
    } catch (_) {
      mensaje(
          'El dictado a texto requiere micrófono y voz de Google en este dispositivo. Puedes escribir tu consulta.');
    } finally {
      if (mounted) setState(() => escuchando = false);
    }
  }

  Future<void> parar() async {
    if (!hablando) return;
    hablando = false;
    try {
      await voz.invokeMethod<bool>('parar');
    } catch (_) {}
    if (mounted) setState(() {});
  }

  Future<void> leer(String q) async {
    if (hablando) return parar();
    if (!widget.vigente()) return;
    setState(() => hablando = true);
    try {
      if (await voz
              .invokeMethod<bool>('leer', q)
              .timeout(const Duration(seconds: 8)) !=
          true) {
        throw const FormatException();
      }
    } catch (_) {
      if (mounted && hablando) {
        await parar();
        mensaje(
            'No hay voz local en español disponible. Puedes leer la respuesta aquí.');
      }
    }
  }

  void nuevaConversacion() {
    if (ocupado) return;
    unawaited(parar());
    setState(() {
      pares.clear();
      respuestas.clear();
      fuentes = [];
      _contexto = '';
      texto.clear();
    });
  }

  Future<void> borrar() async {
    final si = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Eliminar esta conversación?'),
        content: const Text('Tus registros de la finca se conservan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Eliminar conversación'),
          ),
        ],
      ),
    );
    if (si != true || !mounted || !widget.vigente()) return;
    await parar();
    try {
      await widget.libro.borrar();
      if (mounted) {
        setState(() {
          pares.clear();
          respuestas.clear();
          fuentes = [];
          _contexto = '';
        });
      }
    } catch (_) {
      mensaje('No se pudo eliminar.');
    }
  }

  @override
  void dispose() {
    if (hablando) {
      hablando = false;
      unawaited(voz.invokeMethod<bool>('parar').catchError((_) => false));
    }
    texto.dispose();
    desplazamiento.dispose();
    super.dispose();
  }

  void abrirBiblioteca() => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => BibliotecaCampo(
            biblioteca,
            inicial:
                fuentes.isEmpty || pares.isEmpty ? '' : pares.first.pregunta,
          ),
        ),
      );

  Widget _botonAccion(String etiqueta, PasoIA paso, String detalle) =>
      FilledButton.tonalIcon(
        onPressed: ocupado
            ? null
            : () {
                if (paso == PasoIA.biblioteca) {
                  abrirBiblioteca();
                  return;
                }
                if (widget.vigente()) {
                  Navigator.pop(
                    context,
                    RespuestaIA('', paso: paso, detalle: detalle),
                  );
                }
              },
        icon: const Icon(Icons.arrow_forward, size: 17),
        label: Text(etiqueta),
      );

  Widget _desgloseCard(BuildContext context, RespuestaIA r) {
    final c = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        children: [
          for (final fila in r.desglose)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      fila.etiqueta,
                      style: TextStyle(fontSize: 13, color: c.onSurfaceVariant),
                    ),
                  ),
                  Text(
                    fila.valor,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppTheme.cifras,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _etiquetaAccion(RespuestaIA r) => FilledButton.tonalIcon(
        onPressed: ocupado
            ? null
            : () {
                if (r.paso == PasoIA.biblioteca) {
                  abrirBiblioteca();
                  return;
                }
                if (widget.vigente()) Navigator.pop(context, r);
              },
        icon: const Icon(Icons.arrow_forward, size: 17),
        label: Text(switch (r.paso!) {
          PasoIA.gasto => 'Revisar gasto',
          PasoIA.ordeno => 'Revisar ordeño',
          PasoIA.entrega => 'Revisar entrega',
          PasoIA.cobros => r.cantidad != null ? 'Revisar pago' : 'Ver cobros',
          PasoIA.animal => 'Ver ganado',
          PasoIA.agenda =>
            r.detalle.isEmpty ? 'Ver agenda' : 'Revisar recordatorio',
          PasoIA.clima => 'Ver pronóstico',
          PasoIA.mapa => 'Abrir mapa',
          PasoIA.biblioteca => 'Consultar fuentes',
          PasoIA.avisos => 'Ver avisos',
          PasoIA.comprobante => 'Ver comprobante',
          PasoIA.actividad => 'Ver actividad',
        }),
      );

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final teclado = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('LactoIA', style: TextStyle(fontWeight: FontWeight.w800)),
            Text(
              'Tu asistente de campo',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Nueva conversación',
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: pares.isEmpty || ocupado ? null : nuevaConversacion,
          ),
          IconButton(
            tooltip: 'Biblioteca sin conexión',
            icon: const Icon(Icons.auto_stories_outlined),
            onPressed: abrirBiblioteca,
          ),
          IconButton(
            tooltip: 'Eliminar conversación',
            icon: const Icon(Icons.delete_outline),
            onPressed: pares.isEmpty || ocupado ? null : borrar,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              children: [
                if (!teclado)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.offline_pin_outlined,
                            size: 18, color: c.primary),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: Text(
                            'Sin internet · Solo en este equipo',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (widget.recomendaciones.isNotEmpty && !teclado)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Card(
                      elevation: 0,
                      color: c.surfaceContainerHighest.withValues(alpha: 0.45),
                      child: ExpansionTile(
                        initiallyExpanded: mostrarRecomendaciones,
                        onExpansionChanged: (v) =>
                            setState(() => mostrarRecomendaciones = v),
                        leading: Icon(Icons.tips_and_updates_outlined,
                            color: c.primary),
                        title: Text(
                          'Recomendaciones de tu finca (${widget.recomendaciones.length})',
                          style: const TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w700),
                        ),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        children: [
                          for (final rec in widget.recomendaciones.take(4))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(rec.titulo,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13)),
                                  Text(rec.mensaje,
                                      style: const TextStyle(fontSize: 12.5)),
                                  Text(rec.fuente,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: c.onSurfaceVariant)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    reverse: true,
                    controller: desplazamiento,
                    padding: const EdgeInsets.all(16),
                    itemCount: pares.isEmpty ? 1 : pares.length,
                    itemBuilder: (context, i) {
                      if (pares.isEmpty) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.spa_rounded, size: 42, color: c.primary),
                            const SizedBox(height: 12),
                            Text(
                              '¿En qué puedo ayudarte hoy?',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Consulta tus registros reales de esta finca o prepara un ordeño, entrega o gasto. Tú confirmas antes de guardar.',
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                for (final sugerencia in LactoIA.preguntas)
                                  ActionChip(
                                    label: Text(sugerencia, maxLines: 2),
                                    onPressed: () => preguntar(sugerencia),
                                  ),
                              ],
                            ),
                          ],
                        );
                      }
                      final p = pares[i];
                      final r = respuestas[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                margin: const EdgeInsets.only(left: 30),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: c.primary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  p.pregunta,
                                  style: TextStyle(color: c.onPrimary),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 10, 10, 12),
                              decoration: BoxDecoration(
                                color: c.surfaceContainer,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.spa_outlined,
                                          color: c.primary),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          DateFormat('dd/MM · HH:mm')
                                              .format(p.hora),
                                        ),
                                      ),
                                      if (i == 0)
                                        IconButton(
                                          onPressed: () => leer(p.respuesta),
                                          tooltip: hablando
                                              ? 'Detener lectura'
                                              : 'Leer en voz alta',
                                          icon: Icon(hablando
                                              ? Icons.stop_circle_outlined
                                              : Icons.volume_up_outlined),
                                        ),
                                    ],
                                  ),
                                  Semantics(
                                    liveRegion: i == 0,
                                    child: Text(
                                      p.respuesta,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                  if (r != null && r.desglose.isNotEmpty)
                                    _desgloseCard(context, r),
                                  if (r != null && r.acciones.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          for (final a in r.acciones)
                                            _botonAccion(
                                                a.etiqueta, a.paso, a.detalle),
                                        ],
                                      ),
                                    )
                                  else if (i == 0 && r?.paso != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: _etiquetaAccion(r!),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                if (ocupado) const LinearProgressIndicator(),
                if (escuchando) const Text('Escuchando…'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip:
                            'Dictar por voz (requiere micrófono y voz del teléfono)',
                        icon: Icon(escuchando
                            ? Icons.graphic_eq
                            : Icons.mic_none_rounded),
                        onPressed: escuchando || ocupado ? null : dictar,
                      ),
                      Expanded(
                        child: TextField(
                          key: const Key('consulta_ia'),
                          controller: texto,
                          textCapitalization: TextCapitalization.sentences,
                          maxLength: 420,
                          minLines: 1,
                          maxLines: teclado ? 1 : 3,
                          enabled: !escuchando && !ocupado,
                          textInputAction: TextInputAction.send,
                          onSubmitted: preguntar,
                          decoration: const InputDecoration(
                            hintText: 'Pregunta a LactoIA…',
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton.filled(
                        tooltip: 'Enviar',
                        onPressed: ocupado || escuchando
                            ? null
                            : () => preguntar(texto.text),
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BibliotecaCampo extends StatefulWidget {
  const BibliotecaCampo(this.biblioteca, {super.key, this.inicial = ''});
  final BibliotecaLocal biblioteca;
  final String inicial;
  @override
  State<BibliotecaCampo> createState() => _BibliotecaCampoState();
}

class _BibliotecaCampoState extends State<BibliotecaCampo> {
  late Future<List<Ficha>> fichas = widget.biblioteca.buscar(widget.inicial);
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Biblioteca de campo')),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextFormField(
                  initialValue: widget.inicial,
                  onChanged: (q) =>
                      setState(() => fichas = widget.biblioteca.buscar(q)),
                  decoration: const InputDecoration(
                    labelText: 'Buscar sin conexión',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<Ficha>>(
                  future: fichas,
                  builder: (context, s) {
                    if (s.hasError) {
                      return const Center(
                          child: Text('No se pudo leer la biblioteca.'));
                    }
                    if (!s.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (s.data!.isEmpty) {
                      return const Center(
                          child: Text('Prueba con otra palabra.'));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: s.data!.length,
                      itemBuilder: (context, i) {
                        final f = s.data![i];
                        return Card(
                          child: ExpansionTile(
                            title: Text(f['titulo']),
                            subtitle: Text(f['tema']),
                            expandedCrossAxisAlignment:
                                CrossAxisAlignment.start,
                            childrenPadding: const EdgeInsets.all(16),
                            children: [
                              Text(f['contenido'],
                                  style: const TextStyle(fontSize: 16)),
                              const Divider(),
                              Text(
                                "${f['fuente']} · ${f['ambito']}\nPublicación · ${f['publicado']}\nActualización · ${f['actualizado']}\nDisponible sin internet",
                              ),
                              TextButton.icon(
                                icon: const Icon(Icons.open_in_new),
                                label: const Text('Abrir fuente en internet'),
                                onPressed: () async {
                                  final link = Uri.tryParse(f['enlace']);
                                  try {
                                    if (link != null &&
                                        link.scheme == 'https' &&
                                        await launchUrl(link,
                                            mode: LaunchMode
                                                .externalApplication)) {
                                      return;
                                    }
                                  } catch (_) {}
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Enlace no disponible. La ficha sigue aquí.'),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
}
