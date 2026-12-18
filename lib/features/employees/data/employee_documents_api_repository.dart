import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';
import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_documents_repository.dart';

import 'employee_document_preview_bytes.dart';

class EmployeeDocumentsApiRepository extends ApiWorkforceBase
    implements EmployeeDocumentsRepository {
  EmployeeDocumentsApiRepository(super.dio);
  final _expiringCache = ShortTtlCache<List<EmployeeDocument>>();

  @override
  Future<List<EmployeeDocument>> listForEmployee(String workspaceId, String membershipId) =>
      request(() async {
        final res = await dio.get<Object?>('/workspaces/$workspaceId/employees/$membershipId/documents');
        final body = asJsonMap(res.data);
        return asJsonList(body['data']).map((e) => EmployeeDocument.fromJson(asJsonMap(e))).toList(growable: false);
      });

  @override
  Future<EmployeeDocument> create(
    String workspaceId, String membershipId, {
    required String type, required String title, String? documentNumber, String? expiresAt, String? notes,
  }) => request(() async {
    final res = await dio.post<Object?>(
      '/workspaces/$workspaceId/employees/$membershipId/documents',
      data: {'type': type, 'title': title.trim(), 'documentNumber': ?documentNumber, 'expiresAt': ?expiresAt, 'notes': ?notes},
    );
    _expiringCache.clear();
    return EmployeeDocument.fromJson(asJsonMap(res.data));
  });

  @override
  Future<void> remove(String workspaceId, String membershipId, String documentId) =>
      request(() async {
        await dio.delete<Object?>('/workspaces/$workspaceId/employees/$membershipId/documents/$documentId');
        _expiringCache.clear();
      });

  @override
  Future<List<EmployeeDocument>> listExpiring(String workspaceId, {int days = 30}) =>
      _expiringCache.getOrFetch(
        '$workspaceId:$days',
        () => request(() async {
          final res = await dio.get<Object?>('/workspaces/$workspaceId/documents/expiring', queryParameters: {'days': days});
          final body = asJsonMap(res.data);
          return asJsonList(body['data']).map((e) => EmployeeDocument.fromJson(asJsonMap(e))).toList(growable: false);
        }),
      );

  @override
  Future<void> uploadFile(
    String workspaceId, String membershipId, String documentId, {
    required List<int> bytes, required String fileName, required String mimeType,
  }) => request(() async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName, contentType: DioMediaType.parse(mimeType)),
    });
    await dio.post<Object?>(
      '/workspaces/$workspaceId/employees/$membershipId/documents/$documentId/file',
      data: form,
    );
  });

  @override
  Future<Uint8List> getPreviewBytes(
    String workspaceId,
    String membershipId,
    String documentId,
  ) async {
    final url = await getFileUrl(workspaceId, membershipId, documentId);
    return fetchEmployeeDocumentPreviewBytes(url);
  }

  @override
  Future<String> getFileUrl(String workspaceId, String membershipId, String documentId) => request(() async {
    final res = await dio.get<Object?>(
      '/workspaces/$workspaceId/employees/$membershipId/documents/$documentId/file-url',
    );
    return asJsonMap(res.data)['url']?.toString() ?? '';
  });
}
