import 'package:flutter/material.dart';

import '../motion_helpers.dart';
import 'activity.dart';
import 'launch_art.dart';
import 'scene_painter.dart';
import 'scene_view.dart';

class SceneViewState extends State<SceneView>
    with SingleTickerProviderStateMixin {
  late final motion = AnimationController(vsync: this);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(SceneView oldWidget) {
    super.didUpdateWidget(oldWidget);
    sync();
  }

  void sync() {
    final still = !canRunAmbientAnimation(context);
    final period = Duration(
      milliseconds: widget.activity == Activity.run ? 780 : 1520,
    );
    if (still || widget.pull != null) {
      motion.stop();
      motion.value = still ? .14 : widget.pull! * .35;
    } else if (!motion.isAnimating || motion.duration != period) {
      motion.duration = period;
      if (!widget.small) {
        motion.value =
            (LaunchArt.elapsed.elapsedMilliseconds % period.inMilliseconds) /
            period.inMilliseconds;
      }
      motion.repeat();
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AspectRatio(
      aspectRatio: 320 / 224,
      child: CustomPaint(
        painter: ScenePainter(
          widget.activity,
          widget.hour,
          motion,
          compact: widget.small,
        ),
      ),
    ),
  );
}
