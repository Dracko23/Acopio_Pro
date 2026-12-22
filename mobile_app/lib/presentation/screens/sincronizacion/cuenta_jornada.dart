import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/services/captura_campo.dart';
import '../../../data/services/jornada_sync.dart';
import '../../../data/services/sincronizacion_stream_service.dart';
import '../../../data/services/sync_engine.dart';
import '../../../domain/repositories/acopio_repository.dart';
import 'sincronizacion_screen.dart';

class CuentaJornada extends StatefulWidget {
  const CuentaJornada(
      {super.key,
      required this.sync,
      required this.productor,
      required this.finca});
  final JornadaSync sync;
  final String? productor;
  final String finca;
  @override
  State<CuentaJornada> createState() => _CuentaJornadaState();
}

class _CuentaJornadaState extends State<CuentaJornada> {
  final url = TextEditingController(), clave = TextEditingController();
  bool esperando = false;
  bool recordar = false;
  String _urlApiLocal = SyncEngine.defaultBaseUrl;

  @override
  void initState() {
    super.initState();
    _cargarUrlLocal();
  }

  Future<void> _cargarUrlLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(SyncEngine.prefBaseUrlKey);
      if (mounted && saved != null && saved.trim().isNotEmpty) {
        setState(() => _urlApiLocal = saved.trim());
      }
    } catch (_) {}
  }

  Future<void> _abrirConsola3Nodos() async {
    final db = context.read<CapturaCampo>().db;
    final acopioRepo = context.read<AcopioRepository>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SincronizacionScreen(
          crearServicio: () => SincronizacionStreamService(
            database: db,
            acopioRepository: acopioRepo,
          ),
        ),
      ),
    );
    if (mounted) await _cargarUrlLocal();
  }
  @override
  void dispose() {
    url.dispose();
    clave.dispose();
    super.dispose();
  }

  Future<void> iniciar() async {
    setState(() => esperando = true);
    final conectado = await widget.sync
        .conectar(url.text, clave.text, widget.productor!, (identidad) async {
      if (!mounted) return false;
      return await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                      title: const Text('Confirmar vínculo'),
                      content: Text(
                          '$identidad\n\nSe compartirán los ordeños, declaraciones y sus recepciones, calidad, ganado, fotos y cobros de ${widget.finca} según tus permisos. Verifica que sea tu finca. Este vínculo queda reservado a esta cuenta.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: const Text('Cancelar')),
                        FilledButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('Vincular finca'))
                      ])) ??
          false;
    });
    if (mounted &&
        conectado &&
        recordar &&
        !await widget.sync.recordar() &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Vuelve a ingresar tu clave al reiniciar.')));
    }
    if (mounted) {
      setState(() {
        esperando = false;
        clave.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: widget.sync,
      builder: (context, _) {
        final sync = widget.sync;
        return ListView(padding: const EdgeInsets.all(20), children: [
          Text(widget.finca, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
              child: ListTile(
                  leading: Icon(
                      sync.activo ? Icons.cloud_outlined : Icons.phone_android),
                  title: Text(sync.estado),
                  subtitle: sync.activo
                      ? Text('${sync.identidad}\nServidor: ${sync.servidorActual}')
                      : Text('Servidor API configurado: $_urlApiLocal'))),
          const SizedBox(height: 10),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.dns_outlined,
                              size: 18,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text('Sincronización 3 Nodos (API / PostgreSQL)',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700))),
                        ]),
                        const SizedBox(height: 6),
                        Text('URL configurada: $_urlApiLocal',
                            style: const TextStyle(
                                fontFamily: 'monospace', fontSize: 12)),
                        const SizedBox(height: 6),
                        const Text(
                          'En teléfono físico por USB, usar localhost:5050 requiere ejecutar en la PC: adb reverse tcp:5050 tcp:5050. Por Wi-Fi usa la IP LAN de tu PC (ej. http://192.168.0.x:5050/api/sync).',
                          style: TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          key: const Key('btn_abrir_consola_sync'),
                          onPressed: _abrirConsola3Nodos,
                          icon: const Icon(Icons.sync_alt_rounded),
                          label: const Text('Configurar servidor y sincronizar (PUSH/PULL)'),
                        ),
                      ]))),
          const SizedBox(height: 16),
          if (widget.productor == null)
            const Text('Configura primero tu finca.')
          else if (sync.activo) ...[
            const Text(
                'Con la aplicación abierta, los cambios se revisan cada 30 segundos y al recuperar la señal.'),
            const SizedBox(height: 12),
            FilledButton(
                onPressed: sync.actualizar, child: const Text('Revisar ahora')),
            if (sync.diferencia case final d?)
              Card(
                  child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('Revisar declaración',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Text(
                                'Este dispositivo · ${DiferenciaEntrega.describir(d.local)}'),
                            const Divider(),
                            Text(
                                'Organización · ${DiferenciaEntrega.describir(d.remota)}'),
                            const SizedBox(height: 8),
                            Text(d.admiteLocal
                                ? 'Se conservará una copia de ambas versiones.'
                                : 'La declaración ya está cerrada. Se conservará una copia de tu registro.'),
                            FilledButton(
                                onPressed: () =>
                                    sync.resolver(d, usarLocal: false),
                                child:
                                    const Text('Usar la de la organización')),
                            if (d.admiteLocal)
                              OutlinedButton(
                                  onPressed: () =>
                                      sync.resolver(d, usarLocal: true),
                                  child: const Text(
                                      'Mantener la de este dispositivo'))
                          ]))),
            if (sync.administrador)
              ExpansionTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: const Text('Diagnóstico de la finca'),
                  children: [
                    FutureBuilder(
                        future: sync.resumenTecnico(),
                        builder: (_, s) => ListTile(
                            title: Text(s.data ??
                                (s.hasError
                                    ? 'No disponible'
                                    : 'Consultando…'))))
                  ]),
            TextButton(
                onPressed: sync.salir, child: const Text('Cerrar sesión'))
          ] else ...[
            const Text(
                'Usa la dirección y la clave personal que te entregó tu organización. Si no recuerdas la clave en el teléfono, ingrésala al volver a abrir la aplicación.'),
            const SizedBox(height: 16),
            TextField(
                controller: url,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                    labelText: 'Dirección de la organización',
                    hintText: 'https://…')),
            const SizedBox(height: 12),
            TextField(
                controller: clave,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Clave personal')),
            const SizedBox(height: 16),
            if (Theme.of(context).platform == TargetPlatform.android)
              CheckboxListTile(
                  value: recordar,
                  onChanged: (v) => setState(() => recordar = v ?? false),
                  title: const Text('Recordar en este teléfono personal')),
            FilledButton(
                onPressed: esperando ? null : iniciar,
                child: Text(esperando ? 'Verificando…' : 'Verificar cuenta'))
          ]
        ]);
      });
}
