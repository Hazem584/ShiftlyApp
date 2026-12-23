import 'package:flutter/material.dart';
import 'package:shiftly/features/chat/domain/entities/chat_models.dart';

import 'shiftly_chat_message_list_state.dart';

class ShiftlyChatMessageList extends StatefulWidget {
  const ShiftlyChatMessageList({
    required this.messages,
    required this.currentMembershipId,
    required this.loading,
    required this.failureMessage,
    required this.hasMore,
    required this.loadingOlder,
    required this.onLoadOlder,
    required this.onRetry,
    required this.messageBuilder,
    this.trailingMessages = const [],
    this.bottomPadding = 12,
    this.focusMessageId,
    super.key,
  });

  final List<ChatMessage> messages;
  final String currentMembershipId;
  final bool loading, hasMore, loadingOlder;
  final String? failureMessage, focusMessageId;
  final Future<void> Function() onLoadOlder;
  final VoidCallback onRetry;
  final Widget Function(ChatMessage message, bool mine, bool showSender)
  messageBuilder;
  final List<Widget> trailingMessages;
  final double bottomPadding;

  @override
  State<ShiftlyChatMessageList> createState() => ShiftlyChatMessageListState();
}
