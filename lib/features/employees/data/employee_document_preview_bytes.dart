import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:shiftly/core/config/app_config.dart';
import 'package:shiftly/core/di/service_locator.dart';

const _maxPreviewBytes = 6 * 1024 * 1024;
const _allowedTypes = {
  'image/jpeg',
  'image/png',
  'image/webp',
  'application/pdf',
};

Future<Uint8List> fetchEmployeeDocumentPreviewBytes(String signedUrl) async {
  final uri = Uri.parse(signedUrl);
  if (uri.scheme != 'https' || uri.host.isEmpty || uri.userInfo.isNotEmpty) {
    throw const FormatException('Invalid document preview URL');
  }
  if (getIt.isRegistered<AppConfig>() &&
      uri.host.toLowerCase() !=
          getIt<AppConfig>().supabaseUrl.host.toLowerCase()) {
    throw const FormatException('Untrusted document preview host');
  }
  // Use a separate client so workspace credentials stay with the API.
  final client = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      followRedirects: false,
    ),
  );
  try {
    final response = await client.getUri<ResponseBody>(
      uri,
      options: Options(responseType: ResponseType.stream),
    );
    final rawType = response.headers.value('content-type') ?? '';
    final mime = rawType.split(';').first.trim().toLowerCase();
    if (!_allowedTypes.contains(mime)) {
      throw const FormatException('Unsupported document content type');
    }
    final contentLength = int.tryParse(
      response.headers.value('content-length') ?? '',
    );
    if (contentLength != null && contentLength > _maxPreviewBytes) {
      throw const FormatException('Document preview exceeds size limit');
    }
    final body = response.data;
    if (body == null) throw const FormatException('Empty document');
    final builder = BytesBuilder(copy: false);
    await for (final chunk in body.stream) {
      if (builder.length + chunk.length > _maxPreviewBytes) {
        throw const FormatException('Document preview exceeds size limit');
      }
      builder.add(chunk);
    }
    final bytes = builder.takeBytes();
    if (bytes.isEmpty) throw const FormatException('Empty document');
    return bytes;
  } finally {
    client.close();
  }
}
