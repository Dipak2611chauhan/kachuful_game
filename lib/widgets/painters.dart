import 'dart:math';

import 'package:flutter/material.dart';

/// Shiny 3D-style gold crown, drawn in code (48 x 48 design grid).
class CrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 48;
    canvas.save();
    canvas.scale(s, s);

    final body = Path()
      ..moveTo(5, 36)
      ..lineTo(8, 14)
      ..lineTo(17, 23)
      ..lineTo(24, 8)
      ..lineTo(31, 23)
      ..lineTo(40, 14)
      ..lineTo(43, 36)
      ..close();
    canvas.drawShadow(body, Colors.black, 3, false);
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF6D2), Color(0xFFF9CF5E), Color(0xFFD98F1F), Color(0xFF8A5208)],
          stops: [0.0, 0.4, 0.75, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, 48, 48)),
    );
    canvas.drawPath(
      body,
      Paint()
        ..color = const Color(0xFF8A5208)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeJoin = StrokeJoin.round,
    );

    const bandRect = Rect.fromLTWH(5, 35, 38, 7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bandRect, const Radius.circular(2)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE2A93A), Color(0xFF6B3D05)],
        ).createShader(bandRect),
    );

    void jewel(double x, double y, double r, Color c) {
      final rect = Rect.fromCircle(center: Offset(x, y), radius: r);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.4, -0.4),
            radius: 0.9,
            colors: [Colors.white, c],
          ).createShader(rect),
      );
    }

    jewel(24, 38.5, 2.4, const Color(0xFFE3264B));
    jewel(14, 38.5, 2.0, const Color(0xFF3B82F6));
    jewel(34, 38.5, 2.0, const Color(0xFF25B56D));
    jewel(8, 13, 2.6, const Color(0xFFF9CF5E));
    jewel(24, 7, 2.8, const Color(0xFFF9CF5E));
    jewel(40, 13, 2.6, const Color(0xFFF9CF5E));

    final shine = Path()
      ..moveTo(14, 30)
      ..lineTo(17, 22)
      ..lineTo(21, 28)
      ..close();
    canvas.drawPath(shine, Paint()..color = const Color(0x59FFFFFF));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Path starPath(double cx, double cy, double outer, double inner) {
  final p = Path();
  for (var i = 0; i < 10; i++) {
    final rad = i.isEven ? outer : inner;
    final a = -pi / 2 + i * pi / 5;
    final x = cx + cos(a) * rad;
    final y = cy + sin(a) * rad;
    if (i == 0) {
      p.moveTo(x, y);
    } else {
      p.lineTo(x, y);
    }
  }
  p.close();
  return p;
}

/// Shiny gold coin with a star (48 x 48 design grid).
class CoinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 48;
    canvas.save();
    canvas.scale(s, s);
    canvas.drawCircle(const Offset(24, 25), 21, Paint()..color = const Color(0xFF6B3D05));
    canvas.drawCircle(
      const Offset(24, 23),
      20,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF6D2), Color(0xFFF9CF5E), Color(0xFFD98F1F), Color(0xFF8A5208)],
          stops: [0.0, 0.4, 0.75, 1.0],
        ).createShader(const Rect.fromLTWH(4, 3, 40, 40)),
    );
    canvas.drawCircle(
      const Offset(24, 23),
      14.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xBFA86A12),
    );
    canvas.drawPath(starPath(24, 23, 9.5, 4), Paint()..color = const Color(0xFFC78616));
    final shineRect = Rect.fromCenter(center: const Offset(17, 13), width: 16, height: 8);
    canvas.drawOval(
      shineRect,
      Paint()..shader = const RadialGradient(colors: [Color(0xEEFFFFFF), Color(0x00FFFFFF)]).createShader(shineRect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Soft gold light rays behind the logo.
class RaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final paint = Paint()
      ..shader = const RadialGradient(colors: [Color(0x40FFE196), Color(0x00FFE196)])
          .createShader(Rect.fromCircle(center: c, radius: r));
    for (var i = 0; i < 18; i++) {
      final a = i * 2 * pi / 18;
      final p = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + cos(a) * r, c.dy + sin(a) * r)
        ..lineTo(c.dx + cos(a + 0.18) * r, c.dy + sin(a + 0.18) * r)
        ..close();
      canvas.drawPath(p, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
