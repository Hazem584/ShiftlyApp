import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';

class QrCodePainter extends CustomPainter {
  QrCodePainter(this.elements);

  final Iterable<BarcodeElement> elements;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = Colors.white;
    canvas.drawRect(Offset.zero & size, bg);
    final fg = Paint()..color = Colors.black;
    for (final element in elements) {
      if (element is BarcodeBar && element.black) {
        canvas.drawRect(
          Rect.fromLTWH(
            element.left,
            element.top,
            element.width,
            element.height,
          ),
          fg,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant QrCodePainter oldDelegate) =>
      oldDelegate.elements != elements;
}
