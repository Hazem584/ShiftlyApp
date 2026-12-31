import 'dart:math';

import 'activity.dart';
import 'ink.dart';

void props(InkScene s, Activity scene, double x, double y) {
  final f = s.wave;
  switch (scene) {
    case Activity.clock:
      s.box(198, 53, 62, 88, navy, 10, ink);
      s.dot(229, 83, 21, white);
      s.line(229, 83, 229, 68, navy);
      s.line(229, 83, 229 + 12 * f, 83 - 12 * cos(s.t * pi * 2), sea);
      s.box(209, 114, 41, 10, mint);
      s.box(x, y - 9, 29, 18, gold);
    case Activity.sweep:
      s.line(x - 10, y - 20, x + 26, 176, navy, 6);
      s.box(x + 3, 174, 49, 14, coral, 5, gold);
      for (var i = 0; i < 4; i++) {
        s.dot(x + 57 + i * 5, 181 - i * 3, 2, sea);
      }
    case Activity.paint:
      s.box(198, 36, 60, 153, white);
      s.box(204, y - 30, 40, 150 - y, lilac);
      s.line(x, y, 207, y - 26, navy);
      s.box(196, y - 37, 42, 14, sea, 5, mint);
    case Activity.garden:
      s.box(211, 159, 37, 31, coral, 7, gold);
      s.line(229, 160, 229, 116, sea);
      for (var i = 0; i < 4; i++) {
        s.oval(i.isEven ? 218 : 240, 121 + i * 9, 24, 12, mint);
      }
      s.box(x - 8, y - 2, 32, 25, sea);
      s.line(x + 16, y + 12, x + 41, y - 5, sea, 8);
      for (var i = 0; i < 3; i++) {
        s.dot(x + 44, y + ((s.t + i / 3) % 1) * 30, 2.5, lilac);
      }
    case Activity.camera:
      s.box(x - 16, y - 14, 41, 31, ink);
      s.dot(x + 9, y, 12, white);
      s.dot(x + 9, y, 8, sea);
      if (f > .72) {
        s.dot(x + 32, y - 16, 9, white);
      }
    case Activity.cook:
      s.line(x, y, x + 45, y + 5, ink, 6);
      s.box(x + 22, y, 68, 16, navy, 8);
      s.oval(x + 55, y - 7 - 28 * f.abs(), 37, 9, gold);
    case Activity.build:
      for (var i = 0; i < 4; i++) {
        s.box(179 + i % 2 * 32, 169 - i ~/ 2 * 20, 30, 18, coral);
      }
      s.box(x, y - 8, 34, 19, coral, 3, gold);
    case Activity.papers:
      for (var i = 0; i < 4; i++) {
        s.box(x - 3 + i * 2, y - i * 4, 51, 6, i.isEven ? white : lilac);
      }
      s.box(x + 8, y - 48, 36, 33, white);
      s.line(x + 16, y - 37, x + 34, y - 37, navy, 2);
    default:
      s.box(x - 8, y - 27, 54, 48, gold, 6, coral);
      s.box(x + 13, y - 27, 10, 48, white.withValues(alpha: .48), 1);
      s.box(x - 2, y + 3, 13, 8, white);
  }
}
