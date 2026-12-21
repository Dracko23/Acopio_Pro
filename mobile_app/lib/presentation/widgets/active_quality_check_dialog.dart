import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Confirmación activa en campo cuando existe alerta térmica o de alcohol.
///
/// Aplica Active Recall: oculta el criterio de referencia hasta que el operario
/// escribe qué acción corresponde tomar según el protocolo.
class ActiveQualityCheckDialog extends StatefulWidget {
  const ActiveQualityCheckDialog({
    super.key,
    required this.temperaturaCelsius,
    required this.pruebaAlcoholAprobada,
  });

  final double temperaturaCelsius;
  final bool pruebaAlcoholAprobada;

  @override
  State<ActiveQualityCheckDialog> createState() =>
      _ActiveQualityCheckDialogState();
}

class _ActiveQualityCheckDialogState extends State<ActiveQualityCheckDialog> {
  final _respuestaCtrl = TextEditingController();
  bool _revelada = false;

  @override
  void dispose() {
    _respuestaCtrl.dispose();
    super.dispose();
  }

  String get _situacion {
    if (!widget.pruebaAlcoholAprobada) {
      return 'La prueba de alcohol presentó coagulación. Antes de registrar la entrega, ¿qué acción corresponde según el protocolo de recepción?';
    }
    return 'La muestra registra ${widget.temperaturaCelsius.toStringAsFixed(1)} °C (por encima del umbral de alerta de demostración de 8,0 °C). ¿Cómo debes clasificar y documentar este lote?';
  }

  String get _criterioReferencia {
    if (!widget.pruebaAlcoholAprobada) {
      return 'Clasificar como «Rechazada», evitar mezclar la leche con el resto de la jornada y documentar el motivo del rechazo.';
    }
    return 'Ejemplo configurable: entre 8,1 y 10,0 °C se clasifica como «Observada»; sobre 10,0 °C corresponde «Rechazada» con motivo obligatorio.';
  }

  @override
  Widget build(BuildContext context) {
    final puedeRevelar = _respuestaCtrl.text.trim().length >= 3;

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.verified_user_outlined,
              color: context.tono(LactoColors.advertencia)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Verificación Operativa de Calidad',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _situacion,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: context.tono(LactoColors.textoPrincipal),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('dialog_recall_input'),
              controller: _respuestaCtrl,
              enabled: !_revelada,
              maxLines: 2,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Tu respuesta antes de confirmar',
                hintText: 'Describe la decisión operativa...',
              ),
            ),
            if (_revelada) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.tono(LactoColors.verdeSuave),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: context.tono(LactoColors.verdePrincipal)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Criterio de referencia (ejemplo configurable)',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.tono(LactoColors.verdeProfundo),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _criterioReferencia,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13,
                        color: context.tono(LactoColors.textoPrincipal),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        if (!_revelada)
          FilledButton(
            key: const Key('dialog_recall_reveal_btn'),
            onPressed:
                puedeRevelar ? () => setState(() => _revelada = true) : null,
            child: const Text('Revelar criterio'),
          )
        else
          ElevatedButton(
            key: const Key('dialog_recall_confirm_btn'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirmar y guardar'),
          ),
      ],
    );
  }
}
