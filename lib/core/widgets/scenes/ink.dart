import 'dart:math';
import 'dart:ui';

const navy = Color(0xff213154),
    mint = Color(0xff38dbc1),
    lilac = Color(0xffa799ff),
    gold = Color(0xffffbc62),
    coral = Color(0xffff795e),
    white = Color(0xfff9fbff),
    skin = Color(0xffec9d72),
    ink = Color(0xff162341);
const sea = Color(0xff158d94);

class InkScene {
  InkScene(this.c, this.t, this.accent, this.variant);
  final int variant;
  final Canvas c;
  final double t;
  final Color accent;
  double get wave => sin(t * 2 * pi);
  double get bounce => cos(t * 4 * pi);
  void line(
    double x,
    double y,
    double a,
    double b,
    Color color, [
    double w = 3,
  ]) {
    c.drawLine(
      Offset(x, y),
      Offset(a, b),
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w
        ..color = color,
    );
  }

  void oval(double x, double y, double w, double h, Color color) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      Paint()..color = color,
    );
  }

  void dot(double x, double y, double r, Color color) =>
      oval(x, y, 2 * r, 2 * r, color);
  void box(
    double x,
    double y,
    double w,
    double h,
    Color color, [
    double r = 4,
    Color? end,
  ]) {
    final rect = Rect.fromLTWH(x, y, w, h);
    final paint = Paint()..color = color;
    if (end != null) {
      paint.shader = Gradient.linear(rect.topLeft, rect.bottomRight, [
        color,
        end,
      ]);
    }
    c.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)), paint);
  }

  void ring(double x, double y, double r, Color color, [double w = 3]) {
    c.drawCircle(
      Offset(x, y),
      r,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w,
    );
  }

  void tick(double x, double y, Color color) {
    line(x - 5, y, x - 1, y + 4, color);
    line(x - 1, y + 4, x + 6, y - 5, color);
  }
}
