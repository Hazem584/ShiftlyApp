import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/app_shimmer.dart';

/// Layout-matched shimmer placeholder for the monthly attendance calendar.
class CalendarSkeleton extends StatelessWidget {
  const CalendarSkeleton({super.key});

  Widget _box(double h, {double? w, double r = 10}) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(r),
    ),
  );

  @override
  Widget build(BuildContext context) => AppShimmer(
    label: 'Loading calendar',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _box(34, w: 34, r: 10),
            Flexible(child: _box(20, w: 140, r: 6)),
            _box(34, w: 34, r: 10),
          ],
        ),
        const SizedBox(height: 16),
        for (var row = 0; row < 5; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (var col = 0; col < 7; col++) ...[
                  Expanded(child: _box(48, r: 10)),
                  if (col < 6) const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        const SizedBox(height: 16),
        _box(84, r: 16),
      ],
    ),
  );
}
