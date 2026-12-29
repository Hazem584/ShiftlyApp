import 'package:flutter/material.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/widgets/check_stroke.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class SuccessMark extends StatelessWidget {
  const SuccessMark({super.key, this.size = 68});

  final double size;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: motionDuration(context, 340),
    builder: (_, progress, _) => Transform.scale(
      scale: .8 + .2 * Curves.easeOutBack.transform(progress),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: EmployeeDesign.mint,
          shape: BoxShape.circle,
        ),
        child: CustomPaint(
          size: Size.square(size),
          painter: CheckStroke(
            const Interval(.18, 1, curve: Curves.easeOut).transform(progress),
            EmployeeDesign.hero,
          ),
        ),
      ),
    ),
  );
}
