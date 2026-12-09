import 'package:shiftly/features/employees/presentation/widgets/employee_document_file_actions.dart';

class AddEmployeeDocumentResult {
  const AddEmployeeDocumentResult({
    required this.type,
    required this.title,
    this.documentNumber,
    this.expiresAt,
    this.file,
  });
  final String type, title;
  final String? documentNumber, expiresAt;
  final PickedDocumentFile? file;
}
