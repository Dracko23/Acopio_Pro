import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Preview(name: 'El valle al amanecer', size: Size(380, 145))
Widget vistaValle() => const PaisajeValle();

/// Ilustración vectorial propia. Funciona sin red y nunca representa una foto de la noticia.
class PaisajeValle extends StatelessWidget {
  const PaisajeValle({super.key, this.tema = 0});
  final int tema;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: CustomPaint(painter: _Valle(tema), size: Size.infinite));
}

class _Valle extends CustomPainter {
  _Valle(this.tema);
  final int tema;
  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    c.save();
    c.clipRect(Offset.zero & size);
    c.scale(size.width / 400, size.height / 164);
    final p = Paint();
    void area(Path path, int color) => c.drawPath(
        path,
        p
          ..style = PaintingStyle.fill
          ..color = Color(color));
    void line(Path path, int color, double width) => c.drawPath(
        path,
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = Color(color));
    void box(double x, double y, double w, double h, int color) => c.drawRect(
        Rect.fromLTWH(x, y, w, h),
        p
          ..style = PaintingStyle.fill
          ..color = Color(color));
    void dot(double x, double y, double r, int color) => c.drawCircle(
        Offset(x, y),
        r,
        p
          ..style = PaintingStyle.fill
          ..color = Color(color));
    final tarde = tema % 3 == 1;
    box(
        0,
        0,
        400,
        164,
        tarde
            ? 0xffffc38b
            : tema % 3 == 2
                ? 0xffb6d7ed
                : 0xff94d7cf);
    dot(297, 43, 31, 0x36fff3bd);
    dot(297, 43, 23, 0xffffe7a6);
    for (final i in [0, 1, 2]) {
      final path = Path()..moveTo(0, 164);
      for (var x = 0; x <= 400; x += 10) {
        path.lineTo(
            x.toDouble(),
            58 +
                i * 17 +
                math.sin(x / 33 + i * 2) * 17 +
                math.sin(x / 12 + i) * 5);
      }
      area(
          path
            ..lineTo(400, 164)
            ..close(),
          [tarde ? 0xffcd8168 : 0xff649aa4, 0xff36787a, 0xff18575d][i]);
    }
    area(
        Path()
          ..moveTo(0, 110)
          ..quadraticBezierTo(90, 62, 400, 136)
          ..lineTo(400, 164)
          ..lineTo(0, 164),
        0xff92ba69);
    area(
        Path()
          ..moveTo(0, 162)
          ..quadraticBezierTo(225, 96, 400, 94)
          ..lineTo(400, 164)
          ..lineTo(0, 164),
        0xffffcf75);
    for (var i = 0; i < 9; i++) {
      line(
          Path()
            ..moveTo(303 + i * 13, 98)
            ..quadraticBezierTo(207 + i * 20, 112, 80 + i * 39, 166),
          0xffcb994a,
          3);
    }
    for (final (x, y, h) in [
      (229.0, 110.0, 32.0),
      (242.0, 108.0, 43.0),
      (338.0, 101.0, 30.0),
      (354.0, 105.0, 42.0),
      (369.0, 103.0, 24.0)
    ]) {
      box(x - 1, y - h, 2, h, 0xff473c2a);
      c.drawOval(
          Rect.fromCenter(
              center: Offset(x, y - h * .75), width: h * .38, height: h),
          p..color = const Color(0xff124b46));
    }
    box(257, 84, 63, 23, 0xffffedca);
    box(285, 84, 35, 23, 0xffdfaa6c);
    area(
        Path()
          ..moveTo(251, 86)
          ..lineTo(270, 66)
          ..lineTo(304, 66)
          ..lineTo(324, 86),
        0xff9c3b28);
    area(
        Path()
          ..moveTo(251, 86)
          ..lineTo(270, 66)
          ..lineTo(288, 86),
        0xffffedca);
    box(265, 91, 11, 16, 0xff433f38);
    box(297, 91, 12, 9, 0xff433f38);
    dot(270, 81, 3, 0xff9c3b28);
    area(
        Path()
          ..moveTo(0, 120)
          ..quadraticBezierTo(95, 89, 400, 146)
          ..lineTo(400, 164)
          ..lineTo(0, 164),
        0xff206d56);
    area(
        Path()
          ..moveTo(40, 164)
          ..quadraticBezierTo(144, 146, 400, 118)
          ..lineTo(400, 164),
        0xff0f493f);
    for (var i = 0; i < 3; i++) {
      final x = 187.0 + i * 19;
      line(
          Path()
            ..moveTo(x, 37 - i * 5)
            ..relativeQuadraticBezierTo(4, -1, 6, 3)
            ..relativeQuadraticBezierTo(2, -4, 6, -5),
          0xff2f5861,
          1.65);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Valle old) => old.tema != tema;
}
