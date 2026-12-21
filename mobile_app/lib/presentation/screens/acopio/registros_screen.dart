import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/entrega_con_calidad.dart';
import '../../../domain/repositories/importacion_repository.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../widgets/entrega_card.dart';
import '../../widgets/importar_planilla_sheet.dart';
import 'entrega_detail_screen.dart';

/// Pantalla 3 (RF04, RF05, RF06): Listado de entregas con búsqueda por productor,
/// filtros por fecha/estado e importación masiva de planillas CSV en Isolate.
class RegistrosScreen extends StatefulWidget {
  const RegistrosScreen({
    super.key,
    required this.onNuevaEntrega,
    this.importacionRepository,
    this.onGenerarBoleta,
    this.productorIdRestringido,
  });

  final VoidCallback onNuevaEntrega;
  final ImportacionRepository? importacionRepository;
  final ValueChanged<EntregaConCalidad>? onGenerarBoleta;

  /// Si está definido (rol Productor), solo muestra entregas de esa finca.
  final String? productorIdRestringido;

  @override
  State<RegistrosScreen> createState() => _RegistrosScreenState();
}

class _RegistrosScreenState extends State<RegistrosScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _abrirImportacionCsv(BuildContext context, AcopioState state) {
    final repo = widget.importacionRepository;
    final jornada = state.jornadaActiva;
    if (repo == null || jornada == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<AcopioBloc>(),
        child: ImportarPlanillaSheet(
          importacionRepository: repo,
          jornadaId: jornada.id,
          recolectorId: jornada.recolectorId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Acopio de leche'),
            const SizedBox(height: 2),
            Text(
              'Recepciones y calidad',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                color: context.tono(LactoColors.textoSecundario),
              ),
            ),
          ],
        ),
        actions: [
          if (widget.importacionRepository != null &&
              widget.productorIdRestringido != '')
            BlocBuilder<AcopioBloc, AcopioState>(
              buildWhen: (prev, curr) =>
                  prev.jornadaActiva != curr.jornadaActiva,
              builder: (context, state) {
                return TextButton.icon(
                  key: const Key('btn_importar_planilla_csv'),
                  onPressed: state.jornadaActiva == null
                      ? null
                      : () => _abrirImportacionCsv(context, state),
                  icon: const Icon(Icons.upload_file_outlined, size: 17),
                  label: const Text('Importar CSV'),
                );
              },
            ),
        ],
      ),
      floatingActionButton: widget.productorIdRestringido == ''
          ? null
          : FloatingActionButton.extended(
        key: const Key('entregas_add_fab'),
        heroTag: 'fab_entregas',
        onPressed: widget.onNuevaEntrega,
        icon: const Icon(Icons.add),
        label: const Text(
          'Nueva entrega',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: BlocBuilder<AcopioBloc, AcopioState>(
        builder: (context, state) {
          if (_searchCtrl.text != state.queryBusqueda) {
            _searchCtrl.value = TextEditingValue(
              text: state.queryBusqueda,
              selection: TextSelection.collapsed(
                offset: state.queryBusqueda.length,
              ),
            );
          }

          final restringido = widget.productorIdRestringido;
          final lista = restringido == null
              ? state.entregasFiltradas
              : state.entregasFiltradas
                  .where((e) => e.productorId == restringido)
                  .toList();

          return Column(
            children: [
              Container(
                color: context.tono(LactoColors.superficie),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      key: const Key('registros_search_field'),
                      controller: _searchCtrl,
                      onChanged: (value) => context
                          .read<AcopioBloc>()
                          .add(BuscarEntregasEvent(value)),
                      decoration: InputDecoration(
                        hintText: 'Buscar productor, comunidad o lote...',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: context.tono(LactoColors.textoSecundario),
                        ),
                        suffixIcon: state.queryBusqueda.isNotEmpty
                            ? IconButton(
                                tooltip: 'Limpiar búsqueda',
                                onPressed: () {
                                  _searchCtrl.clear();
                                  context
                                      .read<AcopioBloc>()
                                      .add(const BuscarEntregasEvent(''));
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Filtro por fecha (RF06)
                    SizedBox(
                      height: 34,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: FiltroFecha.values.map((f) {
                            final selected = state.filtroFecha == f;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                key: Key('fecha_${f.name}'),
                                selected: selected,
                                selectedColor:
                                    context.tono(LactoColors.azulSuave),
                                label: Text(f.etiqueta),
                                onSelected: (_) => context
                                    .read<AcopioBloc>()
                                    .add(CambiarFiltroFechaEvent(f)),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Filtro por estado operativo / sync (RF06)
                    SizedBox(
                      height: 36,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: FiltroAcopio.values.map((filtro) {
                            final selected = state.filtroActivo == filtro;
                            final conteo = switch (filtro) {
                              FiltroAcopio.todos => state.totalEntregas,
                              FiltroAcopio.aceptadas => state.totalAceptadas,
                              FiltroAcopio.observadas => state.totalObservadas,
                              FiltroAcopio.rechazadas => state.totalRechazadas,
                              FiltroAcopio.pendienteRevision =>
                                state.totalPendienteRevision,
                              FiltroAcopio.sinEnviar => state.totalSinEnviar,
                            };
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                key: Key('filtro_${filtro.name}'),
                                selected: selected,
                                label: Text('${filtro.etiqueta} ($conteo)'),
                                onSelected: (_) => context
                                    .read<AcopioBloc>()
                                    .add(CambiarFiltroAcopioEvent(filtro)),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: context.tono(LactoColors.borde)),
              Expanded(
                child: state.status == AcopioStatus.cargando &&
                        state.entregas.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : lista.isEmpty
                        ? _EmptyRegistrosState(
                            hayFiltros: state.queryBusqueda.isNotEmpty ||
                                state.filtroActivo != FiltroAcopio.todos ||
                                state.filtroFecha != FiltroFecha.todas,
                            onLimpiarFiltros: () {
                              _searchCtrl.clear();
                              final bloc = context.read<AcopioBloc>();
                              bloc.add(const BuscarEntregasEvent(''));
                              bloc.add(
                                const CambiarFiltroAcopioEvent(
                                  FiltroAcopio.todos,
                                ),
                              );
                              bloc.add(
                                const CambiarFiltroFechaEvent(
                                  FiltroFecha.todas,
                                ),
                              );
                            },
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                            itemCount: lista.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final entrega = lista[index];
                              return EntregaCard(
                                entrega: entrega,
                                onGenerarBoleta: widget.onGenerarBoleta == null
                                    ? null
                                    : () => widget.onGenerarBoleta!(entrega),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => EntregaDetailScreen(
                                      entregaId: entrega.id,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyRegistrosState extends StatelessWidget {
  const _EmptyRegistrosState({
    required this.hayFiltros,
    required this.onLimpiarFiltros,
  });

  final bool hayFiltros;
  final VoidCallback onLimpiarFiltros;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hayFiltros ? Icons.search_off_rounded : Icons.inbox_outlined,
              size: 46,
              color: context.tono(LactoColors.textoSecundario),
            ),
            const SizedBox(height: 12),
            Text(
              hayFiltros
                  ? 'No hay entregas que coincidan con los filtros'
                  : 'Aún no hay entregas registradas',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hayFiltros
                  ? 'Prueba con otro productor, fecha o limpia los filtros activos.'
                  : 'Pulsa «Nueva entrega» para registrar la primera recepción.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 13,
                color: context.tono(LactoColors.textoSecundario),
              ),
            ),
            if (hayFiltros) ...[
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: onLimpiarFiltros,
                child: const Text('Limpiar filtros'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
