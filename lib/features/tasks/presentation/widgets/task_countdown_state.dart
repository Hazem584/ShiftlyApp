import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'task_countdown.dart';
import 'task_countdown_format.dart';

class TaskCountdownState extends State<TaskCountdown> {
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _schedule(TaskCountdownData data) {
    _ticker?.cancel();
    if (widget.task.completed ||
        !TickerMode.valuesOf(context).enabled ||
        data.seconds == 0) {
      return;
    }
    final interval = widget.compact ? (data.seconds - 1) % 60 + 1 : 1;
    _ticker = Timer(Duration(seconds: interval), () {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = computeTaskCountdown(
      widget.task,
      widget.now?.call() ?? DateTime.now(),
    );
    _schedule(data);
    if (widget.compact) return buildCompactTaskCountdown(context, data);
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: .45),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(data.label),
            style: Theme.of(context).textTheme.labelMedium,
          ),
          if (!widget.task.completed && (data.waiting || data.running))
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (data.days > 0)
                  Text(context.tr('{days} days', {'days': '${data.days}'})),
                Text(
                  data.time,
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: [const FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
