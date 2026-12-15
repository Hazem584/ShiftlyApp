import 'package:shiftly/features/chat/domain/entities/chat_models.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as stream;

import 'stream_chat_connection.dart';
import 'stream_chat_mapper.dart';
import 'stream_chat_request.dart';

Future<ChatMessagePage> searchStreamMessages(
  StreamChatConnection connection,
  String workspaceId,
  String groupId, {
  String? query,
  bool pinned = false,
  String? cursor,
}) => streamChatRequest(() async {
  final channel = await connection.channel(workspaceId, groupId);
  final result = await channel.search(
    query: query?.isEmpty == true ? null : query,
    messageFilters: pinned ? stream.Filter.equal('pinned', true) : null,
    paginationParams: stream.PaginationParams(limit: 30, next: cursor),
  );
  final messages = result.results
      .map((r) => r.message)
      .where(StreamChatMapper.supported)
      .map((m) => StreamChatMapper.message(m, groupId))
      .toList();
  return ChatMessagePage(messages: messages, nextCursor: result.next);
});
