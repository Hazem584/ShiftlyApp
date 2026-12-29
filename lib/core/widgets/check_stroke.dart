import 'package:flutter/material.dart';

class CheckStroke extends CustomPainter {
  const CheckStroke(this.progress, this.color);
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final path = Path()
      ..moveTo(side * .23, side * .52)
      ..lineTo(side * .42, side * .71)
      ..lineTo(side * .78, side * .32);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * .085
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(CheckStroke oldDelegate) =>
      progress != oldDelegate.progress || color != oldDelegate.color;
}
