import 'package:flutter/material.dart';

/// SpendFlow logo mark — a rounded squircle with the white "flow" wave glyph.
/// On a brand surface pass [onBrand] true (translucent-white tile); elsewhere it
/// renders the gradient tile itself.
class LogoMark extends StatelessWidget {
  final double size;
  final bool onBrand;

  const LogoMark({super.key, this.size = 40, this.onBrand = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onBrand ? Colors.white.withOpacity(0.18) : null,
        gradient: onBrand
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF7C3AED), Color(0xFF4F46E5), Color(0xFF2563EB)],
              ),
        borderRadius: BorderRadius.circular(size * 0.27),
      ),
      child: CustomPaint(painter: _FlowPainter()),
    );
  }
}

class _FlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 96;
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Path wave(double dy) => Path()
      ..moveTo(24 * s, (60 + dy) * s)
      ..cubicTo(30 * s, (60 + dy) * s, 33 * s, (54 + dy) * s, 40 * s, (54 + dy) * s)
      ..cubicTo(47 * s, (54 + dy) * s, 50 * s, (60 + dy) * s, 56 * s, (60 + dy) * s)
      ..cubicTo(62 * s, (60 + dy) * s, 68 * s, (52 + dy) * s, 68 * s, (52 + dy) * s);

    canvas.drawPath(wave(0), p);
    p.color = Colors.white.withOpacity(0.6);
    canvas.drawPath(wave(-16), p);
    canvas.drawCircle(Offset(64 * s, 34 * s), 6.5 * s, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
