import 'package:flutter/material.dart';
import '../../../data/services/jornada_sync.dart';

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
                  subtitle: sync.activo ? Text(sync.identidad) : null)),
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
