import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../data/repositories/suelo_campo.dart';
import '../../data/repositories/trabajo_campo.dart';
import '../widgets/captura_campo.dart';

String _area(double ha) => '${NumberFormat('#,##0.####', 'es').format(ha)} ha';

class SueloCampo extends StatefulWidget {
  const SueloCampo(this.repo, this.parcelas, {super.key});
  final SueloRepository repo;
  final List<Trabajo> parcelas;
  @override
  State<SueloCampo> createState() => _SueloState();
}

class _SueloState extends State<SueloCampo> {
  late Future<List<NotaSuelo>> carga = widget.repo.historial();
  String filtro = '';
  void recargar() {
    if (mounted) setState(() => carga = widget.repo.historial());
  }

  Future<void> nueva() async {
    final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
            builder: (_) => _Registro(widget.repo, widget.parcelas)));
    if (mounted && ok == true) {
      filtro = '';
      recargar();
    }
  }

  Future<void> quitar(NotaSuelo n) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                scrollable: true,
                title: const Text('¿Eliminar este registro?'),
                content: Text(
                    'Se borrará la anotación de ${n.nombre} y su foto de este dispositivo.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Eliminar'))
                ]));
    if (ok != true || !mounted) return;
    try {
      await widget.repo.quitar(n.id);
      recargar();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo eliminar el registro.')));
      }
    }
  }

  Future<void> verFoto(NotaSuelo n) async {
    try {
      final foto = await widget.repo.foto(n.id);
      if (!mounted) return;
      if (foto == null) throw const FormatException();
      await showDialog<void>(
          context: context,
          builder: (c) => Dialog(
              child: InteractiveViewer(
                  child: Image.memory(foto,
                      semanticLabel: 'Foto de ${n.nombre}',
                      errorBuilder: (_, e, s) =>
                          const Text('Imagen ilegible')))));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo abrir la foto.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Suelo y agua')),
      body: SafeArea(
          child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: FutureBuilder<List<NotaSuelo>>(
                      future: carga,
                      builder: (c, s) {
                        if (s.hasError) {
                          return Center(
                              child: TextButton(
                                  onPressed: recargar,
                                  child: const Text(
                                      'No se abrió el historial. Reintentar')));
                        }
                        if (!s.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final lista = s.data!;
                        final nombres = {for (final n in lista) n.nombre};
                        final datos = lista
                            .where((n) => filtro.isEmpty || n.nombre == filtro)
                            .toList();
                        return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
                            itemCount: datos.length + 1,
                            itemBuilder: (c, i) {
                              if (i == 0) {
                                return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text('Cuaderno de parcelas',
                                          style: Theme.of(c)
                                              .textTheme
                                              .headlineSmall),
                                      const SizedBox(height: 6),
                                      const Text(
                                          'Anota cambios en el terreno o guarda un análisis. Solo se guarda en este teléfono. El GPS y las fotos no miden la composición del suelo.'),
                                      const SizedBox(height: 14),
                                      FilledButton.icon(
                                          onPressed: nueva,
                                          icon: const Icon(Icons.add),
                                          label: const Text('Nuevo registro')),
                                      const SizedBox(height: 16),
                                      if (lista.isEmpty)
                                        const Text(
                                            'Aún no hay observaciones. Puedes escribir un nombre o elegir una parcela medida en el mapa.'),
                                      if (nombres.length > 1)
                                        DropdownButtonFormField<String>(
                                            key: ValueKey(filtro),
                                            initialValue:
                                                nombres.contains(filtro)
                                                    ? filtro
                                                    : '',
                                            isExpanded: true,
                                            decoration: const InputDecoration(
                                                labelText: 'Ver parcela'),
                                            items: [
                                              const DropdownMenuItem(
                                                  value: '',
                                                  child: Text('Todas')),
                                              for (final n in nombres)
                                                DropdownMenuItem(
                                                    value: n,
                                                    child: Text(n,
                                                        overflow: TextOverflow
                                                            .ellipsis))
                                            ],
                                            onChanged: (v) => setState(
                                                () => filtro = v ?? ''))
                                    ]);
                              }
                              final n = datos[i - 1];
                              return Card(
                                  child: ExpansionTile(
                                      key: ValueKey(n.id),
                                      leading: Icon(switch (n.origen) {
                                        OrigenSuelo.campo => Icons.grass,
                                        OrigenSuelo.laboratorio =>
                                          Icons.science_outlined,
                                        OrigenSuelo.modelo =>
                                          Icons.terrain_outlined
                                      }),
                                      title: Text(n.nombre),
                                      subtitle: Text(
                                          '${n.origen.etiqueta} · ${DateFormat("dd/MM/yyyy").format(n.fecha)}'),
                                      expandedCrossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      childrenPadding:
                                          const EdgeInsets.fromLTRB(
                                              16, 0, 16, 12),
                                      children: [
                                    if (n.fuente.isNotEmpty) Text(n.fuente),
                                    if (n.area != null)
                                      Text(
                                          '${_area(n.area!)} · ${n.parcela != null ? "estimación del mapa sin valor catastral" : "superficie declarada"}'),
                                    for (final dato in n.datos.entries)
                                      Padding(
                                          padding:
                                              const EdgeInsets.only(top: 6),
                                          child: Text(
                                              '${camposSuelo[dato.key]} · ${dato.value}')),
                                    Wrap(
                                        alignment: WrapAlignment.end,
                                        children: [
                                          if (n.foto)
                                            TextButton.icon(
                                                icon: const Icon(
                                                    Icons.image_outlined),
                                                onPressed: () => verFoto(n),
                                                label: const Text('Ver foto')),
                                          TextButton(
                                              onPressed: () => quitar(n),
                                              child: const Text('Eliminar'))
                                        ])
                                  ]));
                            });
                      })))));
}

class _Registro extends StatefulWidget {
  const _Registro(this.repo, this.parcelas);
  final SueloRepository repo;
  final List<Trabajo> parcelas;
  @override
  State<_Registro> createState() => _RegistroState();
}

class _RegistroState extends State<_Registro> {
  final form = GlobalKey<FormState>();
  final textos = {
    for (final k in ['nombre', 'fuente', 'area', ...camposSuelo.keys])
      k: TextEditingController()
  };
  OrigenSuelo origen = OrigenSuelo.campo;
  Trabajo? lote;
  DateTime fecha = DateTime.now();
  Uint8List? foto;
  bool ocupado = false;
  String error = '';
  bool automatico = false;
  static const proveedor =
      'Copernicus DEM GLO-90 (2021) vía Open-Meteo · 90 m · pendiente aproximada por diferencias centrales';
  @override
  void dispose() {
    for (final t in textos.values) {
      t.dispose();
    }
    super.dispose();
  }

  void limpiarModelo() {
    if (!automatico) return;
    for (final k in ['elevacion', 'pendiente', 'fuente']) {
      textos[k]!.clear();
    }
    automatico = false;
  }

  Future<void> relieve() async {
    if (ocupado || lote == null) return;
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('¿Consultar el relieve?'),
                scrollable: true,
                content: const Text(
                    'Se enviará a Open-Meteo el centro aproximado de los vértices y cuatro puntos cercanos. Se rellenarán fuente, elevación y pendiente con estimaciones de Copernicus de 90 m. La pendiente describe el entorno de la parcela.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Consultar'))
                ]));
    if (!mounted || ok != true) return;
    final puntos = lote!.puntos;
    setState(() {
      ocupado = true;
      error = '';
    });
    final cliente = http.Client();
    try {
      final z = await estimarRelieve(cliente, (
        lat: puntos.fold<double>(0, (s, p) => s + p.pos.lat) / puntos.length,
        lon: puntos.fold<double>(0, (s, p) => s + p.pos.lon) / puntos.length
      ));
      if (!mounted) return;
      automatico = true;
      textos['fuente']!.text = proveedor;
      textos['elevacion']!.text =
          z.altura.toStringAsFixed(1).replaceAll('.', ',');
      textos['pendiente']!.text =
          z.pendiente.toStringAsFixed(1).replaceAll('.', ',');
    } catch (_) {
      error = 'No se obtuvo el relieve. Puedes ingresar un estudio existente.';
    } finally {
      cliente.close();
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<void> guardar() async {
    if (ocupado || !form.currentState!.validate()) return;
    setState(() {
      ocupado = true;
      error = '';
    });
    try {
      await widget.repo.guardar(
          nombre: lote?.nombre ?? textos['nombre']!.text,
          fecha: fecha,
          origen: origen,
          fuente: textos['fuente']!.text,
          parcela: lote?.id,
          hectareas: lote == null
              ? double.tryParse(textos['area']!.text.replaceAll(',', '.'))
              : null,
          foto: foto,
          datos: {
            for (final k in camposSuelo.keys)
              if (visibles.contains(k)) k: textos[k]!.text
          });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          ocupado = false;
          error = e is FormatException
              ? e.message
              : 'No se guardó. Revisa el espacio disponible.';
        });
      }
    }
  }

  Set<String> get visibles => automatico
      ? {'elevacion', 'pendiente', 'nota'}
      : {
          'tipo',
          'nota',
          'profundidad',
          'ph',
          'organica',
          if (origen == OrigenSuelo.campo) ...[
            'uso',
            'fuenteAgua',
            'agua',
            'cultivo',
            'pastura'
          ],
          if (origen != OrigenSuelo.laboratorio) ...['elevacion', 'pendiente']
        };
  Widget campo(String k, String titulo) {
    final obligatorio =
        k == 'nombre' || k == 'fuente' && origen != OrigenSuelo.campo;
    return Padding(
        key: ValueKey(k),
        padding: const EdgeInsets.only(top: 12),
        child: TextFormField(
            controller: textos[k],
            readOnly:
                automatico && ['fuente', 'pendiente', 'elevacion'].contains(k),
            decoration: InputDecoration(labelText: titulo, counterText: ''),
            maxLength: k == 'nombre'
                ? 100
                : k == 'fuente'
                    ? 200
                    : 1000,
            keyboardType: numerosSuelo.contains(k)
                ? const TextInputType.numberWithOptions(
                    decimal: true, signed: true)
                : TextInputType.text,
            maxLines: k == 'nota' || k == 'fuente' ? 3 : 1,
            validator: (v) => obligatorio && v!.trim().isEmpty
                ? 'Completa este dato'
                : validarDatoSuelo(k, v ?? '')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Nuevo registro')),
      body: SafeArea(
          child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
                      child: Form(
                          key: form,
                          child: AbsorbPointer(
                              absorbing: ocupado,
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (widget.parcelas.isNotEmpty)
                                      DropdownButtonFormField<String>(
                                          initialValue: lote?.id ?? '',
                                          isExpanded: true,
                                          decoration: const InputDecoration(
                                              labelText: 'Parcela'),
                                          items: [
                                            const DropdownMenuItem(
                                                value: '',
                                                child: Text('Escribir nombre')),
                                            for (final p in widget.parcelas)
                                              DropdownMenuItem(
                                                  value: p.id,
                                                  child: Text(
                                                      '${p.nombre} · ${_area(p.metros / 10000)}',
                                                      overflow: TextOverflow
                                                          .ellipsis))
                                          ],
                                          onChanged: (id) => setState(() {
                                                limpiarModelo();
                                                lote = widget.parcelas
                                                    .where((p) => p.id == id)
                                                    .firstOrNull;
                                              })),
                                    if (lote == null) ...[
                                      campo('nombre', 'Nombre de la parcela'),
                                      campo('area', 'Superficie (ha)')
                                    ] else
                                      const Text(
                                          'La superficie del mapa es aproximada y carece de valor catastral.'),
                                    TextButton.icon(
                                        onPressed: () async {
                                          final d = await showDatePicker(
                                              context: context,
                                              initialDate: fecha,
                                              firstDate: DateTime(1900),
                                              lastDate: DateTime.now());
                                          if (d != null && mounted) {
                                            setState(() => fecha = d);
                                          }
                                        },
                                        icon: const Icon(Icons.calendar_month),
                                        label: Text(DateFormat('dd/MM/yyyy')
                                            .format(fecha))),
                                    DropdownButtonFormField<OrigenSuelo>(
                                        initialValue: origen,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                            labelText: 'Origen del dato'),
                                        items: [
                                          for (final o in OrigenSuelo.values)
                                            DropdownMenuItem(
                                                value: o,
                                                child: Text(o.etiqueta))
                                        ],
                                        onChanged: (o) => setState(() {
                                              if (o == null || o == origen) {
                                                return;
                                              }
                                              limpiarModelo();
                                              textos['fuente']!.clear();
                                              origen = o;
                                            })),
                                    if (origen == OrigenSuelo.modelo) ...[
                                      const Text(
                                          'Registra estimaciones con su fuente. Para copiar textura o pH incluye el modelo y la profundidad. El carbono orgánico y la materia orgánica son datos distintos.'),
                                      if (lote != null)
                                        OutlinedButton.icon(
                                            onPressed: relieve,
                                            icon: const Icon(Icons.terrain),
                                            label: const Text(
                                                'Estimar elevación y pendiente')),
                                      if (automatico)
                                        TextButton(
                                            onPressed: () =>
                                                setState(limpiarModelo),
                                            child: const Text(
                                                'Quitar relieve y usar otra fuente'))
                                    ],
                                    if (origen == OrigenSuelo.laboratorio)
                                      const Text(
                                          'Copia los resultados del informe con sus unidades. Puedes adjuntar una foto al final.'),
                                    campo(
                                        'fuente',
                                        switch (origen) {
                                          OrigenSuelo.campo =>
                                            'Método de observación (opcional)',
                                          OrigenSuelo.laboratorio =>
                                            'Laboratorio e informe',
                                          OrigenSuelo.modelo =>
                                            'Modelo, año y resolución'
                                        }),
                                    for (final e in camposSuelo.entries)
                                      if (visibles.contains(e.key))
                                        campo(e.key, e.value),
                                    TextButton.icon(
                                        icon: const Icon(
                                            Icons.add_a_photo_outlined),
                                        label: Text(foto == null
                                            ? 'Adjuntar foto privada'
                                            : 'Cambiar foto'),
                                        onPressed: () async {
                                          final bytes =
                                              await capturar<Uint8List>(
                                                  context, 'foto');
                                          if (!mounted || bytes == null) return;
                                          setState(() {
                                            if (bytes.isEmpty ||
                                                bytes.length > 6000000) {
                                              error =
                                                  'Elige una foto de hasta 6 MB.';
                                              return;
                                            }
                                            foto = bytes;
                                            error = '';
                                          });
                                        }),
                                    if (foto != null) ...[
                                      Image.memory(foto!,
                                          height: 110,
                                          cacheHeight: 260,
                                          errorBuilder: (_, e, s) =>
                                              const Text('Imagen ilegible')),
                                      TextButton(
                                          onPressed: () =>
                                              setState(() => foto = null),
                                          child: const Text('Quitar foto'))
                                    ],
                                    if (ocupado)
                                      const LinearProgressIndicator(),
                                    if (error.isNotEmpty)
                                      Semantics(
                                          liveRegion: true,
                                          child: Text(error,
                                              style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .error))),
                                    FilledButton(
                                        onPressed: ocupado ? null : guardar,
                                        child: const Text('Guardar registro'))
                                  ]))))))));
}
