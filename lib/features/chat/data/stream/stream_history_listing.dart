import 'package:shiftly/features/chat/domain/entities/chat_models.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as stream;

import 'stream_chat_connection.dart';
import 'stream_chat_mapper.dart';
import 'stream_chat_request.dart';

Future<ChatMessagePage> listStreamMessages(
  StreamChatConnection connection,
  String workspaceId,
  String groupId, {
  String? cursor,
  int limit = 30,
}) => streamChatRequest(() async {
  final channel = await connection.channel(workspaceId, groupId);
  final state = await channel.query(
    messagesPagination: stream.PaginationParams(
      limit: limit,
      lessThan: cursor?.startsWith('stream:') == true
          ? cursor!.substring(7)
          : null,
    ),
  );
  final raw = state.messages ?? <stream.Message>[];
  final list = raw.where(StreamChatMapper.supported).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  if (raw.length < limit) {
    return ChatMessagePage(
      messages: list.map((m) => StreamChatMapper.message(m, groupId)).toList(),
      nextCursor: null,
    );
  }
  final oldest = List<stream.Message>.of(raw)
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return ChatMessagePage(
    messages: list.map((m) => StreamChatMapper.message(m, groupId)).toList(),
    nextCursor: 'stream:${oldest.first.id}',
  );
});
