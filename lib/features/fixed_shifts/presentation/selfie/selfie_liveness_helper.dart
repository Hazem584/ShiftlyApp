import 'dart:math';
import 'dart:typed_data';

const livenessPrompts = <String>[
  'Blink twice slowly',
  'Turn your head slightly',
  'Smile briefly',
];

String pickLivenessPrompt([Random? random]) {
  final source = random ?? Random();
  return livenessPrompts[source.nextInt(livenessPrompts.length)];
}

bool verifyLivenessFrames(Uint8List first, Uint8List second) {
  if (first.isEmpty || second.isEmpty) return false;
  if (first.length == second.length) {
    final step = max(1, first.length ~/ 256);
    var diffs = 0;
    var samples = 0;
    for (var i = 0; i < first.length; i += step) {
      samples++;
      if ((first[i] - second[i]).abs() > 2) diffs++;
    }
    return samples > 0 && (diffs / samples) >= 0.08;
  }
  return true;
}
