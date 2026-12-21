import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/importacion_planilla_models.dart';
import '../../domain/repositories/importacion_repository.dart';
import '../bloc/acopio/acopio_bloc.dart';
import '../bloc/acopio/acopio_event.dart';

/// Hoja modal para importar una planilla real de recolección de ruta (CSV o JSON).
///
/// El parseo y validación sanitaria corren en `Isolate.run()` y las filas válidas
/// se persisten atómicamente en SQLite (`entregas_leche` + `controles_calidad`)
/// con `estadoSync = 'PENDIENTE'`.
class ImportarPlanillaSheet extends StatefulWidget {
  const ImportarPlanillaSheet({
    super.key,
    required this.importacionRepository,
    required this.jornadaId,
    required this.recolectorId,
  });

  final ImportacionRepository importacionRepository;
  final String jornadaId;
  final String recolectorId;

  @override
  State<ImportarPlanillaSheet> createState() => _ImportarPlanillaSheetState();
}

class _ImportarPlanillaSheetState extends State<ImportarPlanillaSheet> {
  final _contenidoCtrl = TextEditingController();
  bool _procesando = false;
  ResumenImportacionPersistida? _resumen;
  String? _error;

  static const String _plantillaJornadaCsv =
      'codigo_productor,litros,temperatura_c,tipo_envase,prueba_alcohol,densidad,observaciones\n'
      'PROD-LR-001,48.5,3.9,Bidón Acero Inoxidable,SI,1.031,Ruta San Lorenzo madrugada\n'
      'PROD-LR-002,62.0,4.2,Bidón Acero Inoxidable,SI,1.030,Canasmoro turno mañana\n'
      'PROD-LR-004,35.5,5.8,Tanque Frío Móvil,SI,1.029,Tomatitas control normal';

  @override
  void dispose() {
    _contenidoCtrl.dispose();
    super.dispose();
  }

  Future<void> _ejecutarImportacion() async {
    final texto = _contenidoCtrl.text.trim();
    if (texto.isEmpty) {
      setState(() {
        _error =
            'Pega el contenido CSV o JSON de la planilla antes de importar.';
      });
      return;
    }

    setState(() {
      _procesando = true;
      _error = null;
      _resumen = null;
    });

    try {
      final resumen = await widget.importacionRepository.importarPlanillaRuta(
        contenido: texto,
        jornadaId: widget.jornadaId,
        recolectorId: widget.recolectorId,
      );
      if (!mounted) return;

      if (resumen.entregasGuardadas > 0) {
        context.read<AcopioBloc>().add(const CargarAcopioEvent());
      }

      setState(() {
        _procesando = false;
        _resumen = resumen;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _procesando = false;
        _error = 'No se pudo procesar la planilla: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: context.tono(LactoColors.borde),
                  borderRadius: BorderRadius.circular(LactoRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.upload_file_outlined,
                  size: 20,
                  color: context.tono(LactoColors.acentoTexto),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Importar planilla CSV',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: context.tono(LactoColors.textoPrincipal),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar',
                  onPressed: _procesando ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            Text(
              'Valida entregas de ruta en segundo plano (Isolate.run) y guarda las '
              'filas válidas en SQLite separando cualquier fila inconsistente.',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12.5,
                color: context.tono(LactoColors.textoSecundario),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const Key('btn_cargar_plantilla_csv'),
                onPressed: _procesando
                    ? null
                    : () {
                        _contenidoCtrl.text = _plantillaJornadaCsv;
                        setState(() => _error = null);
                      },
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.description_outlined, size: 16),
                label: const Text(
                  'Insertar plantilla de jornada',
                  style: TextStyle(fontSize: 12.5),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('input_planilla_csv'),
              controller: _contenidoCtrl,
              maxLines: 6,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: context.tono(LactoColors.textoPrincipal),
              ),
              decoration: const InputDecoration(
                hintText:
                    'codigo_productor,litros,temperatura_c,tipo_envase\nPROD-LR-001,45.0,4.0,Bidón Acero Inoxidable',
                alignLabelWithHint: true,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: LactoDecor.banner(
                  fondo: context.tono(LactoColors.errorSuave),
                  acento: context.tono(LactoColors.error),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    color: context.tono(LactoColors.error),
                  ),
                ),
              ),
            ],
            if (_resumen != null) ...[
              const SizedBox(height: 12),
              _buildResumen(_resumen!),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('btn_confirmar_importacion_csv'),
                onPressed: _procesando ? null : _ejecutarImportacion,
                icon: _procesando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.8,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_rounded, size: 18),
                label: Text(
                  _procesando
                      ? 'Validando e importando...'
                      : 'Validar e importar a SQLite',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResumen(ResumenImportacionPersistida resumen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: LactoDecor.banner(
            fondo: context.tono(LactoColors.verdeSuave),
            acento: context.tono(LactoColors.acento),
          ),
          child: Text(
            '${resumen.entregasGuardadas} entregas guardadas '
            '(${resumen.totalLitrosValidos.toStringAsFixed(1)} L) · '
            '${resumen.incidencias.length} incidencias aisladas · '
            '${resumen.tiempoProcesamientoMs} ms',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: context.tono(LactoColors.acentoTexto),
              fontFeatures: AppTheme.cifras,
            ),
          ),
        ),
        if (resumen.incidencias.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: LactoDecor.banner(
              fondo: context.tono(LactoColors.advertenciaSuave),
              acento: context.tono(LactoColors.advertencia),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filas apartadas para revisión',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: context.tono(LactoColors.advertencia),
                  ),
                ),
                const SizedBox(height: 4),
                for (final inc in resumen.incidencias.take(5))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      'Fila ${inc.numeroFila}: ${inc.motivo}',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 11.5,
                        color: context.tono(LactoColors.textoPrincipal),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
