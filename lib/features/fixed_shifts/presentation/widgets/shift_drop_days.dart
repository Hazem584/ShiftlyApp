import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';

class ShiftDropDays extends StatelessWidget {
  const ShiftDropDays({
    required this.template,
    required this.onDayToggled,
    required this.days,
    required this.busy,
    super.key,
  });
  final String? template;
  final void Function(int, bool) onDayToggled;
  final Set<int> days;
  final bool busy;
  static const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final token = Object();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!busy && template != null)
          Draggable<Object>(
            data: token,
            maxSimultaneousDrags: 1,
            feedback: Material(
              color: Colors.transparent,
              child: Chip(
                label: Text(context.tr('Shift')),
                avatar: const Icon(Icons.schedule),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.drag_indicator, color: colors.primary),
                  Expanded(
                    child: Text(
                      context.tr('Drag {shift} onto a day or tap the days', {
                        'shift': template!,
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var day = 0; day < 7; day++)
              DragTarget<Object>(
                onWillAcceptWithDetails: (d) =>
                    !busy && identical(d.data, token) && !days.contains(day),
                onAcceptWithDetails: (_) {
                  hapticSelection();
                  onDayToggled(day, true);
                },
                builder: (_, candidate, _) => FilterChip(
                  key: Key('weekday-$day'),
                  label: Text(context.tr(labels[day])),
                  backgroundColor: candidate.isEmpty
                      ? null
                      : colors.primaryContainer,
                  selected: days.contains(day),
                  onSelected: busy ? null : (sel) => onDayToggled(day, sel),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
