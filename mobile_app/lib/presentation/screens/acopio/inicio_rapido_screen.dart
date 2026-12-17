import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/configuracion_inicial_model.dart';

class InicioRapidoScreen extends StatefulWidget {
  const InicioRapidoScreen({super.key, required this.onGuardar});

  final Future<void> Function(ConfiguracionInicialModel configuracion)
      onGuardar;

  @override
  State<InicioRapidoScreen> createState() => _InicioRapidoScreenState();
}

class _InicioRapidoScreenState extends State<InicioRapidoScreen> {
  static const _municipios = [
    'San Lorenzo',
    'Cercado',
    'Padcaya',
    'Uriondo',
    'Entre Ríos',
    'Villa Montes',
  ];

  final _nombre = TextEditingController();
  final _precio = TextEditingController(text: '3.80');
  String _municipio = _municipios.first;
  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    super.dispose();
  }

  Future<void> _continuar() async {
    final nombre = _nombre.text.trim();
    final precio = double.tryParse(_precio.text.replaceAll(',', '.'));
    if (nombre.isEmpty || precio == null || precio <= 0) {
      setState(() => _error = 'Completa el nombre y un precio mayor a cero.');
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await widget.onGuardar(ConfiguracionInicialModel(
        nombreFinca: nombre,
        municipio: _municipio,
        precioReferenciaBs: precio,
      ));
    } catch (error) {
      if (mounted) setState(() => _error = 'No se pudo guardar: $error');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LactoColors.fondo,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: LactoDecor.card(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF1EC),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.agriculture_rounded,
                        color: Color(0xFF17324A), size: 28),
                  ),
                  const SizedBox(height: 22),
                  const Text('Tu finca, lista para empezar',
                      style: TextStyle(
                        fontSize: 25,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF25333B),
                      )),
                  const SizedBox(height: 8),
                  const Text(
                    'Configura estos datos una sola vez. Luego podrás registrar ordeños, entregas y tus cuentas.',
                    style: TextStyle(color: Color(0xFF5A6B75), height: 1.45),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    key: const Key('setup_name_field'),
                    controller: _nombre,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de la finca o responsable',
                      prefixIcon: Icon(Icons.home_work_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    key: const Key('setup_municipality_dropdown'),
                    isExpanded: true,
                    value: _municipio,
                    decoration: const InputDecoration(
                      labelText: 'Municipio',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    items: _municipios
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _municipio = value ?? _municipios.first),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const Key('setup_price_field'),
                    controller: _precio,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Precio de referencia',
                      suffixText: 'Bs/L',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: const TextStyle(color: Color(0xFFB42318))),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      key: const Key('setup_start_button'),
                      onPressed: _guardando ? null : _continuar,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFC66A43),
                        foregroundColor: Colors.white,
                      ),
                      icon: _guardando
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.arrow_forward_rounded),
                      label: Text(_guardando ? 'Guardando…' : 'Comenzar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
