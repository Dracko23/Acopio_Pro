import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/captura_campo.dart';
import '../../data/services/clima_service.dart';
import '../../data/services/territorio.dart';
import '../widgets/captura_campo.dart';

class TiempoCampo extends StatefulWidget {
  const TiempoCampo(this.servicio, this.inicio, {super.key});
  final ClimaService servicio;
  final String inicio;
  @override
  State<TiempoCampo> createState() => _TiempoState();
}

class _TiempoState extends State<TiempoCampo> {
  final sitios = {...ClimaService.municipios};
  late String actual;
  late Future<({Map<String, dynamic> datos, DateTime guardado, bool cache})>
      consulta;
  @override
  void initState() {
    super.initState();
    actual = sitios.containsKey(widget.inicio) ? widget.inicio : '';
    if (actual.isNotEmpty) cargar();
    Territorio(context.read<CapturaCampo>().db).lugares().then((lista) {
      if (mounted) {
        setState(() {
          for (final p in lista) {
            sitios['${p.tipo} · ${p.nombre}'] = (lat: p.lat, lon: p.lon);
          }
        });
      }
    });
  }

  void cargar() {
    final p = sitios[actual]!;
    consulta = widget.servicio.pronostico(p.lat, p.lon, lugar: actual);
  }

  @override
  Widget build(BuildContext c) =>
      ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
            key: ValueKey(actual),
            isExpanded: true,
            initialValue: actual.isEmpty ? null : actual,
            decoration:
                const InputDecoration(labelText: 'Comunidad o lugar guardado'),
            items: [
              for (final nombre in sitios.keys)
                DropdownMenuItem(
                    value: nombre,
                    child: Text(nombre, overflow: TextOverflow.ellipsis))
            ],
            onChanged: (n) => setState(() {
                  actual = n!;
                  cargar();
                })),
        Wrap(children: [
          TextButton.icon(
              onPressed: () async {
                final ok = await showDialog<bool>(
                    context: c,
                    builder: (ctx) => AlertDialog(
                            title: const Text('Consultar el tiempo aquí'),
                            content: const Text(
                                'Se enviará tu ubicación aproximada a Open-Meteo para esta consulta.'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Cancelar')),
                              FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Continuar'))
                            ]));
                if (ok != true || !c.mounted) return;
                final p = posicion(await capturar<String>(c, 'gps') ?? '');
                if (mounted && p != null) {
                  setState(() {
                    actual = 'Ubicación actual';
                    sitios[actual] = p;
                    cargar();
                  });
                }
              },
              icon: const Icon(Icons.my_location),
              label: const Text('Usar GPS')),
          TextButton.icon(
              onPressed: actual.isEmpty ? null : () => setState(cargar),
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar'))
        ]),
        const Text('Puedes guardar más lugares en Mapa de campo.'),
        TextButton.icon(
            icon: const Icon(Icons.history),
            label: const Text('Consultas recientes'),
            onPressed: () async {
              final lista = await widget.servicio.historial();
              if (!c.mounted) return;
              await showModalBottomSheet<void>(
                  context: c,
                  showDragHandle: true,
                  builder: (_) => SafeArea(
                          child: ListView(shrinkWrap: true, children: [
                        if (lista.isEmpty)
                          const ListTile(
                              title:
                                  Text('Todavía no hay consultas guardadas.')),
                        for (final t in lista)
                          ListTile(
                              leading: const Icon(Icons.cloud_outlined),
                              title: Text(t))
                      ])));
            }),
        const SizedBox(height: 10),
        if (actual.isEmpty)
          const Text('Selecciona una comunidad para ver su pronóstico.')
        else
          FutureBuilder(
              key: ValueKey(consulta),
              future: consulta,
              builder: (ctx, s) {
                if (s.hasError) {
                  return const Card(
                      child: Padding(
                          padding: EdgeInsets.all(18),
                          child: Text(
                              'No hay pronóstico guardado para este lugar. Revisa tu conexión y toca Actualizar.')));
                }
                if (!s.hasData) return const LinearProgressIndicator();
                final d = s.data!, datos = d.datos;
                final a = datos['current'],
                    hora = datos['hourly'],
                    dia = datos['daily'];
                String v(dynamic mapa, String k, int i) {
                  final l = mapa[k];
                  return l is List && i < l.length && l[i] != null
                      ? '${l[i]}'
                      : '—';
                }

                final antiguas =
                    DateTime.now().difference(d.guardado).inMinutes;
                final vencida = d.cache && (antiguas >= 360 || antiguas < 0);
                final ahora = d.cache
                    ? DateFormat("yyyy-MM-dd'T'HH:mm").format(DateTime.now())
                    : a['time'].toString();
                final indices = [
                  for (final (i, h) in (hora['time'] as List).indexed)
                    if (h.toString().compareTo(ahora) >= 0) i
                ].take(24);
                final fecha = ahora.split('T').first;
                if (vencida) {
                  return Card(
                      child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Pronóstico vencido · $actual',
                                    style: Theme.of(ctx).textTheme.titleMedium),
                                Text(
                                    'Open-Meteo · ${DateFormat("dd/MM HH:mm").format(d.guardado)} · ${antiguas < 0 ? "Revisa la hora del teléfono" : "Hace ${antiguas ~/ 60} h"}'),
                                const Text(
                                    'Sin información reciente. Vuelve a actualizar cuando tengas señal.'),
                              ])));
                }
                return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                          color: LactoColors.azulTinta,
                          child: DefaultTextStyle(
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 1.5),
                              child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            'Open-Meteo · ${d.cache ? 'Copia guardada' : 'Actualizado'} · ${DateFormat('dd/MM HH:mm').format(d.guardado)}'),
                                        if (d.cache)
                                          Text(
                                              'Hace $antiguas min · puede haber cambios'),
                                        Row(children: [
                                          Expanded(
                                              child: Text(
                                                  "${a['temperature_2m'] ?? '—'}°C",
                                                  style: const TextStyle(
                                                      fontSize: 34,
                                                      fontWeight:
                                                          FontWeight.bold))),
                                          Icon(
                                              (a['precipitation'] ?? 0) > 0
                                                  ? Icons.water_drop
                                                  : Icons.thermostat,
                                              color: LactoColors.maiz,
                                              size: 38)
                                        ]),
                                        Text(
                                            "Humedad ${a['relative_humidity_2m'] ?? '—'}% · Lluvia ${a['precipitation'] ?? '—'} mm"),
                                        Text(
                                            "Viento ${a['wind_speed_10m'] ?? '—'} km/h · Ráfagas ${a['wind_gusts_10m'] ?? '—'} km/h")
                                      ])))),
                      const SizedBox(height: 14),
                      Text('Lluvia por hora',
                          style: Theme.of(c).textTheme.titleMedium),
                      SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(children: [
                            for (final i in indices)
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(4, 8, 16, 12),
                                  child: Column(children: [
                                    Text(v(hora, 'time', i).split('T').last),
                                    Text("${v(hora, 'temperature_2m', i)}°"),
                                    SizedBox(
                                        width: 14,
                                        height: 52,
                                        child: RotatedBox(
                                            quarterTurns: 3,
                                            child: LinearProgressIndicator(
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                value: ((double.tryParse(v(
                                                                hora,
                                                                'precipitation_probability',
                                                                i)) ??
                                                            0) /
                                                        100)
                                                    .clamp(0, 1)))),
                                    Text(
                                        "${v(hora, 'precipitation_probability', i)}%"),
                                    Text("${v(hora, 'precipitation', i)} mm")
                                  ]))
                          ])),
                      if (indices.isNotEmpty)
                        Text(
                            "Suelo · ${v(hora, 'soil_temperature_0cm', indices.first)} °C en superficie · ${v(hora, 'soil_moisture_0_to_1cm', indices.first)} m³/m³ de humedad a 0–1 cm"),
                      const SizedBox(height: 16),
                      Text('Pronóstico semanal',
                          style: Theme.of(c).textTheme.titleLarge),
                      for (final (i, t) in (dia['time'] as List).indexed)
                        if (t.toString().compareTo(fecha) >= 0)
                          ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.thermostat_outlined),
                              title: Text(
                                  "${t.toString().split('-').reversed.take(2).join('/')} · ${v(dia, 'temperature_2m_min', i)}° a ${v(dia, 'temperature_2m_max', i)}°"),
                              subtitle: Text(
                                  "Lluvia ${v(dia, 'precipitation_probability_max', i)}% · ${v(dia, 'precipitation_sum', i)} mm\nSol ${v(dia, 'sunrise', i).split('T').last} – ${v(dia, 'sunset', i).split('T').last}")),
                      if ((dia['time'] as List)
                              .first
                              .toString()
                              .compareTo(fecha) <
                          0)
                        Text(
                            "Día anterior · estimación del modelo · ${v(dia, 'precipitation_sum', 0)} mm"),
                    ]);
              }),
        const Divider(),
        ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.open_in_new),
            title: const Text('Avisos oficiales del SENAMHI'),
            subtitle: const Text(
                'Consultar la fuente en Bolivia. Los reportes de Comunidad son testimonios locales.'),
            onTap: () async {
              try {
                if (await launchUrl(Uri.https('senamhi.gob.bo', '/'),
                    mode: LaunchMode.externalApplication)) {
                  return;
                }
              } catch (_) {}
              if (c.mounted) {
                ScaffoldMessenger.of(c).showSnackBar(const SnackBar(
                    content: Text('Consulta senamhi.gob.bo con conexión.')));
              }
            })
      ]);
}
