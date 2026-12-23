import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';
import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_documents_repository.dart';

import 'employee_document_preview_bytes.dart';
import 'employee_documents_api_helpers.dart';

class EmployeeDocumentsApiRepository extends ApiWorkforceBase
    implements EmployeeDocumentsRepository {
  EmployeeDocumentsApiRepository(super.dio);
  final _expiringCache = ShortTtlCache<List<EmployeeDocument>>(
    resource: 'documents',
  );
  String _docsPath(String ws, String member) =>
      '/workspaces/$ws/employees/$member/documents';

  @override
  Future<List<EmployeeDocument>> listForEmployee(String ws, String member) =>
      request(() async {
        final res = await dio.get<Object?>(_docsPath(ws, member));
        return parseEmployeeDocumentList(res.data);
      });

  @override
  Future<EmployeeDocument> create(
    String ws,
    String member, {
    required String type,
    required String title,
    String? documentNumber,
    String? expiresAt,
    String? notes,
  }) => request(() async {
    final res = await dio.post<Object?>(
      _docsPath(ws, member),
      data: {
        'type': type,
        'title': title.trim(),
        'documentNumber': ?documentNumber,
        'expiresAt': ?expiresAt,
        'notes': ?notes,
      },
    );
    _expiringCache.clear();
    return EmployeeDocument.fromJson(asJsonMap(res.data));
  });

  @override
  Future<void> remove(String ws, String member, String docId) =>
      request(() async {
        await dio.delete<Object?>('${_docsPath(ws, member)}/$docId');
        _expiringCache.clear();
      });

  @override
  Future<List<EmployeeDocument>> listExpiring(String ws, {int days = 30}) =>
      _expiringCache.getOrFetch(
        '$ws:$days',
        () => request(() async {
          final res = await dio.get<Object?>(
            '/workspaces/$ws/documents/expiring',
            queryParameters: {'days': days},
          );
          return parseEmployeeDocumentList(res.data);
        }),
      );

  @override
  Future<void> uploadFile(
    String ws,
    String member,
    String docId, {
    required List<int> bytes,
    required String fileName,
    required String mimeType,
  }) => request(() async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: fileName,
        contentType: DioMediaType.parse(mimeType),
      ),
    });
    await dio.post<Object?>('${_docsPath(ws, member)}/$docId/file', data: form);
  });

  @override
  Future<Uint8List> getPreviewBytes(String ws, String member, String docId) =>
      getFileUrl(ws, member, docId).then(fetchEmployeeDocumentPreviewBytes);

  @override
  Future<String> getFileUrl(String ws, String member, String docId) => request(
    () async =>
        asJsonMap(
          (await dio.get<Object?>('${_docsPath(ws, member)}/$docId/file-url'))
              .data,
        )['url']?.toString() ??
        '',
  );
}
