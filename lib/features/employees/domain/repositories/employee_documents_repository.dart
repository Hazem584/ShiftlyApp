import 'dart:typed_data';

import 'package:shiftly/features/employees/domain/entities/employee_document.dart';

abstract interface class EmployeeDocumentsRepository {
  Future<List<EmployeeDocument>> listForEmployee(
    String workspaceId,
    String membershipId,
  );

  Future<EmployeeDocument> create(
    String workspaceId,
    String membershipId, {
    required String type,
    required String title,
    String? documentNumber,
    String? expiresAt,
    String? notes,
  });

  Future<void> remove(
    String workspaceId,
    String membershipId,
    String documentId,
  );

  Future<List<EmployeeDocument>> listExpiring(
    String workspaceId, {
    int days = 30,
  });

  Future<void> uploadFile(
    String workspaceId,
    String membershipId,
    String documentId, {
    required List<int> bytes,
    required String fileName,
    required String mimeType,
  });

  Future<Uint8List> getPreviewBytes(
    String workspaceId,
    String membershipId,
    String documentId,
  );

  Future<String> getFileUrl(
    String workspaceId,
    String membershipId,
    String documentId,
  );
}
