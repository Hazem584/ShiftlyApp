import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

class EmployeePunctualityStreakPill extends StatelessWidget {
  const EmployeePunctualityStreakPill({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            size: 14,
            color: Color(0xFFF59E0B),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              context.tr('{count} on-time streak', {'count': '$count'}),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: const Color(0xFFF59E0B),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

String punctualityAward(int count) => count >= 20
    ? '20 on-time arrivals'
    : count >= 10
    ? '10 on-time arrivals'
    : '5 on-time arrivals';
