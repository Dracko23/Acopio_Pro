import 'package:flutter/material.dart';

/// Encabezado breve de móvil: sección actual, ubicación y acceso a alertas.
class PerfilHeaderBar extends StatelessWidget {
  const PerfilHeaderBar({
    super.key,
    required this.titulo,
    required this.municipio,
    required this.alertas,
    required this.onAbrirAlertas,
  });

  final String titulo;
  final String municipio;
  final int alertas;
  final VoidCallback onAbrirAlertas;

  @override
  Widget build(BuildContext context) => Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: Color(0xFFE3E8E4))),
        ),
        child: Row(children: [
          const Icon(Icons.agriculture_rounded,
              color: Color(0xFF17324A), size: 26),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Color(0xFF25333B),
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
                Text(municipio,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Color(0xFF5A6B75), fontSize: 11)),
              ],
            ),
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
