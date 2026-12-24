import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../cubit/salary_expenses_cubit.dart';
import 'calendar_data.dart';
import 'cycle_navigation.dart';
import 'timeline.dart';
import 'timeline_rows.dart';

class TimelineState extends State<Timeline> {
  int days = 30;
  late final c = widget.c;
  late var data = load();
  Future<CalendarData> load() async {
    final now = c.today;
    final next = c.move(c.current, 1);
    Future<SalaryExpensesState> read(DateTime d) =>
        c.state.cycle?.start == d ? Future.value(c.state) : c.snapshot(d);
    final (a, b, page, forecast) = await (
      read(c.current),
      read(next),
      c.cycles.cycle(c.workspaceId, c.current, c.payday!, from: now),
      c.schedule?.payments(now) ?? Future.value(<Map<String, dynamic>>[]),
    ).wait;
    return (current: a, next: b, items: page.items, forecast: forecast);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: data,
    builder: (context, result) {
      final rows =
          result.connectionState == ConnectionState.done && result.hasData
          ? timelineRows(context, c, result.data!, days)
          : <Widget>[];
      return ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: 1 + rows.length,
        itemBuilder: (context, i) {
          if (i > 0) return rows[i - 1];
          return Column(
            children: [
              cycleNavigation(context, c),
              const Divider(),
              Wrap(
                spacing: 6,
                children: [
                  for (final n in [7, 30, 90])
                    ChoiceChip(
                      label: Text('$n ${context.tr("calendar days")}'),
                      selected: days == n,
                      onSelected: (_) => setState(() => days = n),
                    ),
                ],
              ),
              if (result.hasError)
                TextButton(
                  onPressed: () => setState(() => data = load()),
                  child: Text(context.tr('Retry')),
                )
              else if (result.connectionState != ConnectionState.done)
                const LinearProgressIndicator(),
            ],
          );
        },
      );
    },
  );
}
