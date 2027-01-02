import 'package:flutter/material.dart';
import 'package:shiftly/features/dashboard/domain/entities/copilot_reply.dart';

final _arabicRe = RegExp(r'[\u0600-\u06FF]');

Widget buildCopilotBubble(
  BuildContext context,
  ({bool user, String text, CopilotReply? reply}) msg,
) {
  final scheme = Theme.of(context).colorScheme;
  final isAr = _arabicRe.hasMatch(msg.text);
  final textDir = isAr ? TextDirection.rtl : TextDirection.ltr;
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
      child: Directionality(
        textDirection: textDir,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (msg.reply?.usedAiModel == true)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '✨ Gemini AI',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ),
            Text(
              msg.text,
              textDirection: textDir,
              style: TextStyle(color: fg),
            ),
            if (msg.reply case final r? when r.highlights.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final h in r.highlights)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '${h.label}: ${h.value}',
                        textDirection: _arabicRe.hasMatch(h.label)
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
