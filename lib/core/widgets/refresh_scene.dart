import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'motion_helpers.dart';
import 'scenes/activity.dart';
import 'scenes/scene_view.dart';

Widget refreshScene(
  BuildContext context,
  Activity scene,
  bool show,
  bool dragging,
  double height,
  double pull,
) => Positioned(
  left: 0,
  right: 0,
  top: 0,
  child: IgnorePointer(
    child: Center(
      child: AnimatedContainer(
        duration: motionDuration(context, dragging ? 45 : 180),
        height: show ? height : 0,
        width: 112,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(28),
        ),
        child: show
            ? Semantics(
                label: context.tr('Refreshing'),
                child: SceneView(
                  scene,
                  DateTime.now().hour,
                  small: true,
                  pull: dragging ? pull : null,
                ),
              )
            : null,
      ),
    ),
  ),
);
