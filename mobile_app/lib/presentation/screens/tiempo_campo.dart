import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/captura_campo.dart';
import '../../data/services/clima_service.dart';
import '../../data/services/historico_clima.dart';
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
    actual = sitios.containsKey(widget.inicio)
        ? widget.inicio
        : ClimaService.municipios.keys.first;
    cargar();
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
              label: const Text('Actualizar')),
          if (actual.isNotEmpty)
            TextButton.icon(
                icon: const Icon(Icons.bar_chart_outlined),
                label: const Text('Comparar años'),
                onPressed: () => Navigator.push(
                    c,
                    MaterialPageRoute(
                        builder: (_) => HistoricoCampo(
                            widget.servicio, actual, sitios[actual]!))))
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
                  final detalle = s.error is ClimaServiceException
                      ? (s.error as ClimaServiceException).message
                      : 'No hay pronóstico guardado para este lugar. Revisa tu conexión y toca Reintentar carga.';
                  return Card(
                      child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Icon(Icons.cloud_off_rounded,
                                      color: Theme.of(ctx).colorScheme.error),
                                  const SizedBox(width: 8),
                                  Expanded(
                                      child: Text(
                                          'No se pudo cargar el pronóstico',
                                          style: Theme.of(ctx)
                                              .textTheme
                                              .titleMedium)),
                                ]),
                                const SizedBox(height: 8),
                                Text(detalle),
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  key: const Key('btn_reintentar_clima'),
                                  onPressed: () => setState(cargar),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Reintentar carga'),
                                ),
                              ])));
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
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  key: const Key('btn_reintentar_clima'),
                                  onPressed: () => setState(cargar),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Reintentar carga'),
                                ),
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
                                        if (a['apparent_temperature'] is num)
                                          Text(
                                              "Sensación térmica ${a['apparent_temperature']} °C"),
                                        Text(
                                            "Humedad ${a['relative_humidity_2m'] ?? '—'}% · Lluvia ${a['precipitation'] ?? '—'} mm"),
                                        Text(
                                            "Viento ${a['wind_speed_10m'] ?? '—'} km/h · Ráfagas ${a['wind_gusts_10m'] ?? '—'} km/h")
                                      ])))),
                      const SizedBox(height: 14),
                      const Text(
                          'Pronóstico de Open-Meteo · modelos de resolución variable. Los valores pueden cambiar.'),
                      const SizedBox(height: 8),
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
                              subtitle: Text([
                                "Lluvia ${v(dia, 'precipitation_probability_max', i)}% · ${v(dia, 'precipitation_sum', i)} mm",
                                "Sol ${v(dia, 'sunrise', i).split('T').last} – ${v(dia, 'sunset', i).split('T').last}",
                                if (v(dia, 'uv_index_max', i) != '—')
                                  "Índice UV máximo ${v(dia, 'uv_index_max', i)}",
                                if (v(dia, 'shortwave_radiation_sum', i) != '—')
                                  "Radiación solar ${v(dia, 'shortwave_radiation_sum', i)} MJ/m²",
                                if (v(dia, 'et0_fao_evapotranspiration', i) !=
                                    '—')
                                  "Evapotranspiración estimada ${v(dia, 'et0_fao_evapotranspiration', i)} mm"
                              ].join('\n'))),
                      if ((dia['time'] as List).isNotEmpty &&
                          (dia['time'] as List)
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

/// Los datos del archivo requieren una acción expresa. Abrir esta pantalla
/// únicamente busca la última copia de esta ubicación.
class HistoricoCampo extends StatefulWidget {
  const HistoricoCampo(this.servicio, this.lugar, this.punto, {super.key});
  final ClimaService servicio;
  final String lugar;
  final Coordenada punto;

  @override
  State<HistoricoCampo> createState() => _HistoricoCampoState();
}

class _HistoricoCampoState extends State<HistoricoCampo> {
  static const meses = [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic'
  ];
  SerieClima? serie;
  bool cargando = true, descargando = false, guardado = true;
  int cantidad = 2;

  String? error;

  @override
  void initState() {
    super.initState();
    final p = widget.punto;
    widget.servicio.historicoGuardado(p.lat, p.lon).then((datos) {
      if (mounted) {
        setState(() {
          serie = datos;
          cantidad = datos?.anios.length ?? 2;
          cargando = false;
        });
      }
    }).catchError((Object e) {
      if (mounted) {
        setState(() {
          error = 'No se pudo abrir esta ubicación.';
          cargando = false;
        });
      }
    });
  }

  Future<void> descargar() async {
    if (cargando || descargando) return;
    setState(() {
      descargando = true;
      error = null;
    });
    try {
      final p = widget.punto;
      final datos =
          await widget.servicio.historico(p.lat, p.lon, anios: cantidad);
      if (mounted) {
        setState(() {
          serie = datos;
          guardado = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e is ClimaServiceException
              ? e.message
              : 'No se pudo consultar esta zona.';
          guardado = true;
        });
      }
    } finally {
      if (mounted) {
        setState(() => descargando = false);
      }
    }
  }

  String numero(double d) => d.toStringAsFixed(1).replaceFirst('.', ',');
  String fecha(MesClima d, int dia) =>
      '$dia de ${meses[d.mes - 1].toLowerCase()}';
  String etiqueta(AnioClima a, int i) {
    final m = a.meses[i];
    return '${a.anio} · ${numero(m.lluvia)} mm · ${numero(m.media)} °C';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context), color = tema.colorScheme;
    final lista = serie?.anios ?? <AnioClima>[];
    final techo = lista.fold<double>(
        0, (max, a) => a.lluvioso.lluvia > max ? a.lluvioso.lluvia : max);
    return Scaffold(
        appBar: AppBar(title: const Text('Comparar años')),
        body: SafeArea(
            child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
                        children: [
                          Text(widget.lugar,
                              style: tema.textTheme.headlineSmall),
                          const SizedBox(height: 6),
                          const Text(
                              'Reanálisis ERA5 de ECMWF vía Open-Meteo · celdas de 0,25°. Estimaciones regionales para años completos en horario boliviano.'),
                          const SizedBox(height: 14),
                          if (cargando)
                            const LinearProgressIndicator()
                          else ...[
                            Wrap(spacing: 8, runSpacing: 4, children: [
                              for (int n = 2; n <= 5; n++)
                                ChoiceChip(
                                    label: Text('$n años'),
                                    selected: cantidad == n,
                                    onSelected: descargando
                                        ? null
                                        : (_) => setState(() => cantidad = n))
                            ]),
                            const SizedBox(height: 10),
                            FilledButton.icon(
                                onPressed: descargando ? null : descargar,
                                icon: const Icon(Icons.cloud_download_outlined),
                                label: Text(descargando
                                    ? 'Descargando…'
                                    : 'Consultar $cantidad años')),
                            const Text(
                                'Al consultar se envía la ubicación aproximada a Open-Meteo. El último resumen de esta zona se guarda en el teléfono.'),
                            if (descargando) const LinearProgressIndicator(),
                          ],
                          if (error != null)
                            Semantics(
                                liveRegion: true,
                                child: Text(error!,
                                    style: TextStyle(color: color.error))),
                          if (lista.isNotEmpty) ...[
                            const Divider(height: 30),
                            Text('${lista.first.anio} a ${lista.last.anio}',
                                style: tema.textTheme.titleLarge),
                            Text(
                                '${guardado ? "Copia guardada" : "Actualizado"} · ${DateFormat("dd/MM/yyyy HH:mm").format(serie!.consulta.toLocal())}'),
                            for (final a in lista)
                              Card(
                                  child: ExpansionTile(
                                      tilePadding: const EdgeInsets.symmetric(
                                          horizontal: 14),
                                      title: Text(
                                          '${a.anio} · ${numero(a.lluvia)} mm'),
                                      subtitle: Text(
                                          'Media ${numero(a.media)} °C${a.lluvia > 0 ? " · Mayor lluvia en ${meses[a.lluvioso.mes - 1].toLowerCase()}" : ""}'),
                                      childrenPadding:
                                          const EdgeInsets.fromLTRB(
                                              14, 0, 14, 14),
                                      expandedCrossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(
                                        'Máxima de ${numero(a.calido.maxima)} °C el ${fecha(a.calido, a.calido.diaCalido)}'),
                                    Text(
                                        'Mínima de ${numero(a.frio.minima)} °C el ${fecha(a.frio, a.frio.diaFrio)}')
                                  ])),
                            const SizedBox(height: 12),
                            Text('Lluvia y temperatura por mes',
                                style: tema.textTheme.titleLarge),
                            const Text(
                                'Las barras comparan lluvia acumulada. Cada fila muestra también la temperatura media. Toca un mes para consultar sus extremos.'),
                            for (int i = 0; i < 12; i++)
                              ExpansionTile(
                                  key: ValueKey('${lista.first.anio}-$i'),
                                  tilePadding: EdgeInsets.zero,
                                  maintainState: false,
                                  title: Text(meses[i],
                                      style: tema.textTheme.titleMedium),
                                  subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        for (final a in lista) ...[
                                          Text(etiqueta(a, i)),
                                          ExcludeSemantics(
                                              child: LinearProgressIndicator(
                                                  value: techo > 0
                                                      ? a.meses[i].lluvia /
                                                          techo
                                                      : 0,
                                                  minHeight: 8,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  color: a == lista.last
                                                      ? color.primary
                                                      : color.secondary,
                                                  backgroundColor: color
                                                      .surfaceContainerHighest)),
                                          const SizedBox(height: 6),
                                        ]
                                      ]),
                                  expandedCrossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    for (final a in lista)
                                      Text(
                                          '${a.anio} · ${numero(a.meses[i].minima)} a ${numero(a.meses[i].maxima)} °C')
                                  ])
                          ],
                          const SizedBox(height: 16),
                          const Text(
                              'Datos de Open-Meteo bajo CC BY 4.0. Promedios diarios y acumulados mensuales calculados en el teléfono. La lluvia y la temperatura de tu parcela pueden ser distintas.'),
                          TextButton.icon(
                              onPressed: () async {
                                bool ok = false;
                                try {
                                  ok = await launchUrl(
                                      Uri.https('open-meteo.com',
                                          '/en/docs/historical-weather-api'),
                                      mode: LaunchMode.externalApplication);
                                } catch (_) {
                                  ok = false;
                                }
                                if (!ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Consulta open-meteo.com con conexión.')));
                                }
                              },
                              icon: const Icon(Icons.open_in_new),
                              label: const Text('Fuente y metodología'))
                        ])))));
  }
}
