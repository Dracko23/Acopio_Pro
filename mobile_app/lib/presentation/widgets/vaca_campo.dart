import 'package:flutter/material.dart';

/// Dibuja el vector ganado_vaca.svg sin decodificación ni acceso a red.
class VacaCampo extends StatelessWidget {
  const VacaCampo({super.key, this.size = 26});
  final double size;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _Vaca());
}

class _Vaca extends CustomPainter {
  const _Vaca();
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 64);
    void dibujar(Path p, int color, double ancho) {
      c.drawPath(p, Paint()..color = Color(color));
      if (ancho > 0) {
        c.drawPath(
            p,
            Paint()
              ..color = const Color(0xff102a43)
              ..strokeWidth = ancho
              ..strokeJoin = StrokeJoin.round
              ..style = PaintingStyle.stroke);
      }
    }

    dibujar(
        Path()
          ..moveTo(23, 17)
          ..quadraticBezierTo(9, 18, 15, 3)
          ..quadraticBezierTo(20, 11, 27, 10)
          ..close()
          ..moveTo(41, 17)
          ..quadraticBezierTo(55, 18, 49, 3)
          ..quadraticBezierTo(44, 11, 37, 10)
          ..close(),
        0xffffcf7a,
        2.5);
    dibujar(
        Path()
          ..moveTo(20, 19)
          ..quadraticBezierTo(11, 9, 1, 17)
          ..quadraticBezierTo(6, 32, 19, 27)
          ..close()
          ..moveTo(44, 19)
          ..quadraticBezierTo(53, 9, 63, 17)
          ..quadraticBezierTo(58, 32, 45, 27)
          ..close(),
        0xff102a43,
        0);
    dibujar(
        Path()
          ..moveTo(15, 21)
          ..quadraticBezierTo(10, 17, 5, 19)
          ..quadraticBezierTo(9, 25, 15, 24)
          ..close()
          ..moveTo(49, 21)
          ..quadraticBezierTo(54, 17, 59, 19)
          ..quadraticBezierTo(55, 25, 49, 24)
          ..close(),
        0xffffafb6,
        0);
    dibujar(
        Path()
          ..moveTo(13, 29)
          ..quadraticBezierTo(11, 9, 32, 9)
          ..quadraticBezierTo(53, 9, 51, 29)
          ..lineTo(48, 45)
          ..quadraticBezierTo(44, 57, 32, 57)
          ..quadraticBezierTo(20, 57, 16, 45)
          ..close(),
        0xffffffff,
        3);
    dibujar(
        Path()
          ..moveTo(15, 29)
          ..quadraticBezierTo(12, 15, 25, 11)
          ..quadraticBezierTo(35, 15, 26, 23)
          ..quadraticBezierTo(22, 24, 21, 32)
          ..quadraticBezierTo(18, 36, 15, 34)
          ..close()
          ..moveTo(50, 34)
          ..quadraticBezierTo(42, 32, 41, 22)
          ..quadraticBezierTo(44, 16, 49, 21)
          ..close(),
        0xff102a43,
        0);
    dibujar(
        Path()
          ..moveTo(21.7, 30)
          ..cubicTo(
              21.7, 25.380000000000003, 28.3, 25.380000000000003, 28.3, 30)
          ..cubicTo(28.3, 34.62, 21.7, 34.62, 21.7, 30)
          ..close(),
        0xff102a43,
        0);
    dibujar(
        Path()
          ..moveTo(25, 29)
          ..cubicTo(25, 27.6, 27, 27.6, 27, 29)
          ..cubicTo(27, 30.4, 25, 30.4, 25, 29)
          ..close(),
        0xffffffff,
        0);
    dibujar(
        Path()
          ..moveTo(35.7, 30)
          ..cubicTo(
              35.7, 25.380000000000003, 42.3, 25.380000000000003, 42.3, 30)
          ..cubicTo(42.3, 34.62, 35.7, 34.62, 35.7, 30)
          ..close(),
        0xff102a43,
        0);
    dibujar(
        Path()
          ..moveTo(39, 29)
          ..cubicTo(39, 27.6, 41, 27.6, 41, 29)
          ..cubicTo(41, 30.4, 39, 30.4, 39, 29)
          ..close(),
        0xffffffff,
        0);
    dibujar(
        Path()
          ..moveTo(12, 46)
          ..cubicTo(12, 31, 52, 31, 52, 46)
          ..cubicTo(52, 64, 12, 64, 12, 46)
          ..close(),
        0xffffaeb2,
        3);
    dibujar(
        Path()
          ..moveTo(21.3, 44)
          ..cubicTo(21.3, 40.22, 26.7, 40.22, 26.7, 44)
          ..cubicTo(26.7, 47.78, 21.3, 47.78, 21.3, 44)
          ..close(),
        0xff102a43,
        0);
    dibujar(
        Path()
          ..moveTo(37.3, 44)
          ..cubicTo(37.3, 40.22, 42.7, 40.22, 42.7, 44)
          ..cubicTo(42.7, 47.78, 37.3, 47.78, 37.3, 44)
          ..close(),
        0xff102a43,
        0);
    dibujar(
        Path()
          ..moveTo(25, 49)
          ..quadraticBezierTo(32, 54, 39, 49)
          ..quadraticBezierTo(32, 59, 25, 49)
          ..close(),
        0xff102a43,
        0);
  }

  @override
  bool shouldRepaint(_Vaca oldDelegate) => false;
}
