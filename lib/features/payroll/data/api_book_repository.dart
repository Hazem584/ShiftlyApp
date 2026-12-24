import 'package:shiftly/core/network/api_client.dart';

import '../domain/book_repository.dart';

class ApiBookRepository implements BookRepository {
  const ApiBookRepository(this.client);
  final ApiClient client;
  String _root(String ws) => '/workspaces/$ws/payroll/book';
  @override
  Future<PayData> read(
    String ws,
    String path, {
    PayData query = const {},
  }) async => (await client.dio.get<PayData>(
    '${_root(ws)}$path',
    queryParameters: query,
  )).data!;
  @override
  Future<void> write(String ws, String path, PayData data) async {
    await client.dio.post<Object?>('${_root(ws)}/$path', data: data);
  }

  @override
  Future<List<PayData>> list(String ws, String date, {String? member}) async {
    final result = <PayData>[];
    String? cursor;
    do {
      final page = await read(
        ws,
        '',
        query: {'date': date, 'member': ?member, 'cursor': ?cursor},
      );
      result.addAll(payRows(page['rows']));
      cursor = page['nextCursor'];
    } while (cursor != null);
    return result;
  }
}
