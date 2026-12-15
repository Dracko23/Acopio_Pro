import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/repositories/recall_repository.dart';
import '../../../domain/models/tarjeta_recall_model.dart';
import '../../bloc/active_recall/active_recall_bloc.dart';
import '../../bloc/active_recall/active_recall_event.dart';
import '../../bloc/active_recall/active_recall_state.dart';
import '../../widgets/recall_progreso_card.dart';

/// Pantalla 9 (RF12): Módulo Active Recall agroindustrial denominado
/// «Verificación Operativa de Calidad».
class CapacitacionScreen extends StatefulWidget {
  const CapacitacionScreen({super.key});

  @override
  State<CapacitacionScreen> createState() => _CapacitacionScreenState();
}

class _CapacitacionScreenState extends State<CapacitacionScreen> {
  final _respuestaCtrl = TextEditingController();

  @override
  void dispose() {
    _respuestaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificación Operativa de Calidad'),
        actions: [
          IconButton(
            tooltip: 'Reiniciar verificación',
            onPressed: () {
              _respuestaCtrl.clear();
              context
                  .read<ActiveRecallBloc>()
                  .add(const ReiniciarSesionRecallEvent());
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: BlocConsumer<ActiveRecallBloc, ActiveRecallState>(
        listener: (context, state) {
          if (state.respuestaUsuario.isEmpty &&
              _respuestaCtrl.text.isNotEmpty) {
            _respuestaCtrl.clear();
          }
        },
        builder: (context, state) {
          if (state.cargando) {
            return const Center(child: CircularProgressIndicator());
          }

          final tarjeta = state.tarjetaActual;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              RecallProgresoCard(state: state),
              if (state.ultimoMensajeGuardado != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: LactoColors.verdeSuave,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: LactoColors.verdePrincipal),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: LactoColors.verdeProfundo,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.ultimoMensajeGuardado!,
                          style: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: LactoColors.verdeProfundo,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (state.fase == RecallFase.completada || tarjeta == null)
                _ResumenCompletadoCard(
                  state: state,
                  onReiniciar: () {
                    _respuestaCtrl.clear();
                    context
                        .read<ActiveRecallBloc>()
                        .add(const ReiniciarSesionRecallEvent());
                  },
                )
              else
                _SituacionOperativaCard(
                  state: state,
                  tarjeta: tarjeta,
                  controller: _respuestaCtrl,
                ),
              if (state.historialReciente.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text(
                  'Historial reciente de ejercicios (SQLite)',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 8),
                ...state.historialReciente.take(4).map(
                      (h) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: LactoColors.superficie,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: LactoColors.borde),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${h.categoria} · ${DateFormat('dd/MM HH:mm').format(h.fechaUtc.toLocal())}',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: LactoColors.textoSecundario,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    h.respuestaUsuario,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 13,
                                      color: LactoColors.textoPrincipal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: LactoColors.verdeSuave,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                h.autoevaluacion,
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: LactoColors.verdeProfundo,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SituacionOperativaCard extends StatelessWidget {
  const _SituacionOperativaCard({
    required this.state,
    required this.tarjeta,
    required this.controller,
  });

  final ActiveRecallState state;
  final TarjetaRecallModel tarjeta;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ActiveRecallBloc>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LactoColors.superficie,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LactoColors.borde),
        boxShadow: LactoShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: LactoColors.azulSuave,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: LactoColors.azulInformativo.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    tarjeta.categoria,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: LactoColors.azulInformativo,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Caso ${state.indiceActual + 1}/${state.tarjetas.length}',
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: LactoColors.textoSecundario,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (state.indiceActual + 1) / state.tarjetas.length,
              minHeight: 5,
              backgroundColor: LactoColors.fondo,
              color: LactoColors.verdeProfundo,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Situación operativa de recepción',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: LactoColors.textoSecundario,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tarjeta.pregunta,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.35,
              color: LactoColors.textoPrincipal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Dominio: ${tarjeta.nivelDominio}/5 · Repasos: ${tarjeta.vecesRepasada}',
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              color: LactoColors.textoSecundario,
            ),
          ),
          const SizedBox(height: 14),
          if (state.fase == RecallFase.oculta) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: LactoColors.azulSuave.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: LactoColors.azulInformativo.withValues(alpha: 0.22),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: LactoColors.azulInformativo,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Criterio oculto · Escribe tu respuesta para contrastar',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: LactoColors.azulInformativo,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (state.mostrarPista)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: LactoColors.advertenciaSuave,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 18,
                      color: LactoColors.textoPrincipal,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tarjeta.pista,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 13,
                          color: LactoColors.textoPrincipal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            TextField(
              key: const Key('recall_respuesta_field'),
              controller: controller,
              maxLines: 2,
              onChanged: (v) => bloc.add(ActualizarRespuestaUsuarioEvent(v)),
              decoration: const InputDecoration(
                labelText: 'Registra tu criterio antes de revelar',
                hintText: 'Escribe qué parámetros o decisión aplicarías...',
              ),
            ),
            if (state.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                state.errorMessage!,
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  color: LactoColors.error,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => bloc.add(const AlternarPistaRecallEvent()),
                icon: Icon(
                  state.mostrarPista
                      ? Icons.visibility_off_outlined
                      : Icons.lightbulb_outline_rounded,
                  size: 17,
                ),
                label: Text(state.mostrarPista ? 'Ocultar pista' : 'Ver pista'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('recall_revelar_btn'),
                onPressed: state.puedeRevelar
                    ? () => bloc.add(const RevelarRespuestaRecallEvent())
                    : null,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('Revelar criterio de referencia'),
              ),
            ),
          ] else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LactoColors.fondo,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LactoColors.borde),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tu respuesta registrada',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: LactoColors.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.respuestaUsuario,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14,
                      color: LactoColors.textoPrincipal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LactoColors.verdeSuave,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LactoColors.verdePrincipal),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_outlined,
                        size: 17,
                        color: LactoColors.verdeProfundo,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          tarjeta.esEjemploDemostracion
                              ? 'Criterio de referencia (ejemplo configurable)'
                              : 'Criterio de referencia',
                          style: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: LactoColors.verdeProfundo,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tarjeta.respuestaOficial,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: LactoColors.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tarjeta.explicacionCampo,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13,
                      color: LactoColors.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Nota técnica: ${tarjeta.fuente}',
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: LactoColors.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Autoevaluación del ejercicio',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: LactoColors.textoPrincipal,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('recall_eval_olvidado'),
                    onPressed: () => bloc.add(
                      const AutoevaluarTarjetaEvent(
                        ResultadoAutoevaluacionRecall.olvidado,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: LactoColors.error,
                      side: const BorderSide(color: LactoColors.error),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 12,
                      ),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Olvidado'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    key: const Key('recall_eval_bien'),
                    onPressed: () => bloc.add(
                      const AutoevaluarTarjetaEvent(
                        ResultadoAutoevaluacionRecall.bien,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: LactoColors.advertencia,
                      foregroundColor: LactoColors.textoPrincipal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 12,
                      ),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Bien'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    key: const Key('recall_eval_facil'),
                    onPressed: () => bloc.add(
                      const AutoevaluarTarjetaEvent(
                        ResultadoAutoevaluacionRecall.facil,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LactoColors.verdePrincipal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 12,
                      ),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Fácil'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ResumenCompletadoCard extends StatelessWidget {
  const _ResumenCompletadoCard({
    required this.state,
    required this.onReiniciar,
  });

  final ActiveRecallState state;
  final VoidCallback onReiniciar;

  @override
  Widget build(BuildContext context) {
    final pct = (state.porcentajeDominio * 100).round();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: LactoColors.superficie,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LactoColors.borde),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: LactoColors.verdeSuave,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_rounded,
              size: 36,
              color: LactoColors.verdeProfundo,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Verificación completada',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: LactoColors.textoPrincipal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Completaste ${state.repasadasEnSesion} ejercicios en esta sesión '
            '(${state.olvidadasEnSesion} marcados para reforzar). Dominio general: $pct %.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13,
              color: LactoColors.textoSecundario,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onReiniciar,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Realizar nueva verificación'),
            ),
          ),
        ],
      ),
    );
  }
}
