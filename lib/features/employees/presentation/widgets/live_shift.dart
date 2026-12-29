import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

import '../../domain/team_month.dart';

class LiveShift extends StatelessWidget {
  const LiveShift(this.employee, {super.key});
  final Employee employee;
  @override
  Widget build(BuildContext context) {
    final start = employee.today?.start, end = employee.today?.end;
    if (start == null) return const SizedBox.shrink();
    return StreamBuilder<int>(
      stream: Stream.periodic(const Duration(minutes: 1), (v) => v),
      builder: (ctx, _) {
        final now = DateTime.now();
        final elapsed = now.difference(start).inMinutes.clamp(0, 999999);
        final remaining = end?.difference(now).inMinutes;
        final total = end?.difference(start).inMinutes ?? 0;
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (total > 0)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: (elapsed / total).clamp(0, 1)),
                  duration: motionDuration(ctx, 280),
                  builder: (_, v, _) => LinearProgressIndicator(
                    value: v,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                [
                  ctx.tr('Elapsed {time}', {'time': durationText(elapsed)}),
                  if (remaining != null && remaining > 0)
                    ctx.tr('Left {time}', {'time': durationText(remaining)}),
                ].join(' · '),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}
