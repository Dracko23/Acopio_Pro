import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ecosistema_rural_models.dart';
import '../../../domain/usecases/asistente/asistente_rural_usecase.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/ecosistema/ecosistema_rural_bloc.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Módulo V4: Asistente Rural Inteligente de 3 Niveles (explicable y ético).
///
/// - Nivel 1: Reglas locales sobre costos, cobros, sequía/forraje, rechazos,
///   mermas y documentos por vencer.
/// - Nivel 2: Conocimiento comunitario moderado (nunca experiencias sin respaldo).
/// - Nivel 3: Analítica contextual estrictamente bajo consentimiento Opt-in.
class AsistenteRuralScreen extends StatelessWidget {
  const AsistenteRuralScreen({super.key});

  (Color bg, Color fg) _coloresNivel(NivelRecomendacionRural nivel) =>
      switch (nivel) {
        NivelRecomendacionRural.nivel1Reglas => (
            LactoColors.terracotaSuave,
            LactoColors.terracota,
          ),
        NivelRecomendacionRural.nivel2Comunidad => (
            LactoColors.maizSuave,
            LactoColors.maizTexto,
          ),
        NivelRecomendacionRural.nivel3Analitica => (
            LactoColors.azulTintaSuave,
            LactoColors.azulTinta,
          ),
      };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EcosistemaRuralBloc, EcosistemaRuralState>(
      builder: (context, ecoState) {
        return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
          builder: (context, gState) {
            return BlocBuilder<AcopioBloc, AcopioState>(
              builder: (context, aState) {
                final municipio =
                    ecoState.recursoActual?.municipio ?? 'San Lorenzo';
                final recomendaciones =
                    AsistenteRuralUseCase.generarRecomendaciones(
                  resumen: gState.resumenProductor,
                  entregas: aState.entregas,
                  elaboraciones: gState.elaboraciones,
                  recursoActual: ecoState.recursoActual,
                  documentos: ecoState.documentos,
                  publicacionesComunidad: ecoState.publicaciones,
                  municipioActivo: municipio,
                  consentimientoAnalitica: ecoState.consentimientoAnalitica,
                );

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  children: [
                    // Hero Azul Tinta
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: LactoDecor.heroValle(),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Asistente Rural Inteligente',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Revisa tus registros y las prácticas compartidas por tu comunidad.',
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
                    const SizedBox(height: 12),

                    // Aviso ético obligatorio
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
                            Icons.health_and_safety_outlined,
                            size: 18,
                            color: context.tono(LactoColors.maizTexto),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AsistenteRuralUseCase.avisoEticoAsistente,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 12,
                                height: 1.35,
                                color: context.tono(LactoColors.textoPrincipal),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Control explícito de privacidad Opt-in / Opt-out para Nivel 3
                    Material(
                      color: context.tono(LactoColors.superficie),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(LactoRadius.card),
                        side: BorderSide(
                          color: ecoState.consentimientoAnalitica
                              ? context.tono(LactoColors.azulTinta)
                              : context.tono(LactoColors.borde),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: SwitchListTile(
                        key: const Key('switch_consentimiento_analitica'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        value: ecoState.consentimientoAnalitica,
                        activeThumbColor: context.tono(LactoColors.terracota),
                        onChanged: (v) => context
                            .read<EcosistemaRuralBloc>()
                            .add(CambiarConsentimientoAnaliticaEvent(v)),
                        title: Text(
                          'Analítica contextual Nivel 3 (Opt-in)',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: context.tono(LactoColors.textoPrincipal),
                          ),
                        ),
                        subtitle: Text(
                          'Actívalo solo si deseas cruzar localmente tu volumen mensual, reserva de forraje y gasto de diésel. Puedes desactivarlo en cualquier momento (Opt-out).',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12,
                            color: context.tono(LactoColors.grisNeutro),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    Text(
                      'Recomendaciones activas (${recomendaciones.length})',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: context.tono(LactoColors.azulTinta),
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (recomendaciones.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: LactoDecor.card(context),
                        child: Text(
                          'Tus indicadores registrados no presentan alertas críticas en este momento. Sigue anotando tus ordeños, gastos y reservas de forraje.',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 13,
                            color: context.tono(LactoColors.grisNeutro),
                          ),
                        ),
                      )
                    else
                      for (final rec in recomendaciones) ...[
                        _tarjetaRecomendacion(context, rec),
                        const SizedBox(height: 10),
                      ],
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _tarjetaRecomendacion(
      BuildContext context, RecomendacionRuralModel rec) {
    final (bg, fg) = _coloresNivel(rec.nivel);

    return Container(
      key: Key('rec_card_${rec.id}'),
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(
        context,
        borderColor: rec.esPrioritaria
            ? LactoColors.terracota.withValues(alpha: 0.5)
            : LactoColors.borde,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  switch (rec.nivel) {
                    NivelRecomendacionRural.nivel1Reglas => 'De tus registros',
                    NivelRecomendacionRural.nivel2Comunidad =>
                      'De la comunidad',
                    NivelRecomendacionRural.nivel3Analitica =>
                      'Según tu actividad'
                  },
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
              if (rec.esPrioritaria)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: LactoColors.rojoSuave,
                    borderRadius: BorderRadius.circular(LactoRadius.pill),
                  ),
                  child: const Text(
                    'Atención prioritaria',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: LactoColors.rojoAlerta,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            rec.titulo,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: LactoColors.textoPrincipal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            rec.mensaje,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13,
              height: 1.4,
              color: LactoColors.textoPrincipal,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: LactoColors.fondo,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Por qué aparece: ${rec.explicacion}',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fuente: ${rec.fuente} · ${DateFormat('dd/MM/yyyy').format(rec.fechaActualizacionUtc.toLocal())}',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11,
                    color: LactoColors.piedra,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
