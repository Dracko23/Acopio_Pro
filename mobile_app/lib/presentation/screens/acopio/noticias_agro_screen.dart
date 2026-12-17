import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/services/noticias_agro_service.dart';
import '../../../domain/models/noticia_agro_model.dart';
import '../ecosistema/comunidad_rural_screen.dart';

class NoticiasAgroScreen extends StatefulWidget {
  const NoticiasAgroScreen({super.key, required this.service});

  final NoticiasAgroService service;

  @override
  State<NoticiasAgroScreen> createState() => _NoticiasAgroScreenState();
}

class _NoticiasAgroScreenState extends State<NoticiasAgroScreen> {
  late Future<NoticiasAgroResultado> _carga;
  bool _comunidad = false;

  @override
  void initState() {
    super.initState();
    _carga = widget.service.cargarNoticias();
  }

  void _actualizar() =>
      setState(() => _carga = widget.service.cargarNoticias());

  @override
  Widget build(BuildContext context) {
    if (_comunidad) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F8F6),
        appBar: AppBar(
          title: const Text('Comunidad rural'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => _comunidad = false),
          ),
        ),
        body: const ComunidadRuralScreen(),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      body: FutureBuilder<NoticiasAgroResultado>(
        future: _carga,
        builder: (context, snapshot) {
          final result = snapshot.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              Row(children: [
                const Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Noticias Agro',
                            style: TextStyle(
                                fontSize: 21, fontWeight: FontWeight.w800)),
                        Text('Actualidad para el campo boliviano',
                            style: TextStyle(color: Color(0xFF5A6B75))),
                      ]),
                ),
                IconButton.filledTonal(
                  tooltip: 'Actualizar noticias',
                  onPressed: snapshot.connectionState == ConnectionState.waiting
                      ? null
                      : _actualizar,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ]),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => setState(() => _comunidad = true),
                icon: const Icon(Icons.groups_2_outlined),
                label: const Text('Publicaciones de la comunidad local'),
              ),
              const SizedBox(height: 8),
              if (snapshot.connectionState == ConnectionState.waiting &&
                  result == null)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError && result == null)
                _sinNoticias(snapshot.error.toString())
              else if (result != null) ...[
                Text(
                  result.desdeCache
                      ? 'Sin señal · mostrando lo último guardado'
                      : 'Actualizado ${DateFormat('dd/MM · HH:mm').format((result.actualizadoUtc ?? DateTime.now()).toLocal())}',
                  style:
                      const TextStyle(color: Color(0xFF5A6B75), fontSize: 12),
                ),
                const SizedBox(height: 10),
                for (final item in result.noticias) _noticiaCard(item),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _sinNoticias(String error) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE3E8E4)),
            borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.wifi_off_rounded, color: Color(0xFF5A6B75)),
          const SizedBox(height: 8),
          const Text('Aún no hay noticias guardadas',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Conéctate a internet y toca “Actualizar noticias”.'),
          const SizedBox(height: 10),
          Text(error,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFF5A6B75))),
        ]),
      );

  Widget _noticiaCard(NoticiaAgroModel item) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFE3E8E4)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFEAF1EC),
            child: Icon(Icons.agriculture_outlined, color: Color(0xFF17324A)),
          ),
          title: Text(item.titulo,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text([
            item.fuente,
            if (item.publicadaUtc != null)
              DateFormat('dd/MM/yyyy').format(item.publicadaUtc!.toLocal()),
          ].join(' · ')),
          trailing: const Icon(Icons.open_in_new_rounded, size: 18),
          onTap: () {
            final uri = Uri.tryParse(item.url);
            if (uri != null) {
              launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
        ),
      );
}
