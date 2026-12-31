import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import 'activity.dart';
import 'backdrop.dart';
import 'board.dart';
import 'ink.dart';
import 'office.dart';
import 'travel.dart';
import 'worker.dart';

class ScenePainter extends CustomPainter {
  ScenePainter(this.activity, this.hour, this.phase, {this.compact = false})
    : super(repaint: phase);
  final Activity activity;
  final int hour;
  final Animation<double> phase;
  final bool compact;
  @override
  void paint(Canvas canvas, Size size) {
    final manager = activity.index >= 6 && activity.index < 12;
    final moving = activity == Activity.run || activity == Activity.cycle;
    final accent = compact
        ? const [mint, lilac, coral, sea, gold][activity.index % 5]
        : manager
        ? lilac
        : mint;
    final s = InkScene(canvas, phase.value, accent, activity.index);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    final scale = size.height / (compact ? 206 : 224);
    canvas.scale(scale, scale);
    canvas.translate(-160, -112);
    if (!compact) {
      backdrop(s, hour, moving);
    } else {
      s.oval(160, 192, 158, 12, ink.withValues(alpha: .2));
    }
    if (manager) {
      board(s, activity);
    } else if (moving) {
      travel(s, activity == Activity.cycle);
    } else if (activity == Activity.coffee || activity == Activity.laptop) {
      office(s, activity);
    } else {
      worker(s, activity);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ScenePainter old) =>
      old.activity != activity ||
      old.hour != hour ||
      old.phase != phase ||
      old.compact != compact;
}
