import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';
import 'book_trend.dart';

List<Widget> bookOverview(BuildContext ctx, BookState s) {
  final theme = Theme.of(ctx), colors = theme.colorScheme;
  final unit = s.rows.first['month']['currency'];
  double sum(String k) =>
      s.rows.fold<double>(0, (v, r) => v + ((r['month'][k] ?? 0) as num));
  final total = sum('netPayMonth'), month = s.date.substring(0, 7);
  final paid = (s.trend[month] ?? 0) / 100;
  final reviews = s.rows.where((r) => (r['issues'] as List).isNotEmpty);
  final hours =
      s.rows
          .expand((r) => payRows(r['days']))
          .fold<int>(0, (v, d) => v + (d['minutes'] as int)) /
      60;
  final cost = s.rows.fold<double>(
    0,
    (v, r) => v + (r['basePayMonth'] as num) + (r['overtimePayMonth'] as num),
  );
  return [
    Material(
      color: colors.primaryContainer,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text('${ctx.tr("Net pay for month")} • $month'),
            Text(
              '${cash(total)} $unit',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text('${ctx.tr("Disbursed this month")}   ${cash(paid)} $unit'),
            Text('${s.rows.length} ${ctx.tr("Employees")}'),
          ],
        ),
      ),
    ),
    Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final pair in [
          ('Overtime hours', sum('overtimeMinutesMonth') / 60),
          ('Bonuses', sum('bonusesMonth')),
          ('Deductions', sum('deductionsMonth')),
          ('Period cost per hour', hours == 0 ? 0 : cost / hours),
        ])
          SizedBox(
            width: 155,
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ctx.tr(pair.$1)),
                    Text(cash(pair.$2), style: theme.textTheme.titleLarge),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
    trendChart(ctx, s.trend),
    Text(
      '${ctx.tr("Needs review")} (${reviews.length})',
      style: theme.textTheme.titleMedium,
    ),
    for (final r in reviews.take(8))
      ListTile(
        leading: Icon(Icons.info_outline, color: colors.tertiary),
        title: Text(r['name']),
        subtitle: Text((r['issues'] as List).map((v) => ctx.tr(v)).join(' • ')),
        onTap: () => DefaultTabController.of(ctx).animateTo(1),
      ),
  ];
}
