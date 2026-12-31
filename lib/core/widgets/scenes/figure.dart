import 'dart:ui';

import 'ink.dart';

extension Figure on InkScene {
  Color get complexion =>
      const [skin, Color(0xffb97152), Color(0xfff3b68e)][variant % 3];
  void head(double x, double y, {bool cap = false, bool bun = false}) {
    final hair = const [
      ink,
      Color(0xff452937),
      Color(0xff713e32),
      ink,
    ][variant % 4];
    if (bun) dot(x - 15, y - 12, 9, hair);
    box(x - 6, y + 6, 11, 18, complexion, 5);
    box(
      x - 13,
      y - 13,
      29,
      30,
      complexion,
      12,
      Color.lerp(complexion, white, .22)!,
    );
    dot(x + 15, y + 3, 3, complexion);
    oval(x - 5, y - 10, 31, 20, hair);
    oval(x + 6, y - 14, 23, 12, hair);
    oval(x - 11, y, 12, 23, hair);
    dot(x - 5, y + 4, 4, complexion);
    dot(x + 10, y, 1.7, ink);
    line(x + 10, y + 10, x + 14, y + 9, ink, 1.3);
    if (cap) {
      box(x - 18, y - 22, 33, 14, coral, 9);
      line(x - 13, y - 9, x + 23, y - 9, gold, 5);
    }
  }

  void arm(
    double x,
    double y,
    double a,
    double b,
    double u,
    double v,
    Color color,
  ) {
    line(x, y, a, b, color, 13);
    line(a, b, u, v, complexion, 9);
    dot(u, v, 5, complexion);
  }
}
