import 'package:lactoruta_tarija/presentation/widgets/vaca_campo.dart';
import '../../widgets/borrador_campo.dart';
import '../../widgets/qr_animal_widgets.dart';
import '../../../domain/usecases/ganaderia/ficha_campo.dart';
import '../../widgets/captura_campo.dart';
import '../../bloc/cuaderno_cubit.dart';
import '../../../data/services/comprobante_pdf_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'productor_ordeno_screen.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 1 (Tab 3): Hato individual, razas, producción opcional e historial sanitario.
class ProductorHatoScreen extends StatefulWidget {
  const ProductorHatoScreen({
    super.key,
    this.soloSanidad = false,
    this.nombreFinca = 'Mi finca',
  });

  final bool soloSanidad;
  final String nombreFinca;
  @override
  State<ProductorHatoScreen> createState() => _HatoState();
}

class _HatoState extends State<ProductorHatoScreen> {
  bool get soloSanidad => widget.soloSanidad;
  String buscar = '';
  final filtro = TextEditingController();
  @override
  void dispose() {
    filtro.dispose();
    super.dispose();
  }

  Future<void> identificar(String finca, List<AnimalHatoModel> animales) async {
    final entrada = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (c) => SafeArea(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final (metodo, nombre, ico) in [
                ('qr', 'Leer QR del animal', Icons.qr_code_scanner),
                ('ocr', 'Fotografiar arete', Icons.add_a_photo_outlined),
                ('manual', 'Escribir código', Icons.keyboard_alt_outlined)
              ])
                ListTile(
                    leading: Icon(ico),
                    title: Text(nombre),
                    onTap: () => Navigator.pop(c, metodo))
            ])));
    if (entrada == null || !mounted) return;
    if (entrada == 'qr') {
      final lectura = await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (_) => const EscanerQrScreen(
            titulo: 'Escanear QR del animal',
            subtitulo:
                'Enfoca la etiqueta QR del animal o escribe el número de arete abajo.',
          ),
        ),
      );
      if (!mounted || lectura == null || lectura.trim().isEmpty) return;
      final encontrado = identificarArete(animales, finca, lectura);
      if (encontrado != null) {
        HapticFeedback.mediumImpact();
        setState(() {
          filtro.text = encontrado.codigoIdentificacion;
          buscar = filtro.text.toLowerCase();
        });
        await mostrarFichaAnimalRapida(
          context,
          animal: encontrado,
          nombreFinca: widget.nombreFinca,
          onAnotarOrdeno: () {
            if (finca.isNotEmpty) {
              abrirFormularioOrdeno(context, finca);
            }
          },
          onAgregarObservacion: () => registrarNota(encontrado),
          onVerHistorial: () => historial(encontrado),
          onVerQr: () => mostrarModalQrAnimal(
            context,
            animal: encontrado,
            nombreFinca: widget.nombreFinca,
            hatoCompleto: animales,
          ),
        );
      } else {
        final todos = context.read<GestionGanaderaBloc>().state.animales;
        final parsed = CodigoQrLactoRuta.parsear(lectura);
        final deOtraFinca = parsed != null &&
            parsed.tipo == 'animal' &&
            todos.any((a) => a.id == parsed.id && a.productorId != finca);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(deOtraFinca
                ? 'Este código QR pertenece a otra finca y no puede abrirse desde ${widget.nombreFinca}.'
                : 'No encontramos un animal con ese QR o arete en ${widget.nombreFinca}.'),
          ),
        );
      }
      return;
    }

    final lectura = entrada == 'manual'
        ? filtro.text
        : await capturar<String>(context, entrada);
    if (!mounted || lectura == null) return;
    final sugerida = lectura.trim();
    var valor = sugerida;
    final ok = await showDialog<AnimalHatoModel>(
        context: context,
        builder: (c) => StatefulBuilder(builder: (c, cambiar) {
              final animal = identificarArete(animales, finca, valor);
              return AlertDialog(
                  scrollable: true,
                  title: const Text('Confirmar arete'),
                  content: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextFormField(
                        initialValue: sugerida,
                        decoration: const InputDecoration(
                            labelText: 'Código del arete'),
                        onChanged: (v) => cambiar(() => valor = v)),
                    const SizedBox(height: 14),
                    Text(animal == null
                        ? 'Escribe el código exacto. Debe corresponder a un solo animal de esta finca.'
                        : '${animal.nombre} · ${animal.codigoIdentificacion} · ${animal.raza}')
                  ]),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c),
                        child: const Text('Cancelar')),
                    FilledButton(
                        onPressed: animal == null
                            ? null
                            : () => Navigator.pop(c, animal),
                        child: const Text('Confirmar animal'))
                  ]);
            }));
    if (ok != null &&
        mounted &&
        context.read<GestionGanaderaBloc>().state.productorActivoId == finca) {
      setState(() {
        filtro.text = ok.codigoIdentificacion;
        buscar = filtro.text.toLowerCase();
      });
      await historial(ok);
    }
  }

  Future<bool> registrarNota(AnimalHatoModel a) async {
    final repo = context.read<CuadernoCubit>().repo;
    String texto = '';
    Uint8List? imagen;
    bool guardando = false;
    String? error;
    return await showDialog<bool>(
            context: context,
            builder: (c) => StatefulBuilder(
                builder: (c, actualizar) => AlertDialog(
                        scrollable: true,
                        title: const Text('Nota para el técnico'),
                        content:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          const Text(
                              'Describe lo que observaste. La nota y su foto quedan en este teléfono.'),
                          TextField(
                              maxLength: 500,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                  labelText: 'Observación'),
                              onChanged: (x) => texto = x),
                          if (imagen != null)
                            Image.memory(imagen!, height: 110, cacheWidth: 260),
                          TextButton.icon(
                              onPressed: guardando
                                  ? null
                                  : () async {
                                      final foto =
                                          await capturar<Uint8List>(c, 'foto');
                                      if (c.mounted && foto != null) {
                                        actualizar(() => imagen = foto);
                                      }
                                    },
                              icon: const Icon(Icons.camera_alt_outlined),
                              label: Text(imagen == null
                                  ? 'Adjuntar foto'
                                  : 'Cambiar foto')),
                          if (error != null) Text(error!)
                        ]),
                        actions: [
                          TextButton(
                              onPressed: guardando
                                  ? null
                                  : () => Navigator.pop(c, false),
                              child: const Text('Cancelar')),
                          FilledButton(
                              onPressed: guardando
                                  ? null
                                  : () async {
                                      if (texto.trim().isEmpty) {
                                        actualizar(() =>
                                            error = 'Escribe una observación.');
                                        return;
                                      }
                                      actualizar(() => guardando = true);
                                      try {
                                        await repo.guardarNotaAnimal(
                                            a.productorId, a.id, texto, imagen);
                                        if (c.mounted) Navigator.pop(c, true);
                                      } catch (_) {
                                        if (c.mounted) {
                                          actualizar(() {
                                            guardando = false;
                                            error =
                                                'Revisa el espacio disponible e intenta otra vez.';
                                          });
                                        }
                                      }
                                    },
                              child: const Text('Guardar nota'))
                        ]))) ??
        false;
  }

  Future<void> historial(AnimalHatoModel a) async {
    final repo = context.read<CuadernoCubit>().repo;
    final lista = await repo.historial(a.id);
    var notas = await repo.notasAnimal(a.productorId, a.id);
    final hoy = DateTime.now();
    Widget resumen(int dias) {
      final r = produccionAnimal(lista, hoy, dias);
      final previo = produccionAnimal(lista, hoy, dias, desfase: dias);
      return Expanded(
          child: Card(
              child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$dias días',
                            style: Theme.of(context).textTheme.titleSmall),
                        Text(
                            r.cantidad == 0
                                ? 'Sin datos'
                                : '${r.litros.toStringAsFixed(1)} L',
                            style: Theme.of(context).textTheme.titleLarge),
                        Text('${r.cantidad} mediciones'),
                        if (r.cantidad == dias && previo.cantidad == dias)
                          Text('Antes · ${previo.litros.toStringAsFixed(1)} L')
                      ]))));
    }

    if (!mounted) return;
    await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (ctx) {
          String valor = '';
          String? error;
          DateTime dia = DateTime.now();
          bool busy = false;
          return StatefulBuilder(
              builder: (c, update) => SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                      16, 0, 16, 24 + MediaQuery.viewInsetsOf(c).bottom),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(a.nombre, style: Theme.of(c).textTheme.titleLarge),
                        const Text(
                            'Control individual de leche. Este dato no se suma al ordeño de la finca.'),
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [resumen(7), resumen(30)]),
                        const Text(
                            'Los días sin medición quedan fuera de la suma.'),
                        OutlinedButton.icon(
                            onPressed: () async {
                              if (await registrarNota(a)) {
                                final nuevas =
                                    await repo.notasAnimal(a.productorId, a.id);
                                if (c.mounted) {
                                  update(() => notas = nuevas);
                                }
                              }
                            },
                            icon: const Icon(Icons.add_a_photo_outlined),
                            label: const Text('Añadir nota privada')),
                        if (notas.isNotEmpty) ...[
                          const Text('Últimas observaciones privadas'),
                          SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (final nota in notas)
                                      SizedBox(
                                          width:
                                              MediaQuery.sizeOf(c).width * .42,
                                          child: Card(
                                              child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8),
                                                  child: Column(children: [
                                                    Text(DateFormat(
                                                            'dd/MM/yy HH:mm')
                                                        .format(nota.dia)),
                                                    if (nota.imagen != null)
                                                      Image.memory(nota.imagen!,
                                                          height: 110,
                                                          cacheWidth: 320),
                                                    Text(nota.texto)
                                                  ]))))
                                  ]))
                        ],
                        ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(DateFormat('dd/MM/yyyy').format(dia)),
                            trailing: const Icon(Icons.calendar_month),
                            onTap: () async {
                              final d = await showDatePicker(
                                  context: c,
                                  firstDate: a.fechaNacimientoUtc.toLocal(),
                                  lastDate: DateTime.now(),
                                  initialDate: dia);
                              if (d != null && c.mounted) update(() => dia = d);
                            }),
                        TextField(
                            key: const Key('litros_animal'),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                                labelText: 'Litros del día', errorText: error),
                            onChanged: (s) => valor = s),
                        const SizedBox(height: 12),
                        FilledButton(
                            onPressed: busy
                                ? null
                                : () async {
                                    update(() => busy = true);
                                    try {
                                      await repo.medir(
                                          a.productorId,
                                          a.id,
                                          dia,
                                          double.parse(
                                              valor.replaceAll(',', '.')));
                                      if (c.mounted) Navigator.pop(c);
                                    } catch (_) {
                                      if (c.mounted) {
                                        update(() {
                                          busy = false;
                                          error =
                                              'Revisa los litros y si ya anotaste ese día.';
                                        });
                                      }
                                    }
                                  },
                            child: const Text('Anotar producción individual')),
                        if (lista.isEmpty)
                          const Text('Sin mediciones diarias.')
                        else
                          for (final m in lista)
                            ListTile(
                                title: Text(
                                    DateFormat('dd/MM/yyyy').format(m.dia)),
                                trailing: Text('${m.litros} L')),
                      ])));
        });
  }

  Future<void> _abrirNuevoEventoSanitario(
    BuildContext context,
    AnimalHatoModel animal,
  ) async {
    final res = await showModalBottomSheet<_EventoFormResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EventoSanitarioModalForm(animal: animal),
    );

    if (res != null && context.mounted) {
      final ahora = DateTime.now().toUtc();
      context.read<GestionGanaderaBloc>().add(
            RegistrarEventoSanitarioEvent(
              animalId: animal.id,
              productorId: animal.productorId,
              tipo: res.tipo,
              fechaUtc: ahora,
              proximoEventoUtc: res.diasProximo != null && res.diasProximo! > 0
                  ? ahora.add(Duration(days: res.diasProximo!))
                  : null,
              descripcion: res.descripcion,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
      builder: (context, state) {
        final productorId = state.productorActivoId ?? '';
        final animales = state.animalesProductorActivo;
        final eventos = state.eventosProductorActivo;

        final enOrdeno = animales
            .where((a) => a.estadoProductivo == EstadoProductivoAnimal.enOrdeno)
            .length;
        final secas = animales
            .where((a) => a.estadoProductivo == EstadoProductivoAnimal.seca)
            .length;

        if (soloSanidad) {
          final eventosOrdenados = [...eventos]..sort((a, b) {
              final fechaA = a.proximoEventoUtc ?? a.fechaUtc;
              final fechaB = b.proximoEventoUtc ?? b.fechaUtc;
              return fechaA.compareTo(fechaB);
            });
          return Scaffold(
            backgroundColor: context.tono(LactoColors.fondo),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Text('Sanidad y calendario',
                    style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: context.tono(LactoColors.textoPrincipal))),
                const SizedBox(height: 4),
                Text(
                    'Registra controles realizados y fechas próximas informadas por tu responsable sanitario.',
                    style: TextStyle(
                        fontSize: 12.5,
                        color: context.tono(LactoColors.grisNeutro))),
                const SizedBox(height: 12),
                if (eventosOrdenados.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: LactoDecor.card(context),
                    child: Text(
                        animales.isEmpty
                            ? 'Todavía no hay eventos. Primero puedes registrar un animal; no hace falta completar el hato para usar el resto de la finca.'
                            : 'No hay eventos sanitarios guardados. Registra una vacuna, control o visita con los datos indicados por tu profesional.',
                        style: TextStyle(
                            fontSize: 13,
                            color: context.tono(LactoColors.grisNeutro))),
                  )
                else
                  for (final evento in eventosOrdenados)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(13),
                      decoration: LactoDecor.card(context),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.medical_services_outlined,
                                color: context.tono(LactoColors.azulTinta)),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(
                                      '${evento.tipo.etiqueta} · ${evento.animalNombre}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  Text(evento.descripcion,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: context
                                              .tono(LactoColors.grisNeutro))),
                                  const SizedBox(height: 4),
                                  Text(
                                      evento.proximoEventoUtc == null
                                          ? 'Registrado ${DateFormat('dd/MM/yyyy').format(evento.fechaUtc.toLocal())}'
                                          : 'Próximo: ${DateFormat('dd/MM/yyyy').format(evento.proximoEventoUtc!.toLocal())}',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: context
                                              .tono(LactoColors.azulTinta))),
                                ])),
                          ]),
                    ),
                if (animales.isEmpty && productorId.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => abrirNuevoAnimal(context, productorId),
                    icon: const Icon(Icons.add),
                    label: const Text('Registrar primer animal'),
                  ),
                ] else if (animales.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  const Text('Añadir evento a un animal',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  for (final animal in animales)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () =>
                            _abrirNuevoEventoSanitario(context, animal),
                        icon: const Icon(Icons.add_circle_outline),
                        label: Text(
                            '${animal.nombre} · ${animal.codigoIdentificacion}'),
                      ),
                    ),
                ],
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: context.tono(LactoColors.fondo),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: LactoDecor.card(context),
                child: Row(
                  children: [
                    Expanded(child: _stat('Total hato', '${animales.length}')),
                    Expanded(child: _stat('En ordeño', '$enOrdeno')),
                    Expanded(child: _stat('Secas', '$secas')),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                  key: const Key('fab_nuevo_animal'),
                  onPressed: productorId.isEmpty
                      ? null
                      : () => abrirNuevoAnimal(context, productorId),
                  icon: const Icon(Icons.add),
                  label: const Text('Nuevo animal')),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                  key: const Key('btn_identificar_animal'),
                  onPressed: () => identificar(productorId, animales),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Identificar animal')),
              if (animales.isNotEmpty) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                    key: const Key('btn_hoja_qr_hato'),
                    onPressed: () async {
                      try {
                        final pdf = ComprobantePdfService();
                        final bytes = await pdf.hojaQrHato(
                          animales,
                          nombreFinca: widget.nombreFinca,
                        );
                        await pdf.guardarOCompartir(
                          bytes,
                          nombreArchivo: 'hoja_qr_hato_lactoruta.pdf',
                        );
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'No se pudo exportar la hoja de QR del hato.'),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.grid_view_rounded),
                    label: const Text('Exportar hoja de QR del hato (PDF)')),
              ],
              const SizedBox(height: 10),
              TextField(
                  controller: filtro,
                  decoration: const InputDecoration(
                      labelText: 'Nombre o arete',
                      prefixIcon: Icon(Icons.search)),
                  onChanged: (v) =>
                      setState(() => buscar = v.trim().toLowerCase())),
              const SizedBox(height: 12),
              if (animales.isNotEmpty &&
                  !animales.any((a) => '${a.nombre} ${a.codigoIdentificacion}'
                      .toLowerCase()
                      .contains(buscar)))
                const Text('Sin coincidencias. Prueba otro nombre o arete.'),
              if (animales.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: LactoDecor.card(context),
                  child: Text(
                    'Aún no hay animales registrados en tu hato. Toca «Nuevo animal» para añadir tu primera vaca o vaquilla.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13.5,
                      color: context.tono(LactoColors.grisNeutro),
                    ),
                  ),
                )
              else
                for (final animal in animales.where((a) =>
                    '${a.nombre} ${a.codigoIdentificacion}'
                        .toLowerCase()
                        .contains(buscar))) ...[
                  _buildAnimalCard(
                    context,
                    animal,
                    eventos.where((e) => e.animalId == animal.id).toList(),
                    animales,
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimalCard(
    BuildContext context,
    AnimalHatoModel animal,
    List<EventoSanitarioModel> eventosAnimal,
    List<AnimalHatoModel> hatoCompleto,
  ) {
    final esOrdeno = animal.estadoProductivo == EstadoProductivoAnimal.enOrdeno;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                  backgroundColor:
                      Theme.of(context).colorScheme.secondaryContainer,
                  child: const VacaCampo()),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${animal.nombre} · ${animal.codigoIdentificacion}',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.tono(LactoColors.textoPrincipal),
                      ),
                    ),
                    Text(
                      [
                        'Raza ${animal.raza}',
                        if (animal.sexo.isNotEmpty) animal.sexo,
                        if (animal.nacimientoExacto)
                          'Nacimiento ${DateFormat('dd/MM/yyyy').format(animal.fechaNacimientoUtc.toLocal())}',
                        'Edad ${animal.edadTexto}',
                        if (animal.sexo != 'Macho')
                          '${animal.totalPartos} partos'
                      ].join(' · '),
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        color: context.tono(LactoColors.grisNeutro),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: esOrdeno
                      ? context.tono(LactoColors.verdeSuave)
                      : context.tono(LactoColors.maizSuave),
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  animal.estadoProductivo.etiqueta,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: esOrdeno
                        ? context.tono(LactoColors.verdeFuncional)
                        : context.tono(LactoColors.maizTexto),
                  ),
                ),
              ),
            ],
          ),
          if (animal.produccionIndividualLitros != null) ...[
            const SizedBox(height: 6),
            Text(
              'Producción individual registrada: ${animal.produccionIndividualLitros!.toStringAsFixed(1)} L/día',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: context.tono(LactoColors.azulTinta),
                fontFeatures: AppTheme.cifras,
              ),
            ),
          ],
          Wrap(children: [
            FotoLocal('animal:${animal.id}', 'Animal'),
            FotoLocal('arete:${animal.id}', 'Arete'),
            TextButton.icon(
                onPressed: () => historial(animal),
                icon: const Icon(Icons.insights),
                label: const Text('Producción e historial')),
            TextButton.icon(
                key: Key('btn_ver_qr_${animal.id}'),
                onPressed: () => mostrarModalQrAnimal(
                      context,
                      animal: animal,
                      nombreFinca: widget.nombreFinca,
                      hatoCompleto: hatoCompleto,
                    ),
                icon: const Icon(Icons.qr_code_2),
                label: const Text('Ver / Imprimir QR'))
          ]),
          if (eventosAnimal.isNotEmpty) ...[
            const Divider(height: 16),
            for (final ev in eventosAnimal)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${ev.tipo.etiqueta} (${DateFormat('dd/MM').format(ev.fechaUtc.toLocal())}): ${ev.descripcion}',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    color: context.tono(LactoColors.grisNeutro),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _abrirNuevoEventoSanitario(context, animal),
              icon: const Icon(Icons.medical_services_outlined, size: 17),
              label: const Text('Registrar vacuna, parto o control CMT'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 11,
            color: context.tono(LactoColors.grisNeutro),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: context.tono(LactoColors.azulTinta),
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }
}

class _AnimalFormResult {
  const _AnimalFormResult({
    required this.codigo,
    required this.nombre,
    required this.raza,
    required this.estado,
    required this.edadMeses,
    required this.fecha,
    required this.sexo,
    required this.partos,
    this.produccionIndividual,
    required this.notas,
  });

  final String codigo;
  final String nombre;
  final String raza;
  final EstadoProductivoAnimal estado;
  final int edadMeses;
  final DateTime? fecha;
  final String sexo;
  final int partos;
  final double? produccionIndividual;
  final String notas;
}

class _AnimalModalForm extends StatefulWidget {
  const _AnimalModalForm(this.finca);
  final String finca;

  @override
  State<_AnimalModalForm> createState() => _AnimalModalFormState();
}

class _AnimalModalFormState extends State<_AnimalModalForm>
    with BorradorCampo<_AnimalModalForm> {
  DateTime? fecha;
  String sexo = 'Hembra';
  String? error;
  @override
  void initState() {
    super.initState();
    recuperar('animal:${widget.finca}', {
      'codigo': _codigoCtrl,
      'nombre': _nombreCtrl,
      'edad': _edadMesesCtrl,
      'partos': _partosCtrl,
      'prod': _prodCtrl,
      'notas': _notasCtrl
    });
  }

  @override
  Map<String, String> extras() => {
        'fecha': fecha?.toIso8601String() ?? '',
        'sexo': sexo,
        'raza': _raza,
        'estado': _estado.codigo
      };
  @override
  void aplicarExtras(Map<String, String> datos) {
    fecha = DateTime.tryParse(datos['fecha'] ?? '');
    sexo = datos['sexo'] == 'Macho' ? 'Macho' : 'Hembra';
    if (_razas.contains(datos['raza'])) _raza = datos['raza']!;
    _estado = EstadoProductivoAnimal.fromCodigo(datos['estado'] ?? '');
  }

  static const _razas = ['Holstein', 'Jersey', 'Criollo', 'Pardo Suizo'];

  final _codigoCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final _edadMesesCtrl = TextEditingController();
  final _prodCtrl = TextEditingController();
  final _partosCtrl = TextEditingController(text: '0');
  final _notasCtrl = TextEditingController();
  String _raza = _razas.first;
  EstadoProductivoAnimal _estado = EstadoProductivoAnimal.enOrdeno;

  @override
  void dispose() {
    _codigoCtrl.dispose();
    _nombreCtrl.dispose();
    _edadMesesCtrl.dispose();
    _prodCtrl.dispose();
    _partosCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Registrar animal en el hato',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('animal_codigo_field'),
                    controller: _codigoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Arete *',
                      hintText: 'Ej. TJ-05',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('animal_nombre_field'),
                    controller: _nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre *',
                      hintText: 'Ej. Lucero',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _raza,
              decoration: const InputDecoration(labelText: 'Raza'),
              items: _razas
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() => _raza = v);
                  anotar();
                }
              },
            ),
            const SizedBox(height: 10),
            TextButton.icon(
                onPressed: () => leerCodigo(context, _codigoCtrl),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Leer QR del arete')),
            aviso,
            SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Hembra', label: Text('Hembra')),
                  ButtonSegment(value: 'Macho', label: Text('Macho'))
                ],
                selected: {
                  sexo
                },
                onSelectionChanged: (v) {
                  setState(() => sexo = v.first);
                  anotar();
                }),
            Wrap(children: [
              TextButton.icon(
                  icon: const Icon(Icons.event),
                  label: Text(fecha == null
                      ? 'Sé la fecha de nacimiento'
                      : DateFormat('dd/MM/yyyy').format(fecha!)),
                  onPressed: () async {
                    final hoy = DateTime.now();
                    final f = await showDatePicker(
                        context: context,
                        initialDate: fecha ?? hoy,
                        firstDate: DateTime(hoy.year - 40),
                        lastDate: hoy);
                    if (mounted && f != null) {
                      setState(() => fecha = f);
                      anotar();
                    }
                  }),
              if (fecha != null)
                TextButton(
                    onPressed: () {
                      setState(() => fecha = null);
                      anotar();
                    },
                    child: const Text('Usar edad aproximada'))
            ]),
            if (sexo == 'Hembra')
              DropdownButtonFormField<EstadoProductivoAnimal>(
                isExpanded: true,
                initialValue: _estado,
                decoration:
                    const InputDecoration(labelText: 'Estado productivo'),
                items: EstadoProductivoAnimal.values
                    .where((e) => e != EstadoProductivoAnimal.macho)
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e, child: Text(e.etiqueta)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _estado = v);
                    anotar();
                  }
                },
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (fecha == null)
                  Expanded(
                    child: TextField(
                      controller: _edadMesesCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Edad (meses)'),
                    ),
                  ),
                const SizedBox(width: 10),
                if (sexo == 'Hembra')
                  Expanded(
                    child: TextField(
                      controller: _partosCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Partos'),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (sexo == 'Hembra')
              TextField(
                controller: _prodCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Litros/día individual (opcional)',
                  hintText: 'Puedes dejarlo vacío',
                ),
              ),
            const SizedBox(height: 10),
            TextField(
              controller: _notasCtrl,
              decoration: const InputDecoration(labelText: 'Notas (opcional)'),
            ),
            const SizedBox(height: 14),
            if (error != null)
              Semantics(
                  liveRegion: true,
                  child: Text(error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error))),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('btn_guardar_animal'),
                onPressed: () {
                  final prodInd = _prodCtrl.text.trim().isEmpty
                      ? null
                      : double.tryParse(_prodCtrl.text.replaceAll(',', '.'));
                  final edad = int.tryParse(_edadMesesCtrl.text);
                  final partos = int.tryParse(_partosCtrl.text);
                  if (_codigoCtrl.text.trim().isEmpty ||
                      _nombreCtrl.text.trim().isEmpty) {
                    setState(() => error = 'Escribe el arete y el nombre.');
                    return;
                  }
                  if (fecha == null &&
                      (edad == null || edad < 0 || edad > 480)) {
                    setState(() => error =
                        'Indica la edad en meses o elige la fecha de nacimiento.');
                    return;
                  }
                  if (sexo == 'Hembra' &&
                      (partos == null ||
                          partos < 0 ||
                          (_prodCtrl.text.trim().isNotEmpty &&
                              (prodInd == null ||
                                  !prodInd.isFinite ||
                                  prodInd < 0)))) {
                    setState(
                        () => error = 'Revisa la cantidad de partos y litros.');
                    return;
                  }
                  Navigator.of(context).pop(
                    _AnimalFormResult(
                      codigo: _codigoCtrl.text,
                      nombre: _nombreCtrl.text,
                      raza: _raza,
                      estado: sexo == 'Macho'
                          ? EstadoProductivoAnimal.macho
                          : _estado,
                      fecha: fecha,
                      sexo: sexo,
                      edadMeses: edad ?? 0,
                      partos: sexo == 'Macho' ? 0 : partos!,
                      produccionIndividual: sexo == 'Macho' ? null : prodInd,
                      notas: _notasCtrl.text,
                    ),
                  );
                },
                child: const Text('Guardar animal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventoFormResult {
  const _EventoFormResult({
    required this.tipo,
    required this.descripcion,
    this.diasProximo,
  });

  final TipoEventoSanitario tipo;
  final String descripcion;
  final int? diasProximo;
}

class _EventoSanitarioModalForm extends StatefulWidget {
  const _EventoSanitarioModalForm({required this.animal});

  final AnimalHatoModel animal;

  @override
  State<_EventoSanitarioModalForm> createState() =>
      _EventoSanitarioModalFormState();
}

class _EventoSanitarioModalFormState extends State<_EventoSanitarioModalForm> {
  final _descCtrl = TextEditingController();
  final _diasProxCtrl = TextEditingController(text: '30');
  TipoEventoSanitario _tipo = TipoEventoSanitario.vacunacion;

  @override
  void dispose() {
    _descCtrl.dispose();
    _diasProxCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Evento sanitario · ${widget.animal.nombre} (${widget.animal.codigoIdentificacion})',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TipoEventoSanitario>(
              isExpanded: true,
              initialValue: _tipo,
              decoration: const InputDecoration(labelText: 'Tipo de evento'),
              items: TipoEventoSanitario.values
                  .map(
                    (t) => DropdownMenuItem(value: t, child: Text(t.etiqueta)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _tipo = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                labelText: 'Detalle (vacuna, CMT, parto o tratamiento) *',
                hintText: 'Ej. Prueba CMT negativa en los 4 cuartos',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _diasProxCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Recordar próximo control en (días, opcional)',
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    _EventoFormResult(
                      tipo: _tipo,
                      descripcion: _descCtrl.text,
                      diasProximo: int.tryParse(_diasProxCtrl.text),
                    ),
                  );
                },
                child: const Text('Guardar evento sanitario'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> abrirNuevoAnimal(
  BuildContext context,
  String productorId,
) async {
  final res = await showModalBottomSheet<_AnimalFormResult>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _AnimalModalForm(productorId),
  );

  if (res != null && context.mounted) {
    context.read<GestionGanaderaBloc>().add(
          RegistrarAnimalEvent(
            productorId: productorId,
            codigoIdentificacion: res.codigo,
            nombre: res.nombre,
            raza: res.raza,
            sexo: res.sexo,
            nacimientoExacto: res.fecha != null,
            fechaNacimientoUtc: res.fecha?.toUtc() ??
                DateTime.now()
                    .toUtc()
                    .subtract(Duration(days: res.edadMeses * 30)),
            estadoProductivo: res.estado,
            produccionIndividualLitros: res.produccionIndividual,
            totalPartos: res.partos,
            notas: res.notas,
          ),
        );
  }
}
