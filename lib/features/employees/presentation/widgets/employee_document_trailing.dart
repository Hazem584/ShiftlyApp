import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_documents_repository.dart';

import 'employee_document_file_actions.dart';
import 'employee_document_remove.dart';

Widget buildEmployeeDocumentTrailing(
  BuildContext context, {
  required EmployeeDocumentsRepository repo,
  required String workspaceId,
  required String membershipId,
  required String documentId,
  required bool hasFile,
  required VoidCallback onChanged,
}) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    if (hasFile)
      IconButton(
        tooltip: context.tr('Preview file'),
        icon: const Icon(Icons.visibility_outlined, size: 20),
        onPressed: () => openEmployeeDocumentFile(
          context,
          repo: repo,
          workspaceId: workspaceId,
          membershipId: membershipId,
          documentId: documentId,
        ),
      ),
    IconButton(
      tooltip: context.tr('Attach file'),
      icon: Icon(
        hasFile ? Icons.upload_file_rounded : Icons.attach_file_rounded,
        size: 20,
      ),
      onPressed: () => attachEmployeeDocumentFile(
        context,
        repo: repo,
        workspaceId: workspaceId,
        membershipId: membershipId,
        documentId: documentId,
        onUploaded: onChanged,
      ),
    ),
    IconButton(
      icon: const Icon(Icons.delete_outline, size: 20),
      onPressed: () => removeEmployeeDocument(
        context,
        repo,
        workspaceId,
        membershipId,
        documentId,
        onChanged,
      ),
    ),
  ],
);
