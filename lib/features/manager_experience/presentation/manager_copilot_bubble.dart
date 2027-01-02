import 'package:flutter/material.dart';
import 'package:shiftly/features/dashboard/domain/entities/copilot_reply.dart';

Widget buildCopilotBubble(
  BuildContext context,
  ({bool user, String text, CopilotReply? reply}) msg,
) {
  final scheme = Theme.of(context).colorScheme;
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
          if (msg.reply?.usedAiModel == true)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '✨ Gemini AI',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
            ),
          Text(msg.text, style: TextStyle(color: fg)),
          if (msg.reply case final r? when r.highlights.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final h in r.highlights)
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
}
