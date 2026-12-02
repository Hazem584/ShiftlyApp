import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';

class WorkspaceQrCode extends StatelessWidget {
  const WorkspaceQrCode({
    required this.data,
    this.size = 196,
    super.key,
  });

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    final elements = Barcode.qrCode(
      errorCorrectLevel: BarcodeQRCorrectionLevel.medium,
    ).make(data, width: size, height: size);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
      ),
      child: CustomPaint(
        size: Size.square(size),
        painter: _QrCodePainter(elements),
      ),
    );
  }
}

class _QrCodePainter extends CustomPainter {
  _QrCodePainter(this.elements);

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
  bool shouldRepaint(covariant _QrCodePainter oldDelegate) =>
      oldDelegate.elements != elements;
}
