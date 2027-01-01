import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/entities/copilot_reply.dart';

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
  final scheme = Theme.of(context).colorScheme;
  return ListView.separated(
    itemCount: messages.length,
    separatorBuilder: (_, _) => const SizedBox(height: 8),
    itemBuilder: (context, index) {
      final msg = messages[index];
      final bg = msg.user
          ? scheme.primaryContainer
          : scheme.surfaceContainerHighest;
      final fg = msg.user ? scheme.onPrimaryContainer : scheme.onSurface;
      return Align(
        alignment: msg.user
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(msg.text, style: TextStyle(color: fg)),
              if (msg.reply case final reply?
                  when reply.highlights.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final h in reply.highlights)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text('${h.label}: ${h.value}'),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
