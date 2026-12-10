import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../widgets/estado_badge.dart';

/// Pantalla 2 (RF01 y RF02): Padrón local de productores lecheros con búsqueda y alta offline.
class ProductoresScreen extends StatefulWidget {
  const ProductoresScreen({super.key});

  @override
  State<ProductoresScreen> createState() => _ProductoresScreenState();
}

class _ProductoresScreenState extends State<ProductoresScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _abrirDialogoNuevoProductor(AcopioState state) async {
    if (state.rutas.isEmpty) return;

    final nombreCtrl = TextEditingController();
    final comunidadCtrl = TextEditingController();
    final ciCtrl = TextEditingController();
    final telCtrl = TextEditingController();
    var rutaId = state.rutas.first.id;
    String? errorLocal;

    final guardado = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setModalState) => AlertDialog(
          title: const Text('Registrar productor'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const Key('prod_nombre_field'),
                  controller: nombreCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo *',
                    hintText: 'Ej. Rosaura Gutiérrez',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('prod_comunidad_field'),
                  controller: comunidadCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Comunidad *',
                    hintText: 'Ej. Erquis, Coimata, Tolomosa...',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: rutaId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Ruta asignada'),
                  items: state.rutas
                      .map(
                        (r) => DropdownMenuItem(
                          value: r.id,
                          child: Text(
                            r.nombreRuta,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => rutaId = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('prod_ci_field'),
                  controller: ciCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Documento de identidad (opcional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('prod_tel_field'),
                  controller: telCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono (opcional)',
                  ),
                ),
                if (errorLocal != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorLocal!,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      color: LactoColors.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              key: const Key('prod_guardar_btn'),
              onPressed: () {
                if (nombreCtrl.text.trim().length < 3 ||
                    comunidadCtrl.text.trim().isEmpty) {
                  setModalState(() {
                    errorLocal =
                        'Ingresa al menos nombre completo (3 letras) y comunidad.';
                  });
                  return;
                }
                Navigator.of(dialogCtx).pop(true);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (guardado == true && mounted) {
      context.read<AcopioBloc>().add(
            CrearProductorRapidoEvent(
              rutaAcopioId: rutaId,
              nombreCompleto: nombreCtrl.text.trim(),
              comunidad: comunidadCtrl.text.trim(),
              documentoIdentidad: ciCtrl.text.trim(),
              telefono: telCtrl.text.trim(),
            ),
          );
    }

    nombreCtrl.dispose();
    comunidadCtrl.dispose();
    ciCtrl.dispose();
    telCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AcopioBloc, AcopioState>(
      builder: (context, state) {
        final productores = state.productoresFiltrados;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Productores lecheros'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('productores_add_fab'),
            heroTag: 'fab_productores',
            onPressed: () => _abrirDialogoNuevoProductor(state),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Nuevo productor'),
          ),
          body: Column(
            children: [
              Container(
                color: LactoColors.superficie,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: TextField(
                  key: const Key('productores_search_field'),
                  controller: _searchCtrl,
                  onChanged: (value) => context
                      .read<AcopioBloc>()
                      .add(BuscarProductoresEvent(value)),
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre, comunidad, código o ruta...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: LactoColors.textoSecundario,
                    ),
                    suffixIcon: state.queryProductores.isNotEmpty
                        ? IconButton(
                            tooltip: 'Limpiar',
                            onPressed: () {
                              _searchCtrl.clear();
                              context
                                  .read<AcopioBloc>()
                                  .add(const BuscarProductoresEvent(''));
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
              ),
              const Divider(height: 1, color: LactoColors.borde),
              Expanded(
                child: productores.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No se encontraron productores con ese criterio.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 14,
                              color: LactoColors.textoSecundario,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
                        itemCount: productores.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final prod = productores[index];
                          final totalEnt = state.entregasDeProductor(prod.id);

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: LactoColors.superficie,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: LactoColors.borde),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: LactoColors.verdeSuave,
                                  child: Text(
                                    prod.nombreCompleto.isNotEmpty
                                        ? prod.nombreCompleto[0].toUpperCase()
                                        : 'P',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontWeight: FontWeight.w800,
                                      color: LactoColors.verdeProfundo,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        prod.nombreCompleto,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: AppTheme.fontFamily,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: LactoColors.textoPrincipal,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${prod.codigoProductor} · ${prod.comunidad}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: AppTheme.fontFamily,
                                          fontSize: 12,
                                          color: LactoColors.textoSecundario,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${prod.rutaNombre} · $totalEnt entrega(s)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: AppTheme.fontFamily,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: LactoColors.verdePrincipal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                EstadoBadge.sync(
                                  etiqueta: prod.estadoSync.valor,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
