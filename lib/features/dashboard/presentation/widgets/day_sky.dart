import 'package:flutter/material.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class DaySky extends StatelessWidget {
  const DaySky(this.instant, this.zone, {super.key});
  final DateTime instant;
  final String zone;
  @override
  Widget build(BuildContext context) {
    final hour = WorkspaceTime.inWorkspace(instant, zone).hour;
    final night = hour >= 19 || hour < 5;
    final dusk = hour >= 16 && !night;
    final color = night
        ? const Color(0xff9684ff)
        : dusk
        ? const Color(0xffed795a)
        : const Color(0xffefa925);
    return ExcludeSemantics(
      child: SizedBox(
        width: 84,
        height: 48,
        child: TweenAnimationBuilder<double>(
          duration: motionDuration(context, 1500),
          curve: Curves.easeOutCubic,
          tween: Tween(begin: 0, end: 1),
          builder: (_, t, _) => Stack(
            children: [
              Positioned(
                left: 18,
                top: 4,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: color.withValues(alpha: .12),
                ),
              ),
              Positioned(
                left: 24,
                top: night
                    ? 9
                    : dusk
                    ? 6 + 9 * t
                    : hour < 12
                    ? 17 - 11 * t
                    : 4,
                child: Icon(
                  night ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                  size: 28,
                  color: color,
                ),
              ),
              for (var i = 0; i < 2; i++)
                Positioned(
                  left: i == 0 ? 4 + 8 * t : 55 - 7 * t,
                  top: night ? (i == 0 ? 9 : 22) : 22 + i * 4.0,
                  child: Icon(
                    night ? Icons.auto_awesome : Icons.cloud_rounded,
                    size: night ? 12 + 4 * t : 24 - i * 4.0,
                    color: night
                        ? color
                        : Theme.of(context).colorScheme.outline,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
