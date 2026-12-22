import 'package:lactoruta_tarija/presentation/widgets/vaca_campo.dart';
import 'package:flutter/material.dart';

import 'package:flutter/widget_previews.dart';
import '../../core/theme/app_theme.dart';

abstract final class EspacioCampo {
  static const borde = 16.0, paso = 12.0;
  static const margen = EdgeInsets.all(borde);
  static const separador = SizedBox(height: paso);
}

typedef AccionCampo = (String, String, IconData);

class AccionesCampo extends StatelessWidget {
  const AccionesCampo(this.acciones, this.abrir,
      {this.compacto = false, super.key});
  final List<AccionCampo> acciones;
  final ValueChanged<String> abrir;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final dark = t.brightness == Brightness.dark;
    final colores = dark
        ? const [
            Color(0xFF34D399),
            LactoColors.maiz,
            Color(0xFF60A5FA),
            Color(0xFFFF8F6B),
          ]
        : const [
            LactoColors.verdeFuncional,
            LactoColors.maizTexto,
            LactoColors.azulTinta,
            LactoColors.terracota,
          ];
    return LayoutBuilder(builder: (c, b) {
      final ampliado = MediaQuery.textScalerOf(c).scale(14) > 18;
      final columnas = ampliado && b.maxWidth < 410
          ? 1
          : b.maxWidth >= 760
              ? 4
              : b.maxWidth >= 502
                  ? 3
                  : 2;
      final ancho = (b.maxWidth - (columnas - 1) * 10) / columnas;
      return Wrap(spacing: 10, runSpacing: 10, children: [
        for (final (i, a) in acciones.indexed)
          SizedBox(
              width: ancho,
              child: Material(
                  borderRadius: BorderRadius.circular(LactoRadius.card),
                  color: t.colorScheme.surface,
                  elevation: 0,
                  child: InkWell(
                      borderRadius: BorderRadius.circular(LactoRadius.card),
                      onTap: () {
                        Feedback.forTap(context);
                        abrir(a.$2);
                      },
                      child: Container(
                          decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(LactoRadius.card),
                              boxShadow: dark
                                  ? LactoShadows.oscura
                                  : LactoShadows.suave,
                              color: t.colorScheme.surface,
                              border: Border.all(
                                  color: t.colorScheme.outlineVariant)),
                          constraints:
                              BoxConstraints(minHeight: compacto ? 68 : 78),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(children: [
                            DecoratedBox(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: colores[i % 4]
                                        .withValues(alpha: dark ? 0.18 : 0.12)),
                                child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: a.$2 == 'ganado' || a.$2 == 'animal'
                                        ? const VacaCampo()
                                        : Icon(a.$3,
                                            size: 20, color: colores[i % 4]))),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Text(a.$1,
                                    style: t.textTheme.labelLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        height: 1.2)))
                          ])))))
      ]);
    });
  }
}

class TituloCampo extends StatelessWidget {
  const TituloCampo(this.titulo, {super.key, this.subtitulo});
  final String titulo;
  final String? subtitulo;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(titulo,
            semanticsLabel: titulo,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        if (subtitulo != null)
          Text(subtitulo!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant))
      ]));
}

class CabeceraCampo extends StatelessWidget {
  const CabeceraCampo(
      {super.key,
      required this.titulo,
      required this.valor,
      required this.imagen,
      required this.datos});
  final String titulo, valor, imagen;
  final List<(String, String)> datos;
  @override
  Widget build(BuildContext context) => Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LactoRadius.card),
        boxShadow: Theme.of(context).brightness == Brightness.dark
            ? LactoShadows.oscura
            : LactoShadows.suave,
      ),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(LactoRadius.card),
          child: ColoredBox(
              color: LactoColors.azulTinta,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(children: [
                      Positioned.fill(
                          child: Align(
                              alignment: Alignment.centerRight,
                              child: FractionallySizedBox(
                                  widthFactor: .7,
                                  heightFactor: 1,
                                  child: Image.asset(imagen,
                                      excludeFromSemantics: true,
                                      fit: BoxFit.cover,
                                      cacheWidth: 640)))),
                      Positioned.fill(
                          child: DecoratedBox(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [
                        LactoColors.azulTinta,
                        LactoColors.azulTinta.withValues(alpha: 0.96),
                        LactoColors.azulTinta.withValues(alpha: 0.18),
                      ], stops: const [
                        0,
                        .39,
                        .86
                      ])))),
                      Padding(
                          padding: const EdgeInsets.fromLTRB(18, 18, 14, 16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(titulo,
                                    style: const TextStyle(
                                        color:
                                            LactoColors.textoSobreOscuroSuave,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2)),
                                const SizedBox(height: 4),
                                AnimatedSize(
                                    duration:
                                        MediaQuery.disableAnimationsOf(context)
                                            ? Duration.zero
                                            : const Duration(milliseconds: 160),
                                    child: Text(valor,
                                        style: const TextStyle(
                                            fontSize: 38,
                                            height: 1.12,
                                            letterSpacing: -0.8,
                                            color: LactoColors.maiz,
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: AppTheme.cifras)))
                              ]))
                    ]),
                    Container(
                        color: Colors.white.withValues(alpha: 0.06),
                        padding: const EdgeInsets.fromLTRB(18, 12, 14, 14),
                        child: LayoutBuilder(builder: (c, b) {
                          final col =
                              MediaQuery.textScalerOf(c).scale(14) > 18 ||
                                      b.maxWidth < 274
                                  ? 2
                                  : datos.length;
                          return Wrap(runSpacing: 10, children: [
                            for (final d in datos)
                              SizedBox(
                                  width: b.maxWidth / col,
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(d.$1,
                                            style: const TextStyle(
                                                fontSize: 11.5,
                                                color: LactoColors
                                                    .textoSobreOscuroSuave)),
                                        const SizedBox(height: 2),
                                        Text(d.$2,
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 16.5,
                                                fontFeatures: AppTheme.cifras))
                                      ]))
                          ]);
                        }))
                  ]))));
}

@Preview(name: 'Resumen del productor', size: Size(360, 210))
Widget vistaResumenV8() => const Material(
    child: Padding(
        padding: EspacioCampo.margen,
        child: CabeceraCampo(
            titulo: 'Producción de hoy',
            valor: '30 L',
            imagen: 'assets/campo/hato.jpg',
            datos: [
              ('Disponible', '5 L'),
              ('Por confirmar', '25 L'),
              ('Aceptados', '0 L')
            ])));
