import 'package:shiftly/features/chat/domain/entities/chat_models.dart';

import '../stream_attachment_url.dart';
import '../stream_chat_repository_base.dart';
import '../stream_chat_request.dart';

mixin StreamMediaUrl on StreamChatRepositoryBase {
  @override
  Future<ChatMediaUrl> mediaUrl(
    String workspaceId,
    String groupId,
    String messageId,
  ) => streamChatRequest(() async {
    final client = await requireStreamClient(workspaceId);
    // Single-message lookup refreshes Stream's expiring CDN signatures.
    final response = await client.getMessage(messageId);
    return streamAttachmentUrl(response, groupId);
  });
}
