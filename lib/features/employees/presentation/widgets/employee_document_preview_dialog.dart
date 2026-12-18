import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/chat/presentation/widgets/chat_pdf_preview.dart';

Future<void> showEmployeeDocumentPreviewDialog(
  BuildContext context, {
  required Future<Uint8List> bytes,
}) => showDialog<void>(
  context: context,
  builder: (_) => EmployeeDocumentPreviewDialog(bytes: bytes),
);

class EmployeeDocumentPreviewDialog extends StatelessWidget {
  const EmployeeDocumentPreviewDialog({required this.bytes, super.key});
  final Future<Uint8List> bytes;

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    child: SizedBox(
      width: 680,
      height: 560,
      child: Column(
        children: [
          ListTile(
            title: Text(context.tr('Preview file')),
            trailing: IconButton(
              tooltip: context.tr('Close'),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<Uint8List>(
              future: bytes,
              builder: (context, snapshot) {
                if (snapshot.hasError) return _unavailable(context);
                final data = snapshot.data;
                if (data == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                final pdf =
                    data.length >= 5 &&
                    String.fromCharCodes(data.take(5)) == '%PDF-';
                if (pdf) return ChatPdfPreview(bytes: data);
                return InteractiveViewer(
                  child: Center(
                    child: Image.memory(
                      data,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => _unavailable(context),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );

  Widget _unavailable(BuildContext context) =>
      Center(child: Text(context.tr('Preview unavailable.')));
}
