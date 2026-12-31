import 'dart:math';
import 'dart:ui';

import 'ink.dart';

void backdrop(InkScene s, int hour, bool moving) {
  final night = hour >= 19 || hour < 5;
  final sunset = hour >= 16 && hour < 19;
  final glow = night
      ? lilac
      : sunset
      ? coral
      : gold;
  s.oval(160, 117, 245, 180, s.accent.withValues(alpha: .12));
  s.dot(223, 55, 36, glow.withValues(alpha: .18));
  s.dot(223, 55, 24, night ? white : glow);
  if (night) s.dot(232, 48, 20, const Color(0xff635ea2));
  for (var i = 0; i < 3; i++) {
    final x = 70.0 + i * 81 + sin(s.t * 2 * pi + i) * 5;
    final y = 46.0 + i % 2 * 23;
    if (night) {
      s.line(x - 4, y, x + 4, y, white, 2);
      s.line(x, y - 4, x, y + 4, white, 2);
    } else {
      s.box(x - 18, y, 42, 8, white, 6);
      s.dot(x, y, 9, white);
      s.dot(x + 10, y, 6, white);
    }
  }
  s.c.save();
  s.c.clipRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(18, 60, 284, 130),
      const Radius.circular(38),
    ),
  );
  for (var i = 0; i < 12; i++) {
    final x = i * 31.0 - (moving ? s.t * 93 : 0);
    final h = 50.0 + (i % 3) * 18;
    s.box(x, 188 - h, 29, h, s.accent.withValues(alpha: .21));
    for (var k = 0; k < 3; k++) {
      s.box(x + 6, 196 - h + k * 12, 6, 6, white.withValues(alpha: .6), 1);
    }
  }
  s.c.restore();
  s.oval(160, 190, 278, 34, s.accent.withValues(alpha: .22));
  s.oval(157, 192, 166, 13, ink.withValues(alpha: .22));
}
