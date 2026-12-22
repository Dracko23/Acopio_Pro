import 'package:lactoruta_tarija/presentation/widgets/vaca_campo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/acopio/acopio_event.dart';
import '../../bloc/acopio/acopio_state.dart';
import '../../widgets/estado_badge.dart';

/// Pestaña 3: Hato y Fincas — Ficha ganadera, sanidad del hato y liquidaciones
/// en Bolivianos (Bs.) por familia productora del Valle Central de Tarija.
class ProductoresScreen extends StatefulWidget {
  const ProductoresScreen({super.key, this.productorIdRestringido});

  /// Cuando se indica (ej. rol Productor), restringe la vista, totales y
  /// búsquedas exclusivamente a esta finca para evitar exponer saldos ajenos.
  final String? productorIdRestringido;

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

  Future<void> _mostrarDialogoNuevoProductor(AcopioState state) async {
    if (state.rutas.isEmpty) return;
    final bloc = context.read<AcopioBloc>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NuevoProductorSheet(
        rutas:
            state.rutas.map((r) => (id: r.id, nombre: r.nombreRuta)).toList(),
        onGuardar: ({
          required String rutaAcopioId,
          required String nombreCompleto,
          required String comunidad,
          required String documentoIdentidad,
          required String telefono,
          required String razaPredominante,
          required int totalCabezas,
          required int vacasEnOrdeno,
        }) {
          bloc.add(
            CrearProductorRapidoEvent(
              rutaAcopioId: rutaAcopioId,
              nombreCompleto: nombreCompleto,
              comunidad: comunidad,
              documentoIdentidad: documentoIdentidad,
              telefono: telefono,
              razaPredominante: razaPredominante,
              totalCabezas: totalCabezas,
              vacasEnOrdeno: vacasEnOrdeno,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AcopioBloc, AcopioState>(
      builder: (context, state) {
        final restringido = widget.productorIdRestringido;
        final baseProductores = restringido == null
            ? state.productores
            : state.productores.where((p) => p.id == restringido).toList();
        final productores = restringido == null
            ? state.productoresFiltrados
            : state.productoresFiltrados
                .where((p) => p.id == restringido)
                .toList();
        final totalCabezasVisibles =
            baseProductores.fold<int>(0, (s, p) => s + p.totalCabezas);
        final totalOrdenoVisibles =
            baseProductores.fold<int>(0, (s, p) => s + p.vacasEnOrdeno);
        final totalPorLiquidarVisibles = restringido == null
            ? state.totalValorLiquidacionBs
            : state.saldoPorCobrarProductorBs(restringido);

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 64,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(restringido == null ? 'Hato y Fincas' : 'Mi finca'),
                const SizedBox(height: 2),
                Text(
                  restringido == null
                      ? 'Ganado lechero, sanidad y liquidaciones (Bs.)'
                      : restringido.isEmpty
                          ? 'Sin finca autorizada. Configura tu finca primero.'
                          : 'Solo datos autorizados de tu finca',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                    color: context.tono(LactoColors.textoSecundario),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: restringido != null
              ? null
              : FloatingActionButton.extended(
                  key: const Key('productores_add_fab'),
                  heroTag: 'fab_productores',
                  onPressed: () => _mostrarDialogoNuevoProductor(state),
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: const Text('Nueva finca'),
                ),
          body: Column(
            children: [
              if (restringido == null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: context.tono(LactoColors.maizSuave),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: context
                          .tono(LactoColors.maizTexto)
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 16,
                        color: context.tono(LactoColors.maizTexto),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Vista multi-finca autorizada / entorno de laboratorio (no visible para productores).',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: context.tono(LactoColors.textoPrincipal),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Column(
                  children: [
                    // Resumen compacto del hato del valle (o solo la finca autorizada)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: LactoDecor.card(
                        context,
                        color: context.tono(LactoColors.superficie),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _resumenHatoItem(
                              'Fincas',
                              '${baseProductores.length}',
                            ),
                          ),
                          Expanded(
                            child: _resumenHatoItem(
                              'En ordeño',
                              '$totalOrdenoVisibles/$totalCabezasVisibles',
                            ),
                          ),
                          Expanded(
                            child: _resumenHatoItem(
                              'Por liquidar',
                              'Bs ${totalPorLiquidarVisibles.toStringAsFixed(0)}',
                              colorValor: context.tono(LactoColors.acentoTexto),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const Key('productores_search_field'),
                      controller: _searchCtrl,
                      onChanged: (v) => context
                          .read<AcopioBloc>()
                          .add(BuscarProductoresEvent(v)),
                      decoration: InputDecoration(
                        hintText: 'Buscar productor, comunidad o ruta...',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: context.tono(LactoColors.textoSecundario),
                        ),
                        suffixIcon: state.queryProductores.isNotEmpty
                            ? IconButton(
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
                  ],
                ),
              ),
              Expanded(
                child: productores.isEmpty
                    ? Center(
                        child: Text(
                          'No se encontraron fincas productoras.',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 14,
                            color: context.tono(LactoColors.textoSecundario),
                          ),
                        ),
                      )
                    : ListView.separated(
                        // Padding inferior 96px para que el FAB nunca tape la última tarjeta
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: productores.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final prod = productores[index];
                          final totalEnt = state.entregasDeProductor(prod.id);
                          final litrosProd =
                              state.litrosUtilesDeProductor(prod.id);
                          final saldoBs =
                              state.saldoPorCobrarProductorBs(prod.id);

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: LactoDecor.card(context),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Cabecera: Nombre + Comunidad + Sync Badge sin comprimir en 360px
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor:
                                          context.tono(LactoColors.verdeSuave),
                                      child: Text(
                                        prod.nombreCompleto.isNotEmpty
                                            ? prod.nombreCompleto[0]
                                                .toUpperCase()
                                            : 'P',
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontFamily,
                                          fontWeight: FontWeight.w700,
                                          color: context
                                              .tono(LactoColors.valleOscuro),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            prod.nombreCompleto,
                                            style: TextStyle(
                                              fontFamily: AppTheme.fontFamily,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: context.tono(
                                                  LactoColors.textoPrincipal),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${prod.comunidad} · ${prod.rutaNombre}',
                                            style: TextStyle(
                                              fontFamily: AppTheme.fontFamily,
                                              fontSize: 12,
                                              color: context.tono(
                                                  LactoColors.textoSecundario),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          EstadoBadge.sync(
                                            etiqueta: prod.estadoSync.valor,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                // Etiquetas del hato y estado sanitario (Wrap -> cero cortes)
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    _chipMeta(
                                      icono: Icons.agriculture_outlined,
                                      texto: 'Raza ${prod.razaPredominante}',
                                      bg: context.tono(LactoColors.fondo),
                                      fg: context
                                          .tono(LactoColors.textoPrincipal),
                                    ),
                                    Builder(
                                      builder: (_) {
                                        final sinEval = prod.estadoSanitarioHato
                                            .toLowerCase()
                                            .contains('sin evaluación');
                                        return _chipMeta(
                                          icono: prod.tieneAlertaSanitaria
                                              ? Icons.medical_services_outlined
                                              : sinEval
                                                  ? Icons.info_outline
                                                  : Icons.verified_outlined,
                                          texto: prod.estadoSanitarioHato,
                                          bg: prod.tieneAlertaSanitaria
                                              ? context
                                                  .tono(LactoColors.cobreSuave)
                                              : sinEval
                                                  ? context
                                                      .tono(LactoColors.fondo)
                                                  : context.tono(
                                                      LactoColors.verdeSuave),
                                          fg: prod.tieneAlertaSanitaria
                                              ? context.tono(LactoColors.cobre)
                                              : sinEval
                                                  ? context.tono(LactoColors
                                                      .textoSecundario)
                                                  : context.tono(
                                                      LactoColors.acentoTexto),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                const Divider(height: 1),
                                const SizedBox(height: 10),
                                // 3 columnas completas: Hato, Entregas/Litros y Saldo por cobrar en Bs.
                                Row(
                                  children: [
                                    Expanded(
                                      child: _colMetrica(
                                        'Ordeño / Hato',
                                        '${prod.vacasEnOrdeno}/${prod.totalCabezas} vacas',
                                        '${prod.promedioLitrosVaca.toStringAsFixed(1)} L/vaca/día',
                                      ),
                                    ),
                                    Expanded(
                                      child: _colMetrica(
                                        'Entregas',
                                        '$totalEnt reg.',
                                        '${litrosProd.toStringAsFixed(1)} L útiles',
                                      ),
                                    ),
                                    Expanded(
                                      child: _colMetrica(
                                        'Saldo por cobrar',
                                        'Bs ${saldoBs.toStringAsFixed(2)}',
                                        prod.codigoProductor,
                                        colorValor: saldoBs > 0
                                            ? context
                                                .tono(LactoColors.acentoTexto)
                                            : context.tono(
                                                LactoColors.textoSecundario),
                                      ),
                                    ),
                                  ],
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

  Widget _resumenHatoItem(
    String label,
    String valor, {
    Color? colorValor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 11,
            color: context.tono(LactoColors.textoSecundario),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          valor,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: colorValor ?? context.tono(LactoColors.textoPrincipal),
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }

  Widget _chipMeta({
    required IconData icono,
    required String texto,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LactoRadius.pill),
        border: Border.all(color: fg.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icono == Icons.agriculture_outlined
              ? const VacaCampo(size: 22)
              : Icon(icono, size: 16, color: fg),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              texto,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _colMetrica(
    String label,
    String valor,
    String sub, {
    Color? colorValor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 10.5,
            color: context.tono(LactoColors.textoSecundario),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          valor,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: colorValor ?? context.tono(LactoColors.textoPrincipal),
            fontFeatures: AppTheme.cifras,
          ),
        ),
        Text(
          sub,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 10.5,
            color: context.tono(LactoColors.textoSecundario),
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }
}

class _NuevoProductorSheet extends StatefulWidget {
  const _NuevoProductorSheet({
    required this.rutas,
    required this.onGuardar,
  });

  final List<({String id, String nombre})> rutas;
  final void Function({
    required String rutaAcopioId,
    required String nombreCompleto,
    required String comunidad,
    required String documentoIdentidad,
    required String telefono,
    required String razaPredominante,
    required int totalCabezas,
    required int vacasEnOrdeno,
  }) onGuardar;

  @override
  State<_NuevoProductorSheet> createState() => _NuevoProductorSheetState();
}

class _NuevoProductorSheetState extends State<_NuevoProductorSheet> {
  final _nombreCtrl = TextEditingController();
  final _comunidadCtrl = TextEditingController();
  final _ciCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _cabezasCtrl = TextEditingController(text: '20');
  final _ordenoCtrl = TextEditingController(text: '14');
  late String _rutaId;
  String _raza = 'Holstein';

  static const _razas = [
    'Holstein',
    'Jersey',
    'Criollo Tarijeño',
    'Pardo Suizo',
    'Holstein / Jersey',
  ];

  @override
  void initState() {
    super.initState();
    _rutaId = widget.rutas.first.id;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _comunidadCtrl.dispose();
    _ciCtrl.dispose();
    _telCtrl.dispose();
    _cabezasCtrl.dispose();
    _ordenoCtrl.dispose();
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
              'Registrar finca y productor',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Puedes guardar sin conexión.',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12,
                color: context.tono(LactoColors.textoSecundario),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre completo del productor *',
                hintText: 'Ej. Doña Felicidad Márquez',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _comunidadCtrl,
              decoration: const InputDecoration(
                labelText: 'Comunidad en Tarija *',
                hintText: 'Ej. Sella Méndez, Rancho Norte, Erquis, Padcaya',
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _rutaId,
              decoration: const InputDecoration(
                labelText: 'Ruta de recolección',
              ),
              items: widget.rutas
                  .map(
                    (r) => DropdownMenuItem(
                      value: r.id,
                      child: Text(r.nombre, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _rutaId = v);
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _raza,
              decoration: const InputDecoration(
                labelText: 'Raza predominante del hato',
              ),
              items: _razas
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _raza = v);
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ordenoCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Vacas en ordeño',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _cabezasCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Total cabezas',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ciCtrl,
                    decoration: const InputDecoration(
                      labelText: 'CI (opcional)',
                      hintText: '5012345 TJ',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _telCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono',
                      hintText: '729...',
                    ),
                  ),
                ),
              ],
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
                      final vacasOrdeno =
                          int.tryParse(_ordenoCtrl.text.trim()) ?? 12;
                      final totalCabezas =
                          int.tryParse(_cabezasCtrl.text.trim()) ?? 18;
                      widget.onGuardar(
                        rutaAcopioId: _rutaId,
                        nombreCompleto: _nombreCtrl.text,
                        comunidad: _comunidadCtrl.text,
                        documentoIdentidad: _ciCtrl.text,
                        telefono: _telCtrl.text,
                        razaPredominante: _raza,
                        totalCabezas: totalCabezas,
                        vacasEnOrdeno: vacasOrdeno,
                      );
                      Navigator.of(context).pop();
                    },
                    child: const Text('Guardar finca'),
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
