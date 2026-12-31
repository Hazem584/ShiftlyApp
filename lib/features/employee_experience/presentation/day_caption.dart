import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Widget dayCaption(
  BuildContext context,
  DateTime date,
  String locale,
  bool isToday,
  bool active,
) {
  final colors = Theme.of(context).colorScheme;
  final day = date.day;
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        DateFormat.E(locale).format(date),
        maxLines: 1,
        overflow: TextOverflow.clip,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: isToday ? colors.primary : colors.onSurfaceVariant,
          fontSize: 10,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        '$day',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: isToday ? colors.primary : colors.onSurface,
        ),
      ),
      const SizedBox(height: 4),
      Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? colors.primary : Colors.transparent,
        ),
      ),
    ],
  );
}
