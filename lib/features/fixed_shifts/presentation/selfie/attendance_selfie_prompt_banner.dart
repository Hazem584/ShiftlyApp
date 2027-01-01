import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget selfieLivenessPromptBanner(BuildContext context, String prompt) {
  final scheme = Theme.of(context).colorScheme;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(
          Icons.verified_user_outlined,
          size: 18,
          color: scheme.onPrimaryContainer,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${context.tr('Live check:')} ${context.tr(prompt)}',
            style: TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
