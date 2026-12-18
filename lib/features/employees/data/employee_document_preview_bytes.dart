import 'dart:typed_data';

import 'package:dio/dio.dart';

Future<Uint8List> fetchEmployeeDocumentPreviewBytes(String signedUrl) async {
  final uri = Uri.parse(signedUrl);
  if (uri.scheme != 'https' || uri.host.isEmpty || uri.userInfo.isNotEmpty) {
    throw const FormatException('Invalid document preview URL');
  }
  // Use a separate client so workspace credentials stay with the API.
  final client = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
  try {
    final response = await client.getUri<List<int>>(
      uri,
      options: Options(responseType: ResponseType.bytes),
    );
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const FormatException('Empty document');
    }
    return Uint8List.fromList(bytes);
  } finally {
    client.close();
  }
}
