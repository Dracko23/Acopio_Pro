import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/ganaderia_models.dart';
import '../../bloc/acopio/acopio_bloc.dart';
import '../../bloc/ganaderia/gestion_ganadera_bloc.dart';

/// Perfil 1 (Tab 3): Hato individual, razas, producción opcional e historial sanitario.
class ProductorHatoScreen extends StatelessWidget {
  const ProductorHatoScreen({super.key});

  static const _razas = ['Holstein', 'Jersey', 'Criollo', 'Pardo Suizo'];

  Future<void> _abrirNuevoAnimal(
    BuildContext context,
    String productorId,
  ) async {
    final codigoCtrl = TextEditingController();
    final nombreCtrl = TextEditingController();
    final edadMesesCtrl = TextEditingController(text: '36');
    final prodCtrl = TextEditingController();
    final partosCtrl = TextEditingController(text: '1');
    final notasCtrl = TextEditingController();
    var raza = _razas.first;
    var estado = EstadoProductivoAnimal.enOrdeno;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Registrar animal en el hato',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('animal_codigo_field'),
                        controller: codigoCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Código / Arete *',
                          hintText: 'Ej. TJ-05',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        key: const Key('animal_nombre_field'),
                        controller: nombreCtrl,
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
                  initialValue: raza,
                  decoration: const InputDecoration(labelText: 'Raza'),
                  items: _razas
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => raza = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<EstadoProductivoAnimal>(
                  isExpanded: true,
                  initialValue: estado,
                  decoration:
                      const InputDecoration(labelText: 'Estado productivo'),
                  items: EstadoProductivoAnimal.values
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e.etiqueta),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => estado = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: edadMesesCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Edad aprox. (meses)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: partosCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Partos',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: prodCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Litros/día individual (opcional)',
                    hintText: 'Puedes dejarlo vacío',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notasCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notas (opcional)',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('btn_guardar_animal'),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Guardar animal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true && context.mounted) {
      final meses = int.tryParse(edadMesesCtrl.text) ?? 24;
      final prodInd = prodCtrl.text.trim().isEmpty
          ? null
          : double.tryParse(prodCtrl.text.replaceAll(',', '.'));
      context.read<GestionGanaderaBloc>().add(
            RegistrarAnimalEvent(
              productorId: productorId,
              codigoIdentificacion: codigoCtrl.text,
              nombre: nombreCtrl.text,
              raza: raza,
              fechaNacimientoUtc: DateTime.now()
                  .toUtc()
                  .subtract(Duration(days: meses * 30)),
              estadoProductivo: estado,
              produccionIndividualLitros: prodInd,
              totalPartos: int.tryParse(partosCtrl.text) ?? 0,
              notas: notasCtrl.text,
            ),
          );
    }

    codigoCtrl.dispose();
    nombreCtrl.dispose();
    edadMesesCtrl.dispose();
    prodCtrl.dispose();
    partosCtrl.dispose();
    notasCtrl.dispose();
  }

  Future<void> _abrirNuevoEventoSanitario(
    BuildContext context,
    AnimalHatoModel animal,
  ) async {
    final descCtrl = TextEditingController();
    final diasProxCtrl = TextEditingController(text: '30');
    var tipo = TipoEventoSanitario.vacunacion;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Evento sanitario · ${animal.nombre} (${animal.codigoIdentificacion})',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: LactoColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<TipoEventoSanitario>(
                  isExpanded: true,
                  initialValue: tipo,
                  decoration: const InputDecoration(labelText: 'Tipo de evento'),
                  items: TipoEventoSanitario.values
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(t.etiqueta),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => tipo = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Detalle (vacuna, CMT, parto o tratamiento) *',
                    hintText: 'Ej. Prueba CMT negativa en los 4 cuartos',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: diasProxCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Recordar próximo control en (días, opcional)',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Guardar evento sanitario'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true && context.mounted) {
      final diasProx = int.tryParse(diasProxCtrl.text);
      final ahora = DateTime.now().toUtc();
      context.read<GestionGanaderaBloc>().add(
            RegistrarEventoSanitarioEvent(
              animalId: animal.id,
              productorId: animal.productorId,
              tipo: tipo,
              fechaUtc: ahora,
              proximoEventoUtc: (diasProx != null && diasProx > 0)
                  ? ahora.add(Duration(days: diasProx))
                  : null,
              descripcion: descCtrl.text,
            ),
          );
    }

    descCtrl.dispose();
    diasProxCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GestionGanaderaBloc, GestionGanaderaState>(
      builder: (context, state) {
        final acopioState = context.watch<AcopioBloc>().state;
        final productorId = state.productorActivoId ??
            (acopioState.productores.isNotEmpty
                ? acopioState.productores.first.id
                : '');
        final animales = state.animalesProductorActivo;
        final eventos = state.eventosProductorActivo;

        final enOrdeno = animales
            .where((a) => a.estadoProductivo == EstadoProductivoAnimal.enOrdeno)
            .length;
        final secas = animales
            .where((a) => a.estadoProductivo == EstadoProductivoAnimal.seca)
            .length;

        return Scaffold(
          backgroundColor: LactoColors.fondo,
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('fab_nuevo_animal'),
            heroTag: 'fab_animal',
            onPressed: productorId.isEmpty
                ? null
                : () => _abrirNuevoAnimal(context, productorId),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo animal'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              const Text(
                'Hato y sanidad del ganado',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: LactoColors.textoPrincipal,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Control individual opcional, partos, vacunas y alertas de mastitis (CMT).',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12.5,
                  color: LactoColors.grisNeutro,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: LactoDecor.card(),
                child: Row(
                  children: [
                    Expanded(child: _stat('Total hato', '${animales.length}')),
                    Expanded(child: _stat('En ordeño', '$enOrdeno')),
                    Expanded(child: _stat('Secas', '$secas')),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (animales.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: LactoDecor.card(),
                  child: const Text(
                    'Aún no hay animales registrados en tu hato. Toca «Nuevo animal» para añadir tu primera vaca o vaquilla.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13.5,
                      color: LactoColors.grisNeutro,
                    ),
                  ),
                )
              else
                for (final animal in animales) ...[
                  _buildAnimalCard(
                    context,
                    animal,
                    eventos.where((e) => e.animalId == animal.id).toList(),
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
  ) {
    final esOrdeno = animal.estadoProductivo == EstadoProductivoAnimal.enOrdeno;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: LactoDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${animal.nombre} · ${animal.codigoIdentificacion}',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: LactoColors.textoPrincipal,
                      ),
                    ),
                    Text(
                      'Raza ${animal.raza} · Edad ${animal.edadTexto} · ${animal.totalPartos} partos',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        color: LactoColors.grisNeutro,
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
                      ? LactoColors.verdeSuave
                      : LactoColors.terracotaSuave,
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  animal.estadoProductivo.etiqueta,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: esOrdeno
                        ? LactoColors.verdeProductivo
                        : LactoColors.terracota,
                  ),
                ),
              ),
            ],
          ),
          if (animal.produccionIndividualLitros != null) ...[
            const SizedBox(height: 6),
            Text(
              'Producción individual registrada: ${animal.produccionIndividualLitros!.toStringAsFixed(1)} L/día',
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: LactoColors.verdeOscuro,
                fontFeatures: AppTheme.cifras,
              ),
            ),
          ],
          if (eventosAnimal.isNotEmpty) ...[
            const Divider(height: 16),
            for (final ev in eventosAnimal.take(2))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${ev.tipo.etiqueta} (${DateFormat('dd/MM').format(ev.fechaUtc.toLocal())}): ${ev.descripcion}',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    color: LactoColors.grisNeutro,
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
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 11,
            color: LactoColors.grisNeutro,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: LactoColors.verdeOscuro,
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }
}
