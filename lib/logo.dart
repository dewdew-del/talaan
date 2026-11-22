import 'package:flutter/material.dart';

import 'theme.dart';

/// The Talaan mark (spec §10): blue rounded square, white page with two lines,
/// lens circle at the lower right. Drawn on a 56-unit grid like the mockup SVG.
class TalaanLogo extends StatelessWidget {
  const TalaanLogo({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Talaan logo',
        child: CustomPaint(size: Size.square(size), painter: _LogoPainter()),
      );
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 56);
    final blue = Paint()..color = TalaanColors.blue;
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(RRect.fromLTRBR(0, 0, 56, 56, const Radius.circular(14)), blue);
    canvas.drawRRect(RRect.fromLTRBR(15, 13, 37, 43, const Radius.circular(3)), stroke);
    canvas.drawLine(const Offset(20, 21), const Offset(32, 21), stroke);
    canvas.drawLine(const Offset(20, 27), const Offset(28, 27), stroke);
    canvas.drawCircle(const Offset(38, 38), 8, blue);
    canvas.drawCircle(const Offset(38, 38), 8, stroke);
    canvas.drawCircle(const Offset(38, 38), 2.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
