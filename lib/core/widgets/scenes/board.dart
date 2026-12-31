import 'dart:math';

import 'activity.dart';
import 'figure.dart';
import 'ink.dart';

void board(InkScene s, Activity scene) {
  final f = s.wave, a = s.accent;
  final meeting = scene == Activity.meeting;
  s.box(158, 54, 10, 132, ink);
  s.box(242, 54, 10, 132, ink);
  s.box(124, 35, 152, 108, navy, 12, ink);
  s.box(130, 41, 140, 96, white, 8);
  s.box(141, 51, 43, 6, navy);
  for (var i = 0; i < 3; i++) {
    s.dot(239 + i * 8, 54, 2.5, [mint, lilac, coral][i]);
  }
  if (scene == Activity.analytics || meeting) {
    for (var i = 0; i < 5; i++) {
      final h = 24 + i * 7 + sin(s.t * 2 * pi + i) * 9;
      s.box(145 + i * 23, 126 - h, 15, h, i == 4 ? coral : a, 4, sea);
    }
  } else if (scene == Activity.roster) {
    for (var i = 0; i < 3; i++) {
      s.box(141 + i * 41, 67, 36, 59, lilac.withValues(alpha: .17));
      s.box(144 + i * 41, 71 + i * 13, 30, 11, [coral, mint, lilac][i]);
    }
    s.box(167 + 21 * f, 98 - 12 * f, 31, 11, navy);
  } else {
    for (var i = 0; i < 3; i++) {
      final y = 75 + i * 21.0;
      s.dot(150, y, 8, scene == Activity.assign ? [coral, gold, mint][i] : a);
      s.box(166, y - 2, 46 + i * 5, 5, navy);
      if (scene == Activity.assign) {
        s.box(224, y - 5, 18 + 8 * sin(s.t * 2 * pi + i), 10, lilac);
      } else if (i < 2 || f > -.25) {
        s.tick(244, y, sea);
      }
    }
  }
  s.line(96, 126, 85, 185, ink, 14);
  s.line(105, 126, 119, 185, navy, 15);
  for (final x in [85.0, 119.0]) {
    s.line(x - 4, 189, x + 11, 189, ink, 8);
  }
  s.box(76, 77, 46, 57, a, 14, navy);
  s.head(99, 58 + f * 2, bun: scene.index.isEven);
  s.arm(85, 92, 76, 116, 94, 125, a);
  s.arm(112, 91, 132, 107, 161 + 6 * f, 86 + 13 * f, a);
  s.line(161 + 6 * f, 86 + 13 * f, 193 + 13 * f, 68 + 18 * f, navy, 3);
  if (scene == Activity.approve) {
    s.dot(214, 125, 20, sea);
    s.tick(214, 125, white);
  }
  if (meeting) {
    for (final x in [166.0, 225.0]) {
      s.box(x - 23, 159, 46, 35, sea, 15, ink);
      s.dot(x, 148 + f, 17, navy);
    }
  }
}
