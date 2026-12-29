import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

void showStatusSnack(BuildContext context, String message, Widget icon) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          IconTheme(
            data: IconThemeData(
              color: Theme.of(context).colorScheme.onInverseSurface,
            ),
            child: MotionEntry(child: icon),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
    ),
    snackBarAnimationStyle: AnimationStyle(
      duration: motionDuration(context, 240),
      reverseDuration: motionDuration(context, 180),
    ),
  );
}
