import 'package:stream_chat_flutter/stream_chat_flutter.dart' as stream;

import 'stream_chat_history.dart';

Future<({stream.Message? quote, Map<String, Object?> extra})> streamReply(
  StreamChatHistory history,
  String workspaceId,
  String groupId,
  String? replyToMessageId,
) async {
  if (replyToMessageId == null) {
    return (quote: null, extra: <String, Object?>{});
  }
  final quote = await history.find(workspaceId, groupId, replyToMessageId);
  return (quote: quote, extra: <String, Object?>{});
}
