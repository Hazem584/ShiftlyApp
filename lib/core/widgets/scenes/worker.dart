import 'activity.dart';
import 'figure.dart';
import 'ink.dart';
import 'props.dart';

void worker(InkScene s, Activity scene) {
  final f = s.wave;
  final camera = scene == Activity.camera;
  final lift = scene == Activity.paint
      ? 26.0
      : scene == Activity.build
      ? 16.0
      : 5.0;
  final x = 166 + f * (scene == Activity.sweep ? 25 : 6);
  final y = (camera ? 64.0 : 110.0) + lift * f;
  s.line(118, 124, 101, 185, ink, 16);
  s.line(124, 125, 142, 185, navy, 17);
  for (final x in [101.0, 142.0]) {
    s.line(x - 3, 188, x + 12, 188, coral, 9);
  }
  s.box(96, 75 + f * 3, 48, 60, s.accent, 15, sea);
  s.head(
    122,
    57 + 3 * f,
    cap: scene == Activity.build || scene == Activity.boxes,
    bun: scene.index.isOdd,
  );
  if (scene == Activity.cook) {
    s.box(104, 27, 36, 20, white);
    for (final x in [108.0, 122.0, 136.0]) {
      s.dot(x, 25, 12, white);
    }
  }
  s.arm(131, 86, 154, 102, x + 18, y, s.accent);
  props(s, scene, x, y);
  s.arm(106, 90, 129, 119 + lift * f * .4, x, y, s.accent);
}
