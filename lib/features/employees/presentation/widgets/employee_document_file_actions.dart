import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_documents_repository.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_document_file_picker.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_document_preview_dialog.dart';

export 'employee_document_file_picker.dart';
export 'employee_document_trailing.dart';

Future<void> attachEmployeeDocumentFile(
  BuildContext context, {
  required EmployeeDocumentsRepository repo,
  required String workspaceId,
  required String membershipId,
  required String documentId,
  required VoidCallback onUploaded,
}) async {
  final PickedDocumentFile? picked;
  try {
    picked = await pickEmployeeDocumentFile();
  } on FormatException catch (e) {
    if (context.mounted) {
      ToastService.error(context, message: context.tr(e.message));
    }
    return;
  }
  if (picked == null || !context.mounted) return;
  try {
    await repo.uploadFile(
      workspaceId,
      membershipId,
      documentId,
      bytes: picked.bytes,
      fileName: picked.name,
      mimeType: picked.mimeType,
    );
    if (context.mounted) {
      ToastService.success(
        context,
        message: context.tr('Document file uploaded'),
      );
      onUploaded();
    }
  } catch (e) {
    if (context.mounted) {
      ToastService.error(context, message: ApiErrorParser.parse(e).message);
    }
  }
}

Future<void> openEmployeeDocumentFile(
  BuildContext context, {
  required EmployeeDocumentsRepository repo,
  required String workspaceId,
  required String membershipId,
  required String documentId,
}) async {
  try {
    await showEmployeeDocumentPreviewDialog(
      context,
      bytes: repo.getPreviewBytes(workspaceId, membershipId, documentId),
    );
  } catch (e) {
    if (context.mounted) {
      ToastService.error(context, message: ApiErrorParser.parse(e).message);
    }
  }
}
