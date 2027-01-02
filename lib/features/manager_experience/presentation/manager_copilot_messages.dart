import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/entities/copilot_reply.dart';

import 'manager_copilot_bubble.dart';

export 'manager_copilot_input.dart';

const _starterPrompts = <String>[
  'Who was late the most this month?',
  'What is today’s labor cost?',
  'Any fraud flags or burnout risks?',
];

Widget buildCopilotMessages(
  BuildContext context,
  List<({bool user, String text, CopilotReply? reply})> messages,
  ValueChanged<String> onAsk,
) {
  if (messages.isEmpty) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final prompt in _starterPrompts)
          ActionChip(
            label: Text(context.tr(prompt)),
            onPressed: () => onAsk(context.tr(prompt)),
          ),
      ],
    );
  }
  final lastSuggestions = messages.last.reply?.suggestions ?? const [];
  return ListView.separated(
    itemCount: messages.length + (lastSuggestions.isNotEmpty ? 1 : 0),
    separatorBuilder: (_, _) => const SizedBox(height: 8),
    itemBuilder: (context, index) {
      if (index == messages.length) {
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in lastSuggestions.take(3))
              ActionChip(
                visualDensity: VisualDensity.compact,
                label: Text(s),
                onPressed: () => onAsk(s),
              ),
          ],
        );
      }
      return buildCopilotBubble(context, messages[index]);
    },
  );
}
