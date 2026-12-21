import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/comunidad_rural_models.dart';
import '../../bloc/ecosistema/ecosistema_rural_bloc.dart';

/// Módulo V4: Comunidad Rural y Conocimiento Compartido de Tarija.
///
/// Organiza prácticas reales de campo por municipio, categoría (14 ejes),
/// raza, temporada y etiqueta obligatoria de procedencia. Una experiencia
/// personal nunca se presenta como indicación veterinaria oficial.
class ComunidadRuralScreen extends StatefulWidget {
  const ComunidadRuralScreen({super.key});

  @override
  State<ComunidadRuralScreen> createState() => _ComunidadRuralScreenState();
}

class _ComunidadRuralScreenState extends State<ComunidadRuralScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _abrirModalNuevaPublicacion() {
    final bloc = context.read<EcosistemaRuralBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NuevaPublicacionSheet(
        onPublicar: (evento) => bloc.add(evento),
      ),
    );
  }

  void _abrirModalRespuesta(PublicacionComunidadModel pub) {
    final bloc = context.read<EcosistemaRuralBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ResponderPublicacionSheet(
        tituloPublicacion: pub.titulo,
        onResponder: (alias, proc, texto) {
          bloc.add(
            ResponderPublicacionEvent(
              publicacionId: pub.id,
              autorAlias: alias,
              procedencia: proc,
              contenido: texto,
            ),
          );
        },
      ),
    );
  }

  void _abrirDialogoReportar(PublicacionComunidadModel pub) {
    final bloc = context.read<EcosistemaRuralBloc>();
    showDialog<void>(
      context: context,
      builder: (_) => _ReportarPublicacionDialog(
        titulo: pub.titulo,
        onReportar: (motivo) {
          bloc.add(
            ReportarPublicacionEvent(
              publicacionId: pub.id,
              motivo: motivo,
            ),
          );
        },
      ),
    );
  }

  (Color bg, Color fg) _coloresProcedencia(ProcedenciaPublicacion p) =>
      switch (p) {
        ProcedenciaPublicacion.experienciaPersonal => (
            context.tono(LactoColors.neutroSuave),
            context.tono(LactoColors.azulTinta),
          ),
        ProcedenciaPublicacion.consejoComunitario => (
            context.tono(LactoColors.maizSuave),
            context.tono(LactoColors.maizTexto),
          ),
        ProcedenciaPublicacion.contenidoTecnico => (
            context.tono(LactoColors.azulTintaSuave),
            context.tono(LactoColors.azulTinta),
          ),
        ProcedenciaPublicacion.validadoProfesional => (
            context.tono(LactoColors.verdeSuave),
            context.tono(LactoColors.verdeFuncional),
          ),
        ProcedenciaPublicacion.informacionOficial => (
            context.tono(LactoColors.cobaltoSuave),
            context.tono(LactoColors.cobalto),
          ),
      };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EcosistemaRuralBloc, EcosistemaRuralState>(
      builder: (context, state) {
        final lista = state.publicacionesFiltradas;
        const municipios = [
          'Todos',
          'San Lorenzo',
          'Cercado',
          'Padcaya',
          'Uriondo',
          'El Puente',
        ];

        return Scaffold(
          backgroundColor: context.tono(LactoColors.fondo),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('btn_nueva_publicacion_comunidad'),
            heroTag: 'fab_comunidad_v4',
            onPressed: _abrirModalNuevaPublicacion,
            icon: const Icon(Icons.campaign_outlined),
            label: const Text('Compartir práctica'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              // Encabezado Tierra & Territorio
              Container(
                padding: const EdgeInsets.all(14),
                decoration: LactoDecor.heroValle(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Comunidad Rural de Tarija',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Saberes locales, forraje, sequía, ordeño y trámites entre productores. Todo aporte usa alias y etiqueta clara de procedencia.',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        height: 1.35,
                        color: LactoColors.textoSobreOscuroSuave,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color:
                            context.tono(Colors.white).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            size: 16,
                            color: LactoColors.maiz,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Las experiencias personales NO reemplazan la atención de un médico veterinario ni trámites oficiales.',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 11,
                                color: LactoColors.maiz,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Buscador y filtro rápido de favoritos
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('comunidad_search_field'),
                      controller: _searchCtrl,
                      onChanged: (v) => context
                          .read<EcosistemaRuralBloc>()
                          .add(FiltrarComunidadEvent(query: v)),
                      decoration: InputDecoration(
                        hintText: 'Buscar forraje, sequía, alcohol, RUNSA...',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: context.tono(LactoColors.piedra),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    key: const Key('comunidad_favoritos_chip'),
                    selected: state.soloFavoritos,
                    onSelected: (v) => context
                        .read<EcosistemaRuralBloc>()
                        .add(FiltrarComunidadEvent(soloFavoritos: v)),
                    label: const Text('Guardados'),
                    avatar: Icon(
                      state.soloFavoritos
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 16,
                      color: context.tono(LactoColors.terracota),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Filtro de municipios
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: municipios.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final m = municipios[idx];
                    final sel = state.municipioFiltro == m;
                    return ChoiceChip(
                      selected: sel,
                      label: Text(m),
                      onSelected: (_) => context
                          .read<EcosistemaRuralBloc>()
                          .add(FiltrarComunidadEvent(municipio: m)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Filtro de las 14 categorías agropecuarias
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        selected: state.categoriaFiltro == null,
                        label: const Text('Todas las áreas (14)'),
                        onSelected: (_) => context
                            .read<EcosistemaRuralBloc>()
                            .add(const FiltrarComunidadEvent(
                                limpiarCategoria: true)),
                      ),
                    ),
                    for (final cat in CategoriaComunidad.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          selected: state.categoriaFiltro == cat,
                          label: Text(cat.etiqueta),
                          onSelected: (_) => context
                              .read<EcosistemaRuralBloc>()
                              .add(FiltrarComunidadEvent(categoria: cat)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (lista.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: LactoDecor.card(context),
                  child: Text(
                    'No hay aportes que coincidan con este filtro. Toca "Compartir práctica" para registrar una experiencia útil en tu comunidad.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13,
                      color: context.tono(LactoColors.grisNeutro),
                    ),
                  ),
                )
              else
                for (final pub in lista) ...[
                  _tarjetaPublicacion(context, pub),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }

  Widget _tarjetaPublicacion(
    BuildContext context,
    PublicacionComunidadModel pub,
  ) {
    final (procBg, procFg) = _coloresProcedencia(pub.procedencia);

    return Container(
      key: Key('comunidad_card_${pub.id}'),
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _pill(pub.procedencia.etiqueta, procBg, procFg),
              _pill(
                pub.categoria.etiqueta,
                context.tono(LactoColors.fondo),
                context.tono(LactoColors.azulTinta),
              ),
              if (pub.esDemo)
                _pill(
                  'DEMO',
                  context.tono(LactoColors.terracotaSuave),
                  context.tono(LactoColors.terracota),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            pub.titulo,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: context.tono(LactoColors.textoPrincipal),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${pub.municipio} · ${pub.comunidad} · ${pub.raza} · ${pub.temporada}',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 11.5,
              color: context.tono(LactoColors.grisNeutro),
            ),
          ),
          const SizedBox(height: 10),
          _bloqueCampo('Problema', pub.problema),
          const SizedBox(height: 6),
          _bloqueCampo('Práctica o solución', pub.solucionPropuesta),
          if (pub.resultadoObservado.isNotEmpty) ...[
            const SizedBox(height: 6),
            _bloqueCampo('Resultado observado', pub.resultadoObservado),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 14,
                color: context.tono(LactoColors.piedra),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${pub.autorAlias} · ${DateFormat('dd/MM/yyyy').format(pub.fechaUtc.toLocal())}',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    color: context.tono(LactoColors.piedra),
                  ),
                ),
              ),
            ],
          ),
          if (pub.respuestas.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),
            for (final resp in pub.respuestas)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.tono(LactoColors.fondo),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${resp.autorAlias} · ${resp.procedencia.etiqueta}',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: context.tono(LactoColors.azulTinta),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      resp.contenido,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12.5,
                        color: context.tono(LactoColors.textoPrincipal),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              TextButton.icon(
                key: Key('btn_votar_${pub.id}'),
                onPressed: () => context
                    .read<EcosistemaRuralBloc>()
                    .add(VotarPublicacionEvent(pub.id)),
                icon: const Icon(Icons.thumb_up_alt_outlined, size: 16),
                label: Text('Útil (${pub.votosUtiles})'),
              ),
              TextButton.icon(
                key: Key('btn_favorito_${pub.id}'),
                onPressed: () => context
                    .read<EcosistemaRuralBloc>()
                    .add(AlternarFavoritoEvent(pub.id)),
                icon: Icon(
                  pub.esFavorito
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 16,
                  color: context.tono(LactoColors.terracota),
                ),
                label: Text(pub.esFavorito ? 'Guardado' : 'Guardar'),
              ),
              TextButton.icon(
                key: Key('btn_responder_${pub.id}'),
                onPressed: () => _abrirModalRespuesta(pub),
                icon: const Icon(Icons.reply_rounded, size: 16),
                label: Text('Responder (${pub.respuestas.length})'),
              ),
              TextButton.icon(
                key: Key('btn_reportar_${pub.id}'),
                onPressed: () => _abrirDialogoReportar(pub),
                icon: Icon(
                  Icons.flag_outlined,
                  size: 16,
                  color: context.tono(LactoColors.rojoAlerta),
                ),
                label: Text(
                  'Reportar',
                  style: TextStyle(color: context.tono(LactoColors.rojoAlerta)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bloqueCampo(String etiqueta, String valor) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 13,
          height: 1.38,
          color: context.tono(LactoColors.textoPrincipal),
        ),
        children: [
          TextSpan(
            text: '$etiqueta: ',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: context.tono(LactoColors.azulTinta),
            ),
          ),
          TextSpan(text: valor),
        ],
      ),
    );
  }

  Widget _pill(String texto, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LactoRadius.pill),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _NuevaPublicacionSheet extends StatefulWidget {
  const _NuevaPublicacionSheet({required this.onPublicar});

  final ValueChanged<CrearPublicacionComunidadEvent> onPublicar;

  @override
  State<_NuevaPublicacionSheet> createState() => _NuevaPublicacionSheetState();
}

class _NuevaPublicacionSheetState extends State<_NuevaPublicacionSheet> {
  final _tituloCtrl = TextEditingController();
  final _comunidadCtrl = TextEditingController(text: 'Rancho Norte');
  final _razaCtrl = TextEditingController(text: 'Holstein / Cruce');
  final _problemaCtrl = TextEditingController();
  final _solucionCtrl = TextEditingController();
  final _resultadoCtrl = TextEditingController();
  final _aliasCtrl = TextEditingController(text: 'Productor Tarija');

  String _municipio = 'San Lorenzo';
  String _temporada = 'Estiaje / Sequía';
  CategoriaComunidad _categoria = CategoriaComunidad.pasturasForraje;
  ProcedenciaPublicacion _procedencia =
      ProcedenciaPublicacion.experienciaPersonal;

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _comunidadCtrl.dispose();
    _razaCtrl.dispose();
    _problemaCtrl.dispose();
    _solucionCtrl.dispose();
    _resultadoCtrl.dispose();
    _aliasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        16,
        18,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Compartir práctica comunitaria',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Usa un alias para proteger tu privacidad. No publiques recetas médicas ni dosis de medicamentos sin respaldo veterinario.',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                color: context.tono(LactoColors.grisNeutro),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('com_titulo_field'),
              controller: _tituloCtrl,
              decoration: const InputDecoration(
                labelText: 'Título de la práctica *',
                hintText: 'Ej. Conservación de forraje en bolsas de silo',
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<CategoriaComunidad>(
              isExpanded: true,
              initialValue: _categoria,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: CategoriaComunidad.values
                  .map(
                    (c) => DropdownMenuItem(value: c, child: Text(c.etiqueta)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _categoria = v);
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _municipio,
                    decoration: const InputDecoration(labelText: 'Municipio'),
                    items: const [
                      'San Lorenzo',
                      'Cercado',
                      'Padcaya',
                      'Uriondo',
                      'El Puente',
                    ]
                        .map(
                          (m) => DropdownMenuItem(value: m, child: Text(m)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _municipio = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _comunidadCtrl,
                    decoration: const InputDecoration(labelText: 'Comunidad'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _razaCtrl,
                    decoration: const InputDecoration(labelText: 'Raza'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _temporada,
                    decoration: const InputDecoration(labelText: 'Temporada'),
                    items: const [
                      'Estiaje / Sequía',
                      'Lluvias',
                      'Invierno / Heladas',
                      'Verano / Calor',
                      'Todo el año',
                    ]
                        .map(
                          (t) => DropdownMenuItem(value: t, child: Text(t)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _temporada = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<ProcedenciaPublicacion>(
              isExpanded: true,
              initialValue: _procedencia,
              decoration:
                  const InputDecoration(labelText: 'Tipo / procedencia *'),
              items: ProcedenciaPublicacion.values
                  .map(
                    (p) => DropdownMenuItem(value: p, child: Text(p.etiqueta)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _procedencia = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('com_problema_field'),
              controller: _problemaCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Problema enfrentado *',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('com_solucion_field'),
              controller: _solucionCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Práctica o solución aplicada *',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _resultadoCtrl,
              decoration: const InputDecoration(
                labelText: 'Resultado observado (opcional)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _aliasCtrl,
              decoration: const InputDecoration(
                labelText: 'Alias comunitario (privacidad)',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    key: const Key('btn_confirmar_publicacion'),
                    onPressed: () {
                      widget.onPublicar(
                        CrearPublicacionComunidadEvent(
                          titulo: _tituloCtrl.text,
                          municipio: _municipio,
                          comunidad: _comunidadCtrl.text,
                          categoria: _categoria,
                          tipoExplotacion: 'Lechería familiar',
                          especie: 'Bovino',
                          raza: _razaCtrl.text,
                          temporada: _temporada,
                          problema: _problemaCtrl.text,
                          solucionPropuesta: _solucionCtrl.text,
                          resultadoObservado: _resultadoCtrl.text,
                          autorAlias: _aliasCtrl.text,
                          procedencia: _procedencia,
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                    child: const Text('Publicar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResponderPublicacionSheet extends StatefulWidget {
  const _ResponderPublicacionSheet({
    required this.tituloPublicacion,
    required this.onResponder,
  });

  final String tituloPublicacion;
  final void Function(
    String alias,
    ProcedenciaPublicacion procedencia,
    String contenido,
  ) onResponder;

  @override
  State<_ResponderPublicacionSheet> createState() =>
      _ResponderPublicacionSheetState();
}

class _ResponderPublicacionSheetState
    extends State<_ResponderPublicacionSheet> {
  final _aliasCtrl = TextEditingController(text: 'Productor Valle Central');
  final _contenidoCtrl = TextEditingController();
  ProcedenciaPublicacion _proc = ProcedenciaPublicacion.experienciaPersonal;

  @override
  void dispose() {
    _aliasCtrl.dispose();
    _contenidoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        16,
        18,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Responder: ${widget.tituloPublicacion}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: context.tono(LactoColors.textoPrincipal),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _aliasCtrl,
            decoration: const InputDecoration(labelText: 'Tu alias'),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<ProcedenciaPublicacion>(
            isExpanded: true,
            initialValue: _proc,
            decoration: const InputDecoration(labelText: 'Procedencia'),
            items: ProcedenciaPublicacion.values
                .map(
                  (p) => DropdownMenuItem(value: p, child: Text(p.etiqueta)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _proc = v);
            },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _contenidoCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Tu comentario o experiencia *',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    widget.onResponder(
                      _aliasCtrl.text,
                      _proc,
                      _contenidoCtrl.text,
                    );
                    Navigator.of(context).pop();
                  },
                  child: const Text('Enviar respuesta'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReportarPublicacionDialog extends StatefulWidget {
  const _ReportarPublicacionDialog({
    required this.titulo,
    required this.onReportar,
  });

  final String titulo;
  final ValueChanged<String> onReportar;

  @override
  State<_ReportarPublicacionDialog> createState() =>
      _ReportarPublicacionDialogState();
}

class _ReportarPublicacionDialogState
    extends State<_ReportarPublicacionDialog> {
  final _motivoCtrl = TextEditingController(
    text: 'Contenido sanitario no verificado / riesgoso',
  );

  @override
  void dispose() {
    _motivoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reportar para moderación'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'El aporte "${widget.titulo}" se ocultará preventivamente para evitar recomendaciones inseguras.',
            style: TextStyle(
                fontSize: 12.5, color: context.tono(LactoColors.grisNeutro)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _motivoCtrl,
            maxLines: 2,
            decoration:
                const InputDecoration(labelText: 'Motivo del reporte *'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            widget.onReportar(_motivoCtrl.text);
            Navigator.of(context).pop();
          },
          child: const Text('Reportar y ocultar'),
        ),
      ],
    );
  }
}
