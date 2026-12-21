import '../../widgets/captura_campo.dart';
import '../../../data/services/comprobante_pdf_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';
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
              backgroundColor: context.tono(LactoColors.error),
              foregroundColor: context.tono(Colors.white),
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
        final g = context.watch<GestionGanaderaBloc>().state;
        final declarada = g.declaracionesEntrega
            .where((d) =>
                d.productorId == entrega.productorId &&
                (d.id == entrega.declaracionId || d.recepcionId == entregaId))
            .firstOrNull;
        final cobro = g.liquidaciones
            .where((l) =>
                l.entregaId == entregaId &&
                l.productorId == entrega.productorId)
            .firstOrNull;
        final cerrada = entrega.declaracionId != null ||
            entrega.litrosRechazados > 0 ||
            context
                .watch<GestionGanaderaBloc>()
                .state
                .liquidaciones
                .any((l) => l.entregaId == entrega.id);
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
                  color: context.tono(LactoColors.superficie),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.tono(LactoColors.borde)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entrega.codigoLoteTrazabilidad,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: context.tono(LactoColors.textoSecundario),
                            ),
                          ),
                        ),
                        EstadoBadge.operativo(entrega.estadoOperativo),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${entrega.cantidadLitros.toStringAsFixed(1)} litros',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: context.tono(LactoColors.verdeProfundo),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fechaTexto,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 13,
                              color: context.tono(LactoColors.textoSecundario),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              _DetailCard(
                  titulo: 'Leche y cobro',
                  icono: Icons.receipt_long_outlined,
                  filas: [
                    _DetailRow(
                        'Declarado',
                        declarada == null
                            ? 'Sin declaración vinculada'
                            : '${declarada.litros} L'),
                    _DetailRow('Recibido', '${entrega.cantidadLitros} L'),
                    _DetailRow('Aceptado', '${entrega.litrosAceptados} L'),
                    _DetailRow('Rechazado', '${entrega.rechazoTotal} L'),
                    if (cobro == null)
                      const _DetailRow('Cuenta', 'Sin liquidación')
                    else ...[
                      _DetailRow('Abonos (${cobro.movimientos.length})',
                          'Bs ${cobro.totalPagadoBs.toStringAsFixed(2)}'),
                      _DetailRow('Por cobrar',
                          'Bs ${cobro.saldoPendienteBs.toStringAsFixed(2)}')
                    ]
                  ]),
              OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      final pdf = ComprobantePdfService();
                      await pdf.guardarOCompartir(
                          await pdf.generarBoletaAcopio(entrega,
                              nombreFinca: entrega.productorNombre),
                          nombreArchivo: 'boleta_acopio.pdf');
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text(
                                'No se pudo abrir la boleta. Vuelve a intentarlo.')));
                      }
                    }
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Guardar o compartir boleta')),
              FotoLocal('recepcion:$entregaId', 'Foto del comprobante'),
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
                  if (entrega.observaciones.trim().isNotEmpty)
                    _DetailRow('Observaciones', entrega.observaciones),
                ],
              ),
              const SizedBox(height: 14),
              if (entrega.origenOrdenoId != null) ...[
                BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
                  builder: (context, ganaderia) {
                    final matches = ganaderia.ordenos.where(
                      (o) => o.id == entrega.origenOrdenoId,
                    );
                    if (matches.isEmpty) {
                      return const _DetailCard(
                        titulo: 'Origen del volumen',
                        icono: Icons.water_drop_outlined,
                        filas: [
                          _DetailRow(
                            'Registro',
                            'Vinculado a un ordeño local pendiente de cargar.',
                          ),
                        ],
                      );
                    }
                    final ordeno = matches.first;
                    return _DetailCard(
                      titulo: 'Origen del volumen',
                      icono: Icons.water_drop_outlined,
                      filas: [
                        _DetailRow(
                          'Ordeño',
                          '${ordeno.turno.etiqueta} · ${DateFormat('dd/MM/yyyy · HH:mm').format(ordeno.fechaUtc.toLocal())}',
                        ),
                        _DetailRow(
                          'Volumen registrado',
                          '${ordeno.litros.toStringAsFixed(1)} L',
                        ),
                        if (ordeno.vacasEnOrdeno > 0)
                          _DetailRow(
                              'Vacas ordeñadas', '${ordeno.vacasEnOrdeno}'),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
              ],

              // Historial de controles de calidad (RF09 + RF10)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.tono(LactoColors.superficie),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.tono(LactoColors.borde)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.science_outlined,
                          size: 19,
                          color: context.tono(LactoColors.verdeProfundo),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Controles de calidad (${entrega.controlesCalidad.length})',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: context.tono(LactoColors.textoPrincipal),
                            ),
                          ),
                        ),
                        if (!cerrada)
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
                          color: context.tono(LactoColors.fondo),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: context.tono(LactoColors.borde)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 10,
                              runSpacing: 4,
                              children: [
                                Text(
                                  idx == 0
                                      ? 'Último control'
                                      : 'Control anterior',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        context.tono(LactoColors.verdeProfundo),
                                  ),
                                ),
                                Text(
                                  fEval,
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 11,
                                    color: context
                                        .tono(LactoColors.textoSecundario),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Temp: ${ctl.temperaturaCelsius.toStringAsFixed(1)} °C (${LactoValidators.etiquetaCadenaFrio(nivelFrio)})',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 13,
                                color: context.tono(LactoColors.textoPrincipal),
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
                                    ? context.tono(LactoColors.error)
                                    : context.tono(LactoColors.textoPrincipal),
                              ),
                            ),
                            if (ctl.motivoRechazo != null &&
                                ctl.motivoRechazo!.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Motivo rechazo: ${ctl.motivoRechazo}',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: context.tono(LactoColors.error),
                                ),
                              ),
                            ],
                            if (ctl.observaciones.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Nota: ${ctl.observaciones}',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12,
                                  color:
                                      context.tono(LactoColors.textoSecundario),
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

              if (!cerrada)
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
                        onPressed: () =>
                            _confirmarEliminacion(context, entrega),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: context.tono(LactoColors.error),
                          side: BorderSide(
                              color: context.tono(LactoColors.error)),
                        ),
                        icon:
                            const Icon(Icons.delete_outline_rounded, size: 18),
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
        color: context.tono(LactoColors.superficie),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.tono(LactoColors.borde)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono,
                  size: 18, color: context.tono(LactoColors.verdeProfundo)),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                titulo,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.tono(LactoColors.textoPrincipal),
                ),
              )),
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
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13,
                        color: context.tono(LactoColors.textoSecundario),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      fila.valor,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.tono(LactoColors.textoPrincipal),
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
