import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/animated_press_scale.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class AnimatedPressScaleState extends State<AnimatedPressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _setPressed(true),
    onPointerUp: (_) => _setPressed(false),
    onPointerCancel: (_) => _setPressed(false),
    child: AnimatedScale(
      scale: _pressed ? widget.pressedScale : 1.0,
      duration: motionDuration(context, 120),
      curve: Curves.easeOutCubic,
      child: widget.child,
    ),
  );
}
