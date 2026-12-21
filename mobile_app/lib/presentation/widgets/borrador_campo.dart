import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/borradores.dart';
import '../../data/services/captura_campo.dart';

mixin BorradorCampo<T extends StatefulWidget> on State<T> {
  Borradores? _repo;
  String? _clave;
  bool _leyendo = false;
  bool _escrito = false;
  bool recuperado = false;
  String? avisoBorrador;
  Map<String, TextEditingController> _campos = {};
  Map<String, String> extras() => {};
  void aplicarExtras(Map<String, String> datos) {}
  void separarBorrador() {
    for (final c in _campos.values) {
      c.removeListener(anotar);
    }
    _campos = {};
    _clave = null;
    _escrito = false;
    recuperado = false;
    avisoBorrador = null;
  }

  Future<void> recuperar(
      String clave, Map<String, TextEditingController> campos) async {
    separarBorrador();
    _clave = clave;
    _campos = campos;
    final repo = _repo = Borradores(context.read<CapturaCampo>().db);
    for (final c in campos.values) {
      c.addListener(anotar);
    }
    try {
      final datos = await repo.leer(clave);
      if (!mounted || _escrito || datos.isEmpty || _clave != clave) return;
      _leyendo = true;
      setState(() {
        for (final campo in campos.entries) {
          if (datos.containsKey(campo.key)) {
            campo.value.text = datos[campo.key]!;
          }
        }
        aplicarExtras(datos);
        recuperado = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() => avisoBorrador = 'No se pudo recuperar el borrador.');
      }
    } finally {
      _leyendo = false;
    }
  }

  void anotar() {
    final clave = _clave;
    if (_leyendo || clave == null || !mounted) return;
    _escrito = true;
    final datos = {
      for (final r in _campos.entries) r.key: r.value.text,
      ...extras()
    };
    _repo!.guardar(clave, datos).catchError((Object _) {
      if (mounted && avisoBorrador == null) {
        setState(() => avisoBorrador =
            'No se pudo guardar el borrador. Revisa el espacio disponible.');
      }
    });
  }

  Widget get aviso => avisoBorrador != null
      ? Text(avisoBorrador!,
          style: TextStyle(color: Theme.of(context).colorScheme.error))
      : recuperado
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text(
                  'Borrador recuperado. Revisa la fecha y las cantidades.'))
          : const SizedBox.shrink();
}

Future<String?> buscarEnLista(
    BuildContext context, String titulo, Map<String, String> opciones) {
  String q = '';
  return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (c) => StatefulBuilder(builder: (c, cambio) {
            final resultados = opciones.entries
                .where((v) => v.value.toLowerCase().contains(q))
                .toList();
            return Padding(
                padding:
                    EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
                child: ConstrainedBox(
                    constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(c).height * .66,
                        maxWidth: 620),
                    child: Column(children: [
                      Padding(
                          padding: const EdgeInsets.all(12),
                          child: TextField(
                              autofocus: true,
                              onChanged: (v) =>
                                  cambio(() => q = v.trim().toLowerCase()),
                              decoration: InputDecoration(
                                  labelText: titulo,
                                  prefixIcon: const Icon(Icons.search)))),
                      Expanded(
                          child: resultados.isEmpty
                              ? const Center(child: Text('Sin coincidencias'))
                              : ListView.builder(
                                  itemCount: resultados.length,
                                  itemBuilder: (_, i) => ListTile(
                                      title: Text(resultados[i].value),
                                      onTap: () =>
                                          Navigator.pop(c, resultados[i].key))))
                    ])));
          }));
}
