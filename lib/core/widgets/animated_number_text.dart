import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class AnimatedNumberText extends StatelessWidget {
  const AnimatedNumberText({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.textAlign,
  });

  final double value;
  final String Function(double) format;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: value),
    duration: motionDuration(context, 360),
    curve: Curves.easeOutCubic,
    builder: (_, v, _) => Text(format(v), style: style, textAlign: textAlign),
  );
}
