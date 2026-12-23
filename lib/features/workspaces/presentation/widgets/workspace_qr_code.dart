import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';

import 'workspace_qr_painter.dart';

class WorkspaceQrCode extends StatelessWidget {
  const WorkspaceQrCode({required this.data, this.size = 196, super.key});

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
        painter: QrCodePainter(elements),
      ),
    );
  }
}
