import 'package:flutter/material.dart';
import '../../widgets/jornada_v9.dart';
import '../../widgets/borrador_campo.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/configuracion_inicial_model.dart';

class InicioRapidoScreen extends StatefulWidget {
  const InicioRapidoScreen({
    super.key,
    required this.onGuardar,
    required this.onOmitir,
  });

  final Future<void> Function(ConfiguracionInicialModel configuracion)
      onGuardar;
  final Future<void> Function(ConfiguracionInicialModel configuracion) onOmitir;

  @override
  State<InicioRapidoScreen> createState() => _InicioRapidoScreenState();
}

class _InicioRapidoScreenState extends State<InicioRapidoScreen>
    with BorradorCampo<InicioRapidoScreen> {
  @override
  void initState() {
    super.initState();
    recuperar('inicio:alta', {'nombre': _nombre, 'precio': _precio});
  }

  @override
  Map<String, String> extras() => {'lugar': _municipio, 'meta': '$_objetivo'};
  @override
  void aplicarExtras(Map<String, String> datos) {
    if (_municipios.contains(datos['lugar'])) _municipio = datos['lugar']!;
    _objetivo = (int.tryParse(datos['meta'] ?? '') ?? 0).clamp(0, 6);
    _tipoOperacion = switch (_objetivo) {
      1 || 2 => TipoOperacion.centroAcopio,
      3 => TipoOperacion.queseria,
      _ => TipoOperacion.finca
    };
  }

  static const _municipios = [
    'San Lorenzo',
    'Cercado',
    'Padcaya',
    'Uriondo',
    'Entre Ríos',
    'Villa Montes',
  ];

  final _nombre = TextEditingController();
  final _precio = TextEditingController();
  String _municipio = _municipios.first;
  int _objetivo = 0;
  TipoOperacion _tipoOperacion = TipoOperacion.finca;
  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    super.dispose();
  }

  Future<void> _continuar() async {
    if (_guardando) return;
    final nombre = _nombre.text.trim();
    final precio = double.tryParse(_precio.text.replaceAll(',', '.'));
    if (nombre.isEmpty ||
        (_precio.text.trim().isNotEmpty &&
            (precio == null || !precio.isFinite || precio <= 0))) {
      setState(() => _error =
          'Escribe el nombre de la finca y un precio válido si lo conoces.');
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      final v = VistaV9.de(context);
      if (v != null) {
        await v.cambiar(_objetivo, v.avanzado, v.exterior, v.vibrar);
      }
      await widget.onGuardar(ConfiguracionInicialModel(
        nombreFinca: nombre,
        municipio: _municipio,
        precioReferenciaBs: precio,
        tipoOperacion: _tipoOperacion,
      ));
    } catch (error) {
      if (mounted) setState(() => _error = 'No se pudo guardar: $error');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _omitir() async {
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await widget.onOmitir(ConfiguracionInicialModel(
        nombreFinca:
            _nombre.text.trim().isEmpty ? 'Mi finca' : _nombre.text.trim(),
        municipio: _municipio,
        precioReferenciaBs: null,
        tipoOperacion: _tipoOperacion,
      ));
    } catch (error) {
      if (mounted) setState(() => _error = 'No se pudo continuar: $error');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.tono(LactoColors.fondo),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: LactoDecor.card(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: context.tono(LactoColors.azulTintaSuave),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(Icons.agriculture_rounded,
                        color: context.tono(LactoColors.azulTinta), size: 28),
                  ),
                  const SizedBox(height: 12),
                  aviso,
                  Text('Tu finca, lista para empezar',
                      style: TextStyle(
                        fontSize: 25,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: context.tono(LactoColors.textoPrincipal),
                      )),
                  const SizedBox(height: 8),
                  Text(
                    'Puedes completar lo que ya sabes. El precio es opcional y puedes entrar sin cargar ganado ni producción.',
                    style: TextStyle(
                        color: context.tono(LactoColors.grisNeutro),
                        height: 1.45),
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
                  objetivoVista(
                      _objetivo,
                      (n) => setState(() {
                            _objetivo = n;
                            anotar();
                            _tipoOperacion = switch (n) {
                              1 || 2 => TipoOperacion.centroAcopio,
                              3 => TipoOperacion.queseria,
                              _ => TipoOperacion.finca
                            };
                          })),
                  const SizedBox(height: 14),
                  TextField(
                    key: const Key('setup_price_field'),
                    controller: _precio,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Precio acordado (opcional)',
                      hintText: 'Déjalo vacío si todavía no lo sabes',
                      suffixText: 'Bs/L',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: TextStyle(
                            color: context.tono(LactoColors.rojoAlerta))),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      key: const Key('setup_start_button'),
                      onPressed: _guardando ? null : _continuar,
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor:
                            Theme.of(context).colorScheme.onPrimary,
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
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      key: const Key('setup_skip_button'),
                      onPressed: _guardando ? null : _omitir,
                      child: const Text('Ahora no, continuar sin configurar'),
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
