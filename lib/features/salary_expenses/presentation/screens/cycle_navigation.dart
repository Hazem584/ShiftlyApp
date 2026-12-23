import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../cubit/salary_expenses_cubit.dart';

Widget cycleNavigation(BuildContext context, SalaryExpensesCubit c) {
  final s = c.state, p = s.cycle;
  final next = budgetPayday(c.today, c.payday!);
  Widget tab(String label, bool selected, VoidCallback action) => ChoiceChip(
    label: Text(context.tr(label)),
    selected: selected,
    onSelected: s.busy ? null : (_) => action(),
  );
  return Column(
    children: [
      Wrap(
        spacing: 6,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: [
          tab(
            'Current budget',
            !s.timeline && p?.start == c.current,
            () => c.select(c.current),
          ),
          tab(
            'Next salary',
            !s.timeline && p?.start == next,
            () => c.select(next),
          ),
          tab('Payment calendar', s.timeline, c.calendar),
        ],
      ),
      if (p != null && !s.timeline)
        Row(
          children: [
            IconButton(
              tooltip: context.tr('Previous month'),
              onPressed: s.busy || s.year == 2020 && s.month == 1
                  ? null
                  : () => c.changeMonth(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${isoDay(p.start)} – ${isoDay(p.next.subtract(const Duration(days: 1)))}',
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            IconButton(
              tooltip: context.tr('Next month'),
              onPressed: s.busy || s.year == 2100 && s.month == 12
                  ? null
                  : () => c.changeMonth(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
    ],
  );
}
