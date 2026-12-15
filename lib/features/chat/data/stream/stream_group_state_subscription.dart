import 'package:shiftly/features/chat/domain/repositories/chat_realtime.dart';

import 'stream_chat_connection.dart';
import 'stream_event_filters.dart';
import 'stream_event_listener.dart';

ChatRealtimeSubscription subscribeStreamGroupState(
  StreamChatConnection connection,
  String groupId,
  void Function() changed,
) => listenStreamEvents(
  connection,
  (event) {
    if (isStreamGroupStateEvent(event, groupId)) {
      changed();
    }
  },
  changed,
);
