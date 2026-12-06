import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_documents_repository.dart';

class EmployeeDocumentsApiRepository extends ApiWorkforceBase
    implements EmployeeDocumentsRepository {
  EmployeeDocumentsApiRepository(super.dio);

  @override
  Future<List<EmployeeDocument>> listForEmployee(
    String workspaceId,
    String membershipId,
  ) => request(() async {
    final res = await dio.get<Object?>(
      '/workspaces/$workspaceId/employees/$membershipId/documents',
    );
    final body = asJsonMap(res.data);
    return asJsonList(body['data'])
        .map((e) => EmployeeDocument.fromJson(asJsonMap(e)))
        .toList(growable: false);
  });

  @override
  Future<EmployeeDocument> create(
    String workspaceId,
    String membershipId, {
    required String type,
    required String title,
    String? documentNumber,
    String? expiresAt,
    String? notes,
  }) => request(() async {
    final res = await dio.post<Object?>(
      '/workspaces/$workspaceId/employees/$membershipId/documents',
      data: {
        'type': type,
        'title': title.trim(),
        'documentNumber': ?documentNumber,
        'expiresAt': ?expiresAt,
        'notes': ?notes,
      },
    );
    return EmployeeDocument.fromJson(asJsonMap(res.data));
  });

  @override
  Future<void> remove(
    String workspaceId,
    String membershipId,
    String documentId,
  ) => request(
    () => dio.delete<Object?>(
      '/workspaces/$workspaceId/employees/$membershipId/documents/$documentId',
    ),
  );

  @override
  Future<List<EmployeeDocument>> listExpiring(
    String workspaceId, {
    int days = 30,
  }) => request(() async {
    final res = await dio.get<Object?>(
      '/workspaces/$workspaceId/documents/expiring',
      queryParameters: {'days': days},
    );
    final body = asJsonMap(res.data);
    return asJsonList(body['data'])
        .map((e) => EmployeeDocument.fromJson(asJsonMap(e)))
        .toList(growable: false);
  });
}
