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

  Future<void> _abrirNuevoAnimal(
    BuildContext context,
    String productorId,
  ) async {
    final res = await showModalBottomSheet<_AnimalFormResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AnimalModalForm(),
    );

    if (res != null && context.mounted) {
      context.read<GestionGanaderaBloc>().add(
            RegistrarAnimalEvent(
              productorId: productorId,
              codigoIdentificacion: res.codigo,
              nombre: res.nombre,
              raza: res.raza,
              fechaNacimientoUtc: DateTime.now()
                  .toUtc()
                  .subtract(Duration(days: res.edadMeses * 30)),
              estadoProductivo: res.estado,
              produccionIndividualLitros: res.produccionIndividual,
              totalPartos: res.partos,
              notas: res.notas,
            ),
          );
    }
  }

  Future<void> _abrirNuevoEventoSanitario(
    BuildContext context,
    AnimalHatoModel animal,
  ) async {
    final res = await showModalBottomSheet<_EventoFormResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EventoSanitarioModalForm(animal: animal),
    );

    if (res != null && context.mounted) {
      final ahora = DateTime.now().toUtc();
      context.read<GestionGanaderaBloc>().add(
            RegistrarEventoSanitarioEvent(
              animalId: animal.id,
              productorId: animal.productorId,
              tipo: res.tipo,
              fechaUtc: ahora,
              proximoEventoUtc: res.diasProximo != null && res.diasProximo! > 0
                  ? ahora.add(Duration(days: res.diasProximo!))
                  : null,
              descripcion: res.descripcion,
            ),
          );
    }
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
                      : LactoColors.maizSuave,
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
                child: Text(
                  animal.estadoProductivo.etiqueta,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: esOrdeno
                        ? LactoColors.verdeFuncional
                        : LactoColors.maizTexto,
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
                color: LactoColors.azulTinta,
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
            color: LactoColors.azulTinta,
            fontFeatures: AppTheme.cifras,
          ),
        ),
      ],
    );
  }
}

class _AnimalFormResult {
  const _AnimalFormResult({
    required this.codigo,
    required this.nombre,
    required this.raza,
    required this.estado,
    required this.edadMeses,
    required this.partos,
    this.produccionIndividual,
    required this.notas,
  });

  final String codigo;
  final String nombre;
  final String raza;
  final EstadoProductivoAnimal estado;
  final int edadMeses;
  final int partos;
  final double? produccionIndividual;
  final String notas;
}

class _AnimalModalForm extends StatefulWidget {
  const _AnimalModalForm();

  @override
  State<_AnimalModalForm> createState() => _AnimalModalFormState();
}

class _AnimalModalFormState extends State<_AnimalModalForm> {
  static const _razas = ['Holstein', 'Jersey', 'Criollo', 'Pardo Suizo'];

  final _codigoCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final _edadMesesCtrl = TextEditingController(text: '36');
  final _prodCtrl = TextEditingController();
  final _partosCtrl = TextEditingController(text: '1');
  final _notasCtrl = TextEditingController();
  String _raza = _razas.first;
  EstadoProductivoAnimal _estado = EstadoProductivoAnimal.enOrdeno;

  @override
  void dispose() {
    _codigoCtrl.dispose();
    _nombreCtrl.dispose();
    _edadMesesCtrl.dispose();
    _prodCtrl.dispose();
    _partosCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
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
                    controller: _codigoCtrl,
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
                    controller: _nombreCtrl,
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
              initialValue: _raza,
              decoration: const InputDecoration(labelText: 'Raza'),
              items: _razas
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _raza = v);
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<EstadoProductivoAnimal>(
              isExpanded: true,
              initialValue: _estado,
              decoration: const InputDecoration(labelText: 'Estado productivo'),
              items: EstadoProductivoAnimal.values
                  .map(
                    (e) => DropdownMenuItem(value: e, child: Text(e.etiqueta)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _estado = v);
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _edadMesesCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Edad aprox. (meses)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _partosCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Partos'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _prodCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Litros/día individual (opcional)',
                hintText: 'Puedes dejarlo vacío',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notasCtrl,
              decoration: const InputDecoration(labelText: 'Notas (opcional)'),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('btn_guardar_animal'),
                onPressed: () {
                  final prodInd = _prodCtrl.text.trim().isEmpty
                      ? null
                      : double.tryParse(_prodCtrl.text.replaceAll(',', '.'));
                  Navigator.of(context).pop(
                    _AnimalFormResult(
                      codigo: _codigoCtrl.text,
                      nombre: _nombreCtrl.text,
                      raza: _raza,
                      estado: _estado,
                      edadMeses: int.tryParse(_edadMesesCtrl.text) ?? 24,
                      partos: int.tryParse(_partosCtrl.text) ?? 0,
                      produccionIndividual: prodInd,
                      notas: _notasCtrl.text,
                    ),
                  );
                },
                child: const Text('Guardar animal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventoFormResult {
  const _EventoFormResult({
    required this.tipo,
    required this.descripcion,
    this.diasProximo,
  });

  final TipoEventoSanitario tipo;
  final String descripcion;
  final int? diasProximo;
}

class _EventoSanitarioModalForm extends StatefulWidget {
  const _EventoSanitarioModalForm({required this.animal});

  final AnimalHatoModel animal;

  @override
  State<_EventoSanitarioModalForm> createState() =>
      _EventoSanitarioModalFormState();
}

class _EventoSanitarioModalFormState extends State<_EventoSanitarioModalForm> {
  final _descCtrl = TextEditingController();
  final _diasProxCtrl = TextEditingController(text: '30');
  TipoEventoSanitario _tipo = TipoEventoSanitario.vacunacion;

  @override
  void dispose() {
    _descCtrl.dispose();
    _diasProxCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Evento sanitario · ${widget.animal.nombre} (${widget.animal.codigoIdentificacion})',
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
              initialValue: _tipo,
              decoration: const InputDecoration(labelText: 'Tipo de evento'),
              items: TipoEventoSanitario.values
                  .map(
                    (t) => DropdownMenuItem(value: t, child: Text(t.etiqueta)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _tipo = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                labelText: 'Detalle (vacuna, CMT, parto o tratamiento) *',
                hintText: 'Ej. Prueba CMT negativa en los 4 cuartos',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _diasProxCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Recordar próximo control en (días, opcional)',
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    _EventoFormResult(
                      tipo: _tipo,
                      descripcion: _descCtrl.text,
                      diasProximo: int.tryParse(_diasProxCtrl.text),
                    ),
                  );
                },
                child: const Text('Guardar evento sanitario'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
