import 'dart:math';

import 'activity.dart';
import 'figure.dart';
import 'ink.dart';

void office(InkScene s, Activity scene) {
  final f = s.wave;
  final coffee = scene == Activity.coffee;
  s.box(102, 112, 14, 76, navy);
  s.box(78, 184, 65, 7, ink);
  s.box(70, 78, 24, 73, lilac, 11, navy);
  s.box(74, 137, 81, 15, navy, 7);
  s.line(114, 130, 166, 135, navy, 20);
  s.line(166, 135, 167, 182, navy, 16);
  s.line(163, 186, 185, 186, coral, 10);
  s.box(95, 77 + 2 * f, 46, 57, s.accent, 16, sea);
  s.head(120, 61 + 2 * f, bun: coffee);
  s.box(208, 130, 12, 62, navy);
  s.box(130, 123, 130, 12, navy);
  s.box(132, 123, 126, 4, lilac);
  s.line(170, 119, 221, 119, ink, 6);
  s.c.save();
  s.c.translate(218, 118);
  s.c.rotate(.25 + .1 * f);
  s.box(-6, -45, 15, 46, navy, 4, lilac);
  s.c.restore();
  final x = coffee ? 153 + 10 * f : 179.0;
  final y = coffee ? 87 + 17 * f : 115 + 2 * s.bounce;
  s.arm(113, 93, 131, 119, x, y, s.accent);
  if (coffee) {
    s.ring(x + 17, y - 4, 6, white);
    s.box(x - 6, y - 15, 24, 20, coral, 5);
    s.box(x - 7, y - 16, 26, 4, white);
    for (var i = 0; i < 2; i++) {
      final v = (s.t + i * .5) % 1;
      s.oval(
        x + 5 + sin(v * 6) * 3,
        y - 22 - v * 15,
        5,
        10,
        white.withValues(alpha: 1 - v),
      );
    }
  } else {
    for (var i = 0; i < 3; i++) {
      s.box(166, 46 + i * 10 + f, 23 + i * 6, 4, s.accent);
    }
  }
}
