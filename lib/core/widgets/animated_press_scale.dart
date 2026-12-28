import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/animated_press_scale_state.dart';

class AnimatedPressScale extends StatefulWidget {
  const AnimatedPressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.96,
  });

  final Widget child;
  final double pressedScale;

  @override
  State<AnimatedPressScale> createState() => AnimatedPressScaleState();
}
