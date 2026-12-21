import 'package:lactoruta_tarija/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Encabezado breve de móvil: sección actual, ubicación y acceso a alertas.
class PerfilHeaderBar extends StatelessWidget {
  const PerfilHeaderBar({
    super.key,
    required this.titulo,
    required this.municipio,
    required this.alertas,
    required this.onAbrirAlertas,
    required this.onActividad,
  });

  final String titulo;
  final String municipio;
  final int alertas;
  final VoidCallback onAbrirAlertas;
  final VoidCallback onActividad;

  @override
  Widget build(BuildContext context) => Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: context.tono(Colors.white),
          border: Border(
              bottom: BorderSide(color: context.tono(LactoColors.borde))),
        ),
        child: Row(children: [
          Icon(Icons.agriculture_rounded,
              color: context.tono(LactoColors.azulTinta), size: 26),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: context.tono(LactoColors.textoPrincipal),
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
                Text(municipio,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: context.tono(LactoColors.piedra), fontSize: 11)),
              ],
            ),
          ),
          IconButton(
            key: const Key('historial_action'),
            tooltip: 'Actividad',
            onPressed: onActividad,
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'Centro de alertas',
            onPressed: onAbrirAlertas,
            icon: Badge(
              isLabelVisible: alertas > 0,
              label: Text('$alertas'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ]),
      );
}
