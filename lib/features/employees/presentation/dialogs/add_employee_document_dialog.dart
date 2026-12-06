import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';

class AddEmployeeDocumentResult {
  const AddEmployeeDocumentResult({
    required this.type,
    required this.title,
    this.documentNumber,
    this.expiresAt,
    this.notes,
  });
  final String type;
  final String title;
  final String? documentNumber;
  final String? expiresAt;
  final String? notes;
}

Future<AddEmployeeDocumentResult?> showAddEmployeeDocumentDialog(
  BuildContext context,
) {
  var type = 'CONTRACT';
  final titleCtrl = TextEditingController();
  final numCtrl = TextEditingController();
  DateTime? expiresAt;

  return showDialog<AddEmployeeDocumentResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final expStr = expiresAt == null
            ? null
            : '${expiresAt!.year}-${expiresAt!.month.toString().padLeft(2, '0')}-${expiresAt!.day.toString().padLeft(2, '0')}';
        return AlertDialog(
          title: Text(ctx.tr('Add document')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: type,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: ctx.tr('Document type')),
                  items: [
                    for (final t in kEmployeeDocumentTypes)
                      DropdownMenuItem(value: t.$1, child: Text(ctx.tr(t.$2))),
                  ],
                  onChanged: (v) { if (v != null) setState(() => type = v); },
                ),
                const SizedBox(height: 10),
                TextField(controller: titleCtrl, decoration: InputDecoration(labelText: ctx.tr('Title'))),
                const SizedBox(height: 10),
                TextField(controller: numCtrl, decoration: InputDecoration(labelText: ctx.tr('Document number (optional)'))),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_outlined),
                  title: Text(ctx.tr('Expiry date (optional)')),
                  subtitle: Text(expStr ?? ctx.tr('No expiry date')),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: expiresAt ?? DateTime.now().add(const Duration(days: 365)),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => expiresAt = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(ctx.tr('Cancel'))),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().length < 2) return;
                Navigator.of(ctx).pop(AddEmployeeDocumentResult(
                  type: type,
                  title: titleCtrl.text.trim(),
                  documentNumber: numCtrl.text.trim().isEmpty ? null : numCtrl.text.trim(),
                  expiresAt: expStr,
                ));
              },
              child: Text(ctx.tr('Save')),
            ),
          ],
        );
      },
    ),
  );
}
