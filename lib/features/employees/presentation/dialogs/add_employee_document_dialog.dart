import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_document_file_actions.dart';

class AddEmployeeDocumentResult {
  const AddEmployeeDocumentResult({
    required this.type, required this.title, this.documentNumber, this.expiresAt, this.notes, this.file,
  });
  final String type, title;
  final String? documentNumber, expiresAt, notes;
  final PickedDocumentFile? file;
}

Future<AddEmployeeDocumentResult?> showAddEmployeeDocumentDialog(BuildContext context) {
  var type = 'CONTRACT';
  final titleCtrl = TextEditingController(), numCtrl = TextEditingController();
  DateTime? expiresAt;
  PickedDocumentFile? pickedFile;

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
                  items: [for (final t in kEmployeeDocumentTypes) DropdownMenuItem(value: t.$1, child: Text(ctx.tr(t.$2)))],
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
                      context: ctx, initialDate: expiresAt ?? DateTime.now().add(const Duration(days: 365)),
                      firstDate: DateTime(2020), lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => expiresAt = picked);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.attach_file_rounded),
                  title: Text(ctx.tr('Attach image or PDF (optional)')),
                  subtitle: Text(pickedFile?.name ?? ctx.tr('No file selected'), maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: pickedFile == null
                      ? null
                      : IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => setState(() => pickedFile = null)),
                  onTap: () async {
                    final file = await pickEmployeeDocumentFile();
                    if (file != null) setState(() => pickedFile = file);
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
                  type: type, title: titleCtrl.text.trim(),
                  documentNumber: numCtrl.text.trim().isEmpty ? null : numCtrl.text.trim(),
                  expiresAt: expStr, file: pickedFile,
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
