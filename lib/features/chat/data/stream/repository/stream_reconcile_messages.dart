import 'package:shiftly/features/chat/domain/entities/chat_models.dart';

import '../stream_chat_mapper.dart';
import '../stream_chat_repository_base.dart';
import '../stream_chat_request.dart';

mixin StreamReconcileMessages on StreamChatRepositoryBase {
  @override
  Future<List<ChatMessage>> reconcileMessages(
    String workspaceId,
    String groupId,
    List<String> ids,
  ) => streamChatRequest(() async {
    await requireStreamClient(workspaceId);
    final channel = await connection.channel(workspaceId, groupId);
    final response = await channel.getMessagesById(ids);
    return response.messages
        .where(StreamChatMapper.supported)
        .map((m) => StreamChatMapper.message(m, groupId))
        .toList();
  });
}
