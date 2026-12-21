import 'package:flutter/material.dart';
import '../../data/repositories/equipo_campo.dart';
import '../widgets/borrador_campo.dart';

class DirectorioCampo extends StatefulWidget {
  const DirectorioCampo(this.repo, {super.key});
  final EquipoCampo repo;
  @override
  State<DirectorioCampo> createState() => _DirectorioState();
}

class _DirectorioState extends State<DirectorioCampo> {
  String tipo = 'Proveedor', buscar = '';
  bool archivados = false;
  late Future<List<ContactoCampo>> datos = widget.repo.leer();
  Future<void> editar([ContactoCampo? a]) async {
    final ok = await showModalBottomSheet<bool>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => _Editar(widget.repo, tipo, a));
    if (ok == true && mounted) {
      setState(() {
        datos = widget.repo.leer();
        archivados = false;
      });
    }
  }

  Future<void> activar(ContactoCampo a) async {
    if (a.activo) {
      final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
                  title: Text('¿Archivar a ${a.nombre}?'),
                  content: const Text(
                      'Podrás recuperar sus datos desde Archivados.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c),
                        child: const Text('Cancelar')),
                    FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Archivar'))
                  ]));
      if (ok != true) return;
    }
    try {
      await widget.repo.activar(a.id, !a.activo);
      if (mounted) {
        setState(() {
          datos = widget.repo.leer();
          archivados = false;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('No se pudo actualizar. Revisa el almacenamiento.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Mi directorio')),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: FutureBuilder(
                      future: datos,
                      builder: (c, s) {
                        final lista = (s.data ?? [])
                            .where((a) =>
                                a.tipo == tipo &&
                                a.activo != archivados &&
                                '${a.nombre} ${a.detalle} ${a.telefono}'
                                    .toLowerCase()
                                    .contains(buscar))
                            .toList();
                        return ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: 1 + lista.length,
                            itemBuilder: (c, i) {
                              if (i == 0) {
                                return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SegmentedButton<String>(
                                          showSelectedIcon: false,
                                          segments: const [
                                            ButtonSegment(
                                                value: 'Proveedor',
                                                label: Text('Proveedores')),
                                            ButtonSegment(
                                                value: 'Personal',
                                                label: Text('Personal'))
                                          ],
                                          selected: {tipo},
                                          onSelectionChanged: (v) =>
                                              setState(() {
                                                tipo = v.first;
                                                archivados = false;
                                              })),
                                      const SizedBox(height: 12),
                                      TextField(
                                          decoration: const InputDecoration(
                                              labelText: 'Buscar en esta finca',
                                              prefixIcon: Icon(Icons.search)),
                                          onChanged: (q) => setState(() =>
                                              buscar = q.trim().toLowerCase())),
                                      Wrap(
                                          spacing: 10,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            FilterChip(
                                                label: const Text('Archivados'),
                                                selected: archivados,
                                                onSelected: (v) => setState(
                                                    () => archivados = v)),
                                            FilledButton.icon(
                                                onPressed: editar,
                                                icon: const Icon(Icons.add),
                                                label: Text(tipo == 'Proveedor'
                                                    ? 'Proveedor'
                                                    : 'Personal'))
                                          ]),
                                      if (s.hasError)
                                        const Text(
                                            'No se pudo abrir tu directorio.')
                                      else if (!s.hasData)
                                        const LinearProgressIndicator()
                                      else if (lista.isEmpty)
                                        const Padding(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 20),
                                            child: Text(
                                                'Sin contactos en esta lista. El directorio se guarda en este dispositivo.'))
                                    ]);
                              }
                              final a = lista[i - 1];
                              return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(tipo == 'Personal'
                                      ? Icons.badge_outlined
                                      : Icons.local_shipping_outlined),
                                  title: Text(a.nombre),
                                  subtitle: Text([a.detalle, a.telefono]
                                      .where((e) => e.isNotEmpty)
                                      .join(' · ')),
                                  onTap: a.activo ? () => editar(a) : null,
                                  trailing: IconButton(
                                      tooltip:
                                          a.activo ? 'Archivar' : 'Recuperar',
                                      icon: Icon(a.activo
                                          ? Icons.archive_outlined
                                          : Icons.unarchive_outlined),
                                      onPressed: () => activar(a)));
                            });
                      })))));
}

class _Editar extends StatefulWidget {
  const _Editar(this.repo, this.tipo, this.inicial);
  final EquipoCampo repo;
  final String tipo;
  final ContactoCampo? inicial;
  @override
  State<_Editar> createState() => _EditarState();
}

class _EditarState extends State<_Editar> with BorradorCampo<_Editar> {
  final nombre = TextEditingController(),
      tel = TextEditingController(),
      info = TextEditingController();
  String? error;
  bool ocupado = false;
  @override
  void initState() {
    super.initState();
    final a = widget.inicial;
    nombre.text = a?.nombre ?? '';
    tel.text = a?.telefono ?? '';
    info.text = a?.detalle ?? '';
    recuperar(widget.repo.clave(widget.tipo, a?.id),
        {'nombre': nombre, 'tel': tel, 'info': info});
  }

  @override
  void dispose() {
    nombre.dispose();
    tel.dispose();
    info.dispose();
    super.dispose();
  }

  Future<void> guardar() async {
    if (ocupado) return;
    setState(() => ocupado = true);
    try {
      await widget.repo.guardar(
          id: widget.inicial?.id,
          tipo: widget.tipo,
          nombre: nombre.text,
          telefono: tel.text,
          detalle: info.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          ocupado = false;
          error = e is FormatException
              ? e.message
              : 'No se pudo guardar. Comprueba el espacio disponible.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
      child: Padding(
          padding: EdgeInsets.fromLTRB(
              16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 12),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                    child: SingleChildScrollView(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                      Text(widget.tipo,
                          style: Theme.of(context).textTheme.titleLarge),
                      aviso,
                      const SizedBox(height: 12),
                      TextField(
                          controller: nombre,
                          textCapitalization: TextCapitalization.words,
                          maxLength: 100,
                          decoration:
                              const InputDecoration(labelText: 'Nombre')),
                      TextField(
                          controller: info,
                          maxLength: 180,
                          decoration: InputDecoration(
                              labelText: widget.tipo == 'Personal'
                                  ? 'Tarea y turno (opcional)'
                                  : 'Qué ofrece (opcional)')),
                      TextField(
                          controller: tel,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                              labelText: 'Teléfono (opcional)')),
                      if (error != null)
                        Semantics(
                            liveRegion: true,
                            child: Text(error!,
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.error)))
                    ]))),
                FilledButton(
                    onPressed: ocupado ? null : guardar,
                    child: Text(ocupado ? 'Guardando…' : 'Guardar contacto'))
              ])));
}
