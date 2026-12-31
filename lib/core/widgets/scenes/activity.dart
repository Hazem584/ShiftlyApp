import 'dart:math';

enum Activity {
  run,
  cycle,
  laptop,
  boxes,
  coffee,
  clock,
  roster,
  analytics,
  meeting,
  approve,
  attendance,
  assign,
  sweep,
  paint,
  cook,
  build,
  garden,
  camera,
  papers,
}

const refreshScenes = [
  Activity.run,
  Activity.cycle,
  Activity.laptop,
  Activity.coffee,
  Activity.boxes,
  Activity.sweep,
  Activity.paint,
  Activity.cook,
  Activity.build,
  Activity.garden,
  Activity.camera,
  Activity.papers,
];

class SceneBag {
  SceneBag({Random? random}) : random = random ?? Random();
  final Random random;
  final _remaining = <Activity>[];
  Activity? _last;
  Activity take() {
    if (_remaining.isEmpty) {
      _remaining.addAll(refreshScenes.toList()..shuffle(random));
      if (_remaining.last == _last) {
        _remaining.insert(0, _remaining.removeLast());
      }
    }
    return _last = _remaining.removeLast();
  }
}

Activity chooseScene(bool manager, int hour, {String? last, Random? random}) {
  final start = manager ? 6 : 0;
  final choices = Activity.values.sublist(start, start + 6);
  final preferred = hour < 12
      ? [0, 1, 4]
      : hour < 18
      ? [2, 3, 5]
      : [1, 3, 5];
  final pool = [
    ...choices,
    for (final i in preferred) ...[choices[i], choices[i]],
  ]..removeWhere((v) => v.name == last);
  return pool[(random ?? Random()).nextInt(pool.length)];
}
