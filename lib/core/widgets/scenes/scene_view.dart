import 'package:flutter/material.dart';

import 'activity.dart';
import 'scene_view_state.dart';

class SceneView extends StatefulWidget {
  const SceneView(
    this.activity,
    this.hour, {
    super.key,
    this.small = false,
    this.pull,
  });
  final Activity activity;
  final int hour;
  final bool small;
  final double? pull;
  @override
  State<SceneView> createState() => SceneViewState();
}
