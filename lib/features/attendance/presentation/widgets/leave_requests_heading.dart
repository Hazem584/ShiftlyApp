import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/animated_fade_switch.dart';

class LeaveRequestsHeading extends StatelessWidget {
  const LeaveRequestsHeading({
    required this.count,
    required this.pending,
    super.key,
  });
  final int count, pending;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          context.tr('Employee requests'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      Flexible(
        child: AnimatedFadeSwitch(
          child: Text(
            [
              context.tr('{value1} loaded', {'value1': count.toString()}),
              context.tr('{count} pending', {'count': pending.toString()}),
            ].join(' · '),
            key: ValueKey((count, pending)),
            style: TextStyle(
              color: AppPalette.of(context).textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ),
    ],
  );
}
