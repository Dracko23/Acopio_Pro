import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ecosistema_rural_models.dart';
import '../../../domain/usecases/asistente/asistente_rural_usecase.dart';
import '../../bloc/ecosistema/ecosistema_rural_bloc.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Módulo V4: Mis Documentos y Asistente de Cumplimiento Normativo (Bolivia).
///
/// Ayuda al productor, centro de acopio, transportista y quesería a organizar
/// sus respaldos personales y consultar requisitos informativos vigentes
/// (Ley 1715, 3545, Ley 830, REGENSA, RUNSA, GMA, GTLD) sin emitir documentos
/// oficiales ni declarar promulgadas leyes aún en trámite.
class MisDocumentosScreen extends StatefulWidget {
  const MisDocumentosScreen({super.key});

  @override
  State<MisDocumentosScreen> createState() => _MisDocumentosScreenState();
}

class _MisDocumentosScreenState extends State<MisDocumentosScreen> {
  TipoActividadNormativa _actividadSeleccionada =
      TipoActividadNormativa.productorPrimario;

  void _abrirModalNuevoDocumento(String productorId) {
    final bloc = context.read<EcosistemaRuralBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NuevoDocumentoSheet(
        productorId: productorId,
        onGuardar: (ev) => bloc.add(ev),
      ),
    );
  }

  (Color bg, Color fg) _coloresEstado(EstadoDocumentoPredio e) => switch (e) {
        EstadoDocumentoPredio.vigente => (
            context.tono(LactoColors.verdeSuave),
            context.tono(LactoColors.verdeFuncional),
          ),
        EstadoDocumentoPredio.porVencer => (
            context.tono(LactoColors.maizSuave),
            context.tono(LactoColors.maizTexto),
          ),
        EstadoDocumentoPredio.vencido => (
            context.tono(LactoColors.rojoSuave),
            context.tono(LactoColors.rojoAlerta),
          ),
        EstadoDocumentoPredio.enTramite => (
            context.tono(LactoColors.azulTintaSuave),
            context.tono(LactoColors.azulTinta),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final requisitosFiltrados = AsistenteRuralUseCase.catalogoNormativoBolivia
        .where((r) => r.actividadesAplicables.contains(_actividadSeleccionada))
        .toList();

    return BlocBuilder<EcosistemaRuralBloc, EcosistemaRuralState>(
      builder: (context, ecoState) {
        return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
          builder: (context, gState) {
            final productorId = gState.productorActivoId ?? '';
            return Scaffold(
              backgroundColor: context.tono(LactoColors.fondo),
              floatingActionButton: FloatingActionButton.extended(
                key: const Key('btn_nuevo_documento_normativo'),
                heroTag: 'fab_documentos_v4',
                onPressed: productorId.isEmpty
                    ? null
                    : () => _abrirModalNuevoDocumento(productorId),
                icon: const Icon(Icons.note_add_outlined),
                label: const Text('Guardar documento'),
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: LactoDecor.heroValle(),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mis Documentos y Normativa',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Carpeta personal offline de respaldos (INRA, RUNSA, Vacunación, GMA, GTLD) con alertas de vencimiento y guía normativa boliviana.',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12,
                            height: 1.35,
                            color: LactoColors.textoSobreOscuroSuave,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Aviso legal obligatorio
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: LactoDecor.banner(
                      fondo: context.tono(LactoColors.maizSuave),
                      acento: context.tono(LactoColors.maizTexto),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.gavel_outlined,
                          size: 18,
                          color: context.tono(LactoColors.maizTexto),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Módulo informativo y organizador personal. No emite certificados oficiales ni sustituye trámites ante SENASAG o INRA. El Proyecto de Ley N.º 267 «Mi Bolivia Lechera» figura remitido al Órgano Ejecutivo en dic. 2026 (no se declara vigente hasta promulgación oficial).',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 11.5,
                              height: 1.35,
                              color: context.tono(LactoColors.textoPrincipal),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Carpeta personal de documentos registrados
                  Text(
                    'Mi carpeta de documentos (${ecoState.documentos.length})',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: context.tono(LactoColors.azulTinta),
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (ecoState.documentos.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: LactoDecor.card(context),
                      child: Text(
                        'Aún no guardaste respaldos de tus documentos. Usa "Guardar documento" para registrar RUNSA, certificados de vacunación o tenencia agraria.',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 13,
                          color: context.tono(LactoColors.grisNeutro),
                        ),
                      ),
                    )
                  else
                    for (final doc in ecoState.documentos) ...[
                      _tarjetaDocumento(doc),
                      const SizedBox(height: 8),
                    ],

                  const SizedBox(height: 16),

                  // Asistente normativo por tipo de actividad
                  Text(
                    'Asistente de requisitos por actividad (Bolivia)',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: context.tono(LactoColors.azulTinta),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final act in TipoActividadNormativa.values)
                        ChoiceChip(
                          key: Key('norm_act_${act.codigo}'),
                          selected: _actividadSeleccionada == act,
                          label: Text(act.etiqueta),
                          onSelected: (_) =>
                              setState(() => _actividadSeleccionada = act),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  for (final req in requisitosFiltrados) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: LactoDecor.card(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            req.documentoRequerido,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: context.tono(LactoColors.azulTinta),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${req.autoridadCompetente} · ${req.fundamentoNormativo}',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: context.tono(LactoColors.terracota),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            req.requisitosClave,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 12.5,
                              height: 1.38,
                              color: context.tono(LactoColors.textoPrincipal),
                            ),
                          ),
                          if (req.notaAclaratoria.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              req.notaAclaratoria,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 11.5,
                                fontStyle: FontStyle.italic,
                                color: context.tono(LactoColors.grisNeutro),
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Text(
                            'Consulta: ${req.fechaConsulta} · Fuente oficial: ${req.enlaceOficial}',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 10.5,
                              color: context.tono(LactoColors.piedra),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _tarjetaDocumento(DocumentoPredioModel doc) {
    final estado = doc.estadoCalculado;
    final (bg, fg) = _coloresEstado(estado);

    return Container(
      key: Key('doc_card_${doc.id}'),
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(
        context,
        borderColor: estado == EstadoDocumentoPredio.vencido
            ? context.tono(LactoColors.rojoAlerta).withValues(alpha: 0.5)
            : estado == EstadoDocumentoPredio.porVencer
                ? LactoColors.maiz
                : context.tono(LactoColors.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  doc.tipoDocumento,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.tono(LactoColors.textoPrincipal),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  estado.etiqueta,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Ref: ${doc.codigoReferencia} · ${doc.autoridad}',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.tono(LactoColors.azulTinta),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Emisión: ${DateFormat('dd/MM/yyyy').format(doc.fechaEmisionUtc.toLocal())}'
            '${doc.fechaVencimientoUtc != null ? ' · Vence: ${DateFormat('dd/MM/yyyy').format(doc.fechaVencimientoUtc!.toLocal())}' : ' · Sin fecha de vencimiento'}',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 11.5,
              color: context.tono(LactoColors.grisNeutro),
            ),
          ),
          if (doc.observaciones.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              doc.observaciones,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 11.5,
                color: context.tono(LactoColors.piedra),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NuevoDocumentoSheet extends StatefulWidget {
  const _NuevoDocumentoSheet({
    required this.productorId,
    required this.onGuardar,
  });

  final String productorId;
  final ValueChanged<RegistrarDocumentoPredioEvent> onGuardar;

  @override
  State<_NuevoDocumentoSheet> createState() => _NuevoDocumentoSheetState();
}

class _NuevoDocumentoSheetState extends State<_NuevoDocumentoSheet> {
  final _codigoCtrl = TextEditingController();
  final _diasVencCtrl = TextEditingController(text: '180');
  final _obsCtrl = TextEditingController();
  String _tipoDoc = 'RUNSA (Registro Único Nacional de Sanidad Agropecuaria)';
  String _autoridad = 'SENASAG';
  EstadoDocumentoPredio _estado = EstadoDocumentoPredio.vigente;

  static const _tipos = [
    'Propiedad / Tenencia agraria (INRA)',
    'RUNSA (Registro Único Nacional de Sanidad Agropecuaria)',
    'Certificado de Vacunación Fiebre Aftosa',
    'Guía de Movimiento de Animales (GMA)',
    'Guía de Traslado de Leche y Derivados (GTLD)',
    'Registro Sanitario de Inocuidad Alimentaria',
  ];

  @override
  void dispose() {
    _codigoCtrl.dispose();
    _diasVencCtrl.dispose();
    _obsCtrl.dispose();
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
              'Guardar respaldo documental personal',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _tipoDoc,
              decoration: const InputDecoration(labelText: 'Documento'),
              items: _tipos
                  .map(
                    (t) => DropdownMenuItem(
                      value: t,
                      child: Text(t, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() {
                    _tipoDoc = v;
                    _autoridad = v.contains('INRA') ? 'INRA' : 'SENASAG';
                  });
                }
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _codigoCtrl,
              decoration: const InputDecoration(
                labelText: 'Código o número de referencia *',
                hintText: 'Ej. RUNSA-TJ-2026-0891',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<EstadoDocumentoPredio>(
                    isExpanded: true,
                    initialValue: _estado,
                    decoration: const InputDecoration(labelText: 'Estado'),
                    items: EstadoDocumentoPredio.values
                        .map(
                          (e) => DropdownMenuItem(
                              value: e, child: Text(e.etiqueta)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _estado = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _diasVencCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Vence en (días, 0=N/A)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _obsCtrl,
              decoration: const InputDecoration(
                labelText: 'Observaciones / lugar de archivo',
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
                    onPressed: () {
                      final ahora = DateTime.now().toUtc();
                      final dias = int.tryParse(_diasVencCtrl.text.trim()) ?? 0;
                      widget.onGuardar(
                        RegistrarDocumentoPredioEvent(
                          productorId: widget.productorId,
                          tipoDocumento: _tipoDoc,
                          codigoReferencia: _codigoCtrl.text,
                          autoridad: _autoridad,
                          estadoDeclarado: _estado,
                          fechaEmisionUtc: ahora,
                          fechaVencimientoUtc:
                              dias > 0 ? ahora.add(Duration(days: dias)) : null,
                          observaciones: _obsCtrl.text,
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                    child: const Text('Guardar'),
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
