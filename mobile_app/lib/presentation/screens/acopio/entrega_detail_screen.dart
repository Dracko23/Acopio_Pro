import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../widgets/estado_badge.dart';
import 'control_calidad_form_screen.dart';
import 'entrega_form_screen.dart';

/// Pantallas 5 y 7 (RF08, RF09, RF10): Detalle de entrega, historial de
/// controles de calidad, acceso a nuevo control, edición y eliminación confirmada.
class EntregaDetailScreen extends StatelessWidget {
  const EntregaDetailScreen({
    super.key,
    required this.entregaId,
  });

  final String entregaId;

  Future<void> _confirmarEliminacion(
    BuildContext context,
    EntregaConCalidad entrega,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('¿Eliminar entrega?'),
        content: Text(
          'Se eliminará la entrega de ${entrega.productorNombre} '
          '(lote ${entrega.codigoLoteTrazabilidad}) junto con sus '
          '${entrega.controlesCalidad.length} control(es) de calidad '
          'asociados (ON DELETE CASCADE). Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            key: const Key('confirm_delete_btn'),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: LactoColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      context
          .read<AcopioBloc>()
          .add(EliminarEntregaEvent(entregaId: entrega.id));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AcopioBloc, AcopioState>(
      builder: (context, state) {
        final match = state.entregas.where((e) => e.id == entregaId);
        if (match.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle de entrega')),
            body: const Center(
              child: Text('Esta entrega ya no está disponible.'),
            ),
          );
        }

        final entrega = match.first;
        final fechaTexto = DateFormat('dd/MM/yyyy · HH:mm')
            .format(entrega.fechaHoraEntrega.toLocal());

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalle de entrega'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: LactoColors.superficie,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: LactoColors.borde),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entrega.codigoLoteTrazabilidad,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: LactoColors.textoSecundario,
                            ),
                          ),
                        ),
                        EstadoBadge.operativo(entrega.estadoOperativo),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${entrega.cantidadLitros.toStringAsFixed(1)} litros',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: LactoColors.verdeProfundo,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fechaTexto,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 13,
                              color: LactoColors.textoSecundario,
                            ),
                          ),
                        ),
                        EstadoBadge.sync(
                          etiqueta: 'Sync: ${entrega.estadoSync.valor}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              _DetailCard(
                titulo: 'Trazabilidad de ruta y centro',
                icono: Icons.local_shipping_outlined,
                filas: [
                  _DetailRow('Centro acopio', entrega.centroAcopioNombre),
                  _DetailRow('Ruta / Turno',
                      '${entrega.rutaNombre} (${entrega.turnoJornada})'),
                  _DetailRow('Productor', entrega.productorNombre),
                  _DetailRow('Código', entrega.productorCodigo),
                  _DetailRow('Comunidad', entrega.comunidad),
                  _DetailRow('Recolector', entrega.recolectorNombre),
                  _DetailRow('Envase', entrega.tipoEnvase),
                  _DetailRow('Estado leche', entrega.estadoOperativo.etiqueta),
                  _DetailRow(
                    'Sincronización',
                    '${entrega.estadoSync.valor} (resguardo local SQLite)',
                  ),
                  if (entrega.observaciones.trim().isNotEmpty)
                    _DetailRow('Observaciones', entrega.observaciones),
                ],
              ),
              const SizedBox(height: 14),

              // Historial de controles de calidad (RF09 + RF10)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LactoColors.superficie,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: LactoColors.borde),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.science_outlined,
                          size: 19,
                          color: LactoColors.verdeProfundo,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Controles de calidad (${entrega.controlesCalidad.length})',
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: LactoColors.textoPrincipal,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          key: const Key('detail_add_control_btn'),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ControlCalidadFormScreen(entrega: entrega),
                            ),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 17),
                          label: const Text('Nuevo control'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...entrega.controlesCalidad.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final ctl = entry.value;
                      final nivelFrio = LactoValidators.evaluarCadenaFrio(
                        ctl.temperaturaCelsius,
                      );
                      final densOk =
                          LactoValidators.esDensidadNormal(ctl.densidad);
                      final fEval = DateFormat('dd/MM/yyyy · HH:mm')
                          .format(ctl.fechaEvaluacion.toLocal());

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: LactoColors.fondo,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: LactoColors.borde),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  idx == 0
                                      ? 'Último control'
                                      : 'Control anterior',
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: LactoColors.verdeProfundo,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  fEval,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 11,
                                    color: LactoColors.textoSecundario,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Temp: ${ctl.temperaturaCelsius.toStringAsFixed(1)} °C (${LactoValidators.etiquetaCadenaFrio(nivelFrio)})',
                              style: const TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 13,
                                color: LactoColors.textoPrincipal,
                              ),
                            ),
                            Text(
                              'Alcohol: ${ctl.pruebaAlcoholAprobada ? 'Aprobada' : 'Coaguló'} · '
                              'Densidad: ${ctl.densidad.toStringAsFixed(3)} g/mL (${densOk ? 'ref. normal' : 'revisar'})',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: ctl.esRechazada
                                    ? LactoColors.error
                                    : LactoColors.textoPrincipal,
                              ),
                            ),
                            if (ctl.motivoRechazo != null &&
                                ctl.motivoRechazo!.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Motivo rechazo: ${ctl.motivoRechazo}',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: LactoColors.error,
                                ),
                              ),
                            ],
                            if (ctl.observaciones.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Nota: ${ctl.observaciones}',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12,
                                  color: LactoColors.textoSecundario,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      key: const Key('detail_edit_btn'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              EntregaFormScreen(entregaEditar: entrega),
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Editar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('detail_delete_btn'),
                      onPressed: () => _confirmarEliminacion(context, entrega),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: LactoColors.error,
                        side: const BorderSide(color: LactoColors.error),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Eliminar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.titulo,
    required this.icono,
    required this.filas,
  });

  final String titulo;
  final IconData icono;
  final List<_DetailRow> filas;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LactoColors.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LactoColors.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, size: 18, color: LactoColors.verdeProfundo),
              const SizedBox(width: 8),
              Text(
                titulo,
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: LactoColors.textoPrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...filas.map(
            (fila) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 112,
                    child: Text(
                      fila.etiqueta,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13,
                        color: LactoColors.textoSecundario,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      fila.valor,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: LactoColors.textoPrincipal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow {
  const _DetailRow(this.etiqueta, this.valor);

  final String etiqueta;
  final String valor;
}
