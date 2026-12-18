import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_documents_repository.dart';

Future<void> removeEmployeeDocument(
  BuildContext context,
  EmployeeDocumentsRepository repository,
  String workspaceId,
  String membershipId,
  String documentId,
  VoidCallback onChanged,
) async {
  try {
    await repository.remove(workspaceId, membershipId, documentId);
    if (context.mounted) onChanged();
  } catch (error) {
    if (context.mounted) {
      ToastService.error(context, message: ApiErrorParser.parse(error).message);
    }
  }
}
