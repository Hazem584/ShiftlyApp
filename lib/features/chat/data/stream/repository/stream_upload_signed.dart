import 'dart:typed_data';

import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/features/chat/domain/entities/chat_models.dart';
import 'package:shiftly/features/chat/domain/entities/chat_upload_cancellation.dart';

import '../stream_chat_repository_base.dart';
import '../stream_chat_request.dart';

mixin StreamUploadSigned on StreamChatRepositoryBase {
  @override
  Future<void> uploadSigned(
    ChatUploadAuthorization authorization,
    Uint8List bytes,
    String mimeType, {
    void Function(int, int)? onProgress,
    ChatUploadCancellation? cancellation,
  }) => streamChatRequest(() async {
    if (authorization.bucket != 'stream-chat') {
      throw const ApiException(
        code: 'UNSUPPORTED_UPLOAD_DESTINATION',
        kind: FailureKind.validation,
        message: 'Unsupported upload destination.',
      );
    }
    return media.upload(
      authorization,
      bytes,
      mimeType,
      onProgress: onProgress,
      cancellation: cancellation,
    );
  });
}
