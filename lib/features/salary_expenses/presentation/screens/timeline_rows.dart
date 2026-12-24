import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../../domain/pay_cycle.dart';
import '../cubit/salary_expenses_cubit.dart';
import 'calendar_data.dart';

List<Widget> timelineRows(
  BuildContext ctx,
  SalaryExpensesCubit c,
  CalendarData data,
  int days,
) {
  final now = c.today,
      end = now.add(Duration(days: days)),
      pay = data.next.cycle!.start;
  final money = c.state.money;
  final events = <({DateTime date, String title, int change, bool salary})>[];
  for (final e in data.items) {
    final date = civil((e.dueOn ?? e.spentOn)!);
    if (!date.isBefore(now) && date.isBefore(end)) {
      events.add((
        date: date,
        title: e.title,
        change: -cents(e.amount),
        salary: false,
      ));
    }
  }
  if (pay.isBefore(end) && data.next.cycle!.received == null) {
    events.add((
      date: pay,
      title: ctx.tr('Estimated salary'),
      change: cents(data.next.netPayable),
      salary: true,
    ));
  }
  for (final row in data.forecast) {
    final date = DateTime.parse('${row["date"]}T00:00:00Z');
    if (date.isAfter(pay) && date.isBefore(end) && row['amount'] > 0) {
      events.add((
        date: date,
        title: ctx.tr("Estimated salary"),
        change: cents(row["amount"]),
        salary: true,
      ));
    }
  }
  events.sort(
    (a, b) => a.date.compareTo(b.date) != 0
        ? a.date.compareTo(b.date)
        : b.change.compareTo(a.change),
  );
  final subs = data.current.items.where((e) => e.frequency == 'monthly');
  final monthly = data.current.sum(subs);
  var balance =
      cents(data.current.cash) + cents(data.next.cycle!.received ?? 0);
  final rows = <Widget>[
    ListTile(
      title: Text(ctx.tr('Monthly subscriptions • annualized')),
      subtitle: Text('${money(monthly)} • ${money(monthly * 12)}'),
    ),
    Text(
      ctx.tr(
        c.span != null ? 'Automatic pay schedule' : 'Forecast uses recorded cash, listed payments and only the next salary.',
      ),
    ),
    if (events.isEmpty) Text(ctx.tr('No payments in this period')),
  ];
  for (final e in events) {
    balance += e.change;
    rows.add(
      Card(
        child: ListTile(
          leading: Icon(
            e.salary ? Icons.payments_outlined : Icons.event_outlined,
          ),
          title: Text(e.title),
          subtitle: Text(
            '${isoDay(e.date)} • ${money(e.change / 100)}\n${ctx.tr("Projected balance")} ${money(balance / 100)}',
          ),
        ),
      ),
    );
    if (balance < 0 && e.date.isBefore(pay) && !c.state.hidden) {
      rows.add(
        Text(
          ctx.tr('Insufficient recorded funds before payday'),
          style: TextStyle(color: Theme.of(ctx).colorScheme.error),
        ),
      );
    }
  }
  return rows;
}
