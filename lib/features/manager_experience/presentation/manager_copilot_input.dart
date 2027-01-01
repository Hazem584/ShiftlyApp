import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget buildCopilotInputRow(
  BuildContext context,
  TextEditingController controller,
  bool loading,
  ValueChanged<String> onSend,
) => Row(
  children: [
    Expanded(
      child: TextField(
        key: const Key('copilot-input'),
        controller: controller,
        textInputAction: TextInputAction.send,
        onSubmitted: onSend,
        decoration: InputDecoration(
          hintText: context.tr('Ask your workspace data…'),
        ),
      ),
    ),
    const SizedBox(width: 8),
    IconButton.filled(
      key: const Key('copilot-send'),
      onPressed: loading ? null : () => onSend(controller.text),
      icon: const Icon(Icons.send_rounded),
    ),
  ],
);
