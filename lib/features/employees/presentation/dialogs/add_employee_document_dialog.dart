import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_document_file_actions.dart';

import 'add_employee_document_result.dart';
import 'employee_document_optional_fields.dart';

export 'add_employee_document_result.dart';

Future<AddEmployeeDocumentResult?> showAddEmployeeDocumentDialog(
  BuildContext context,
) {
  var type = 'CONTRACT';
  var title = '', documentNumber = '';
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
                  decoration: InputDecoration(
                    labelText: ctx.tr('Document type'),
                  ),
                  items: [
                    for (final t in kEmployeeDocumentTypes)
                      DropdownMenuItem(value: t.$1, child: Text(ctx.tr(t.$2))),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => type = v);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  onChanged: (value) => title = value,
                  decoration: InputDecoration(labelText: ctx.tr('Title')),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  onChanged: (value) => documentNumber = value,
                  decoration: InputDecoration(
                    labelText: ctx.tr('Document number (optional)'),
                  ),
                ),
                const SizedBox(height: 8),
                employeeDocumentExpiryField(
                  ctx,
                  date: expiresAt,
                  label: expStr,
                  onChanged: (date) => setState(() => expiresAt = date),
                ),
                employeeDocumentAttachmentField(
                  ctx,
                  file: pickedFile,
                  onChanged: (file) => setState(() => pickedFile = file),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(ctx.tr('Cancel')),
            ),
            FilledButton(
              onPressed: () {
                if (title.trim().length < 2) return;
                Navigator.of(ctx).pop(
                  AddEmployeeDocumentResult(
                    type: type,
                    title: title.trim(),
                    documentNumber: documentNumber.trim().isEmpty
                        ? null
                        : documentNumber.trim(),
                    expiresAt: expStr,
                    file: pickedFile,
                  ),
                );
              },
              child: Text(ctx.tr('Save')),
            ),
          ],
        );
      },
    ),
  );
}
