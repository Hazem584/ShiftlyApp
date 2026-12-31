import 'dart:math';
import 'dart:ui';

import 'figure.dart';
import 'ink.dart';

void travel(InkScene s, bool bike) {
  final f = s.t * 2 * pi;
  final y = (bike ? 115.0 : 116.0) + s.bounce * (bike ? 1 : 4);
  if (bike) {
    for (final x in [101.0, 216.0]) {
      s.dot(x, 157, 33, white);
      for (var i = 0; i < 8; i++) {
        s.line(
          x,
          157,
          x + 32 * cos(f + i * pi / 4),
          157 + 32 * sin(f + i * pi / 4),
          lilac,
          1.5,
        );
      }
      s.ring(x, 157, 33, navy, 6);
    }
    s.line(101, 157, 139, 117, sea, 6);
    s.line(101, 157, 158, 157, sea, 6);
    s.line(139, 117, 158, 157, sea, 6);
    s.line(139, 117, 197, 113, sea, 6);
    s.line(158, 157, 197, 113, sea, 6);
    s.line(216, 157, 188, 90, navy, 6);
    s.line(184, 90, 201, 88, ink, 5);
    s.dot(158, 157, 9, navy);
  }
  void leg(double phase, Color color) {
    final v = sin(phase), u = cos(phase);
    final kx = bike ? 174 + 12 * v : 151 + 27 * v;
    final ky = bike ? 130 + 15 * u : y + 30 - 11 * v;
    final x = bike ? 158 + 19 * v : 139 + 43 * v;
    final foot = bike ? 157 + 19 * u : min(185.0, 174 - 15 * u + 9 * v);
    s.line(140, y, kx, ky, color, 18);
    s.line(kx, ky, x, foot, color, 13);
    s.line(x - 2, foot, x + 11, foot + 1, coral, 9);
    s.line(x - 5, foot + 4, x + 15, foot + 5, white, 3);
  }

  leg(f + pi, ink);
  s.arm(
    157,
    y - 36,
    175 + 13 * s.wave,
    y - 14,
    bike ? 196 : 180 + 26 * s.wave,
    bike ? 90 : y - 24 + 16 * s.wave,
    sea,
  );
  leg(f, navy);
  s.line(139, y - 4, 157, y - 36, s.accent, 37);
  s.box(116, y - 53, 24, 43, coral, 9, gold);
  s.line(124, y - 24, 134, y - 24, white);
  s.head(166, y - 65, cap: true);
  s.arm(
    151,
    y - 35,
    bike ? 169 : 143 - 22 * s.wave,
    y - 9,
    bike ? 194 : 156 - 35 * s.wave,
    bike ? 90 : y - 14 + 20 * s.wave,
    s.accent,
  );
}
