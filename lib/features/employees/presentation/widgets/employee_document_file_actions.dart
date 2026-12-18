import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/data/employee_document_preview_bytes.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_documents_repository.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_document_preview_dialog.dart';

export 'employee_document_trailing.dart';

typedef PickedDocumentFile = ({List<int> bytes, String name, String mimeType});
String _inferMime(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}

Future<PickedDocumentFile?> pickEmployeeDocumentFile() async {
  const group = XTypeGroup(
    label: 'Documents',
    extensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
    mimeTypes: ['image/jpeg', 'image/png', 'image/webp', 'application/pdf'],
  );
  final picked = await openFile(acceptedTypeGroups: [group]);
  if (picked == null) return null;
  final bytes = await picked.readAsBytes();
  final mime = picked.mimeType;
  return (
    bytes: bytes,
    name: picked.name,
    mimeType: mime?.isNotEmpty == true ? mime! : _inferMime(picked.name),
  );
}

Future<void> attachEmployeeDocumentFile(
  BuildContext context, {
  required EmployeeDocumentsRepository repo,
  required String workspaceId,
  required String membershipId,
  required String documentId,
  required VoidCallback onUploaded,
}) async {
  final picked = await pickEmployeeDocumentFile();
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
    final url = await repo.getFileUrl(workspaceId, membershipId, documentId);
    if (url.isNotEmpty && context.mounted) {
      await showEmployeeDocumentPreviewDialog(
        context,
        bytes: fetchEmployeeDocumentPreviewBytes(url),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ToastService.error(context, message: ApiErrorParser.parse(e).message);
    }
  }
}
