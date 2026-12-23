import 'dart:typed_data';

import 'package:dio/dio.dart';

Future<Uint8List> downloadChatDocument(
  Dio client,
  Uri url,
  int maxBytes,
  void Function() check,
) async {
  if (url.scheme != 'https' || url.userInfo.isNotEmpty) {
    throw const FormatException('Invalid media URL');
  }
  final response = await client.get<ResponseBody>(
    url.toString(),
    options: Options(responseType: ResponseType.stream, followRedirects: false),
  );
  final body = response.data;
  if (body == null) throw const FormatException('Empty document');
  final buffer = BytesBuilder(copy: false);
  await for (final chunk in body.stream) {
    check();
    if (buffer.length + chunk.length > maxBytes) {
      throw const FormatException('Invalid document size');
    }
    buffer.add(chunk);
  }
  return buffer.takeBytes();
}
