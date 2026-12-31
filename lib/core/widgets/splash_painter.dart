import 'dart:math';

import 'package:flutter/material.dart';

class SplashPainter extends CustomPainter {
  const SplashPainter(this.manager, this.color, this.t);
  final bool? manager;
  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 260);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: .2);
    canvas.drawCircle(Offset.zero, 84, stroke);
    canvas.drawCircle(Offset.zero, 105, stroke);
    if (manager == true) {
      _team(canvas, stroke);
    } else {
      _dial(canvas, stroke);
    }
    canvas.restore();
  }

  void _team(Canvas canvas, Paint stroke) {
    final nodes = List.generate(
      5,
      (i) => Offset.fromDirection(i * 2 * pi / 5 - pi / 2, 54 + 45 * t),
    );
    stroke.strokeWidth = 2;
    for (var i = 0; i < nodes.length; i++) {
      final p = nodes[i];
      canvas.drawLine(Offset.zero, p, stroke);
      canvas.drawLine(p, nodes[(i + 1) % nodes.length], stroke);
      final dot = Paint()..color = color.withValues(alpha: t);
      canvas.drawCircle(
        p,
        18 * t,
        Paint()..color = color.withValues(alpha: .13),
      );
      canvas.drawCircle(p - const Offset(0, 5), 4.5 * t, dot);
      canvas.drawArc(
        Rect.fromCenter(
          center: p + const Offset(0, 8),
          width: 19 * t,
          height: 13 * t,
        ),
        pi,
        pi,
        true,
        dot,
      );
    }
  }

  void _dial(Canvas canvas, Paint stroke) {
    if (manager == false) {
      for (var i = 0; i < 60; i++) {
        final a = i * pi / 30;
        canvas.drawLine(
          Offset.fromDirection(a, i % 5 == 0 ? 90 : 96),
          Offset.fromDirection(a, 100),
          stroke..strokeWidth = i % 5 == 0 ? 3 : 1,
        );
      }
    }
    final sweep = pi * 1.6 * t;
    canvas.drawArc(
      const Rect.fromLTWH(-84, -84, 168, 168),
      -pi / 2,
      sweep,
      false,
      stroke
        ..strokeWidth = 4
        ..color = color,
    );
    final tip = Offset.fromDirection(sweep - pi / 2, 84);
    canvas.drawCircle(tip, 13, Paint()..color = color.withValues(alpha: .18));
    canvas.drawCircle(tip, 6, Paint()..color = color);
  }

  @override
  bool shouldRepaint(SplashPainter old) =>
      old.t != t || old.manager != manager || old.color != color;
}
