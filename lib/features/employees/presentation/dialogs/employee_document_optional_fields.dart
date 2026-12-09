import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_document_file_actions.dart';

Widget employeeDocumentExpiryField(
  BuildContext context, {
  required DateTime? date,
  required String? label,
  required ValueChanged<DateTime> onChanged,
}) => ListTile(
  contentPadding: EdgeInsets.zero,
  leading: const Icon(Icons.event_outlined),
  title: Text(context.tr('Expiry date (optional)')),
  subtitle: Text(label ?? context.tr('No expiry date')),
  onTap: () async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (context.mounted && picked != null) onChanged(picked);
  },
);

Widget employeeDocumentAttachmentField(
  BuildContext context, {
  required PickedDocumentFile? file,
  required ValueChanged<PickedDocumentFile?> onChanged,
}) => ListTile(
  contentPadding: EdgeInsets.zero,
  leading: const Icon(Icons.attach_file_rounded),
  title: Text(context.tr('Attach image or PDF (optional)')),
  subtitle: Text(
    file?.name ?? context.tr('No file selected'),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  ),
  trailing: file == null
      ? null
      : IconButton(
          icon: const Icon(Icons.close, size: 18),
          onPressed: () => onChanged(null),
        ),
  onTap: () async {
    final picked = await pickEmployeeDocumentFile();
    if (context.mounted && picked != null) onChanged(picked);
  },
);
