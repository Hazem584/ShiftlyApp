import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/budget_math.dart';
import '../domain/salary_expense_category.dart';
import 'budget_preferences.dart';
import 'cubit/salary_expenses_state.dart';

final _plugin = FlutterLocalNotificationsPlugin();
const _details = NotificationDetails(
  android: AndroidNotificationDetails(
    'shiftly_budget',
    'Budget reminders',
    icon: 'ic_notification',
    visibility: NotificationVisibility.private,
  ),
  iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
);
Future<void> _queue = Future.value();
Future<void> clearBudgetAlerts([BudgetPreferences? settings]) => _queue = _queue
    .then((_) async {
      for (final r in await _plugin.pendingNotificationRequests()) {
        if (r.payload?.startsWith('budget:') == true &&
            (settings == null || r.payload == 'budget:${settings.alarmBase}')) {
          await _plugin.cancel(id: r.id);
        }
      }
      if (settings == null || !settings.notify) {
        await _plugin.cancel(id: 1610000000);
      }
    })
    .catchError((Object _) {});

Future<void> syncBudgetAlerts(BudgetPreferences p, SalaryExpensesState s, AppLocalizations l) {
  if (!p.mobile) return Future.value();
  clearBudgetAlerts(p);
  return _queue = _queue
      .then((_) async {
        if (!p.notify || !s.ready) return;
        final now = p.now;
        final dates = <String>{};
        for (final raw in (s.info.data['upcoming'] as List? ?? [])) {
          final due = DateTime.parse(raw as String);
          final day = tz.TZDateTime(
            WorkspaceTime.location(p.zone),
            due.year,
            due.month,
            due.day - 2,
            10,
          );
          final at = day.isAfter(now)
              ? day
              : tz.TZDateTime(WorkspaceTime.location(p.zone), due.year, due.month, due.day, 9);
          if (!at.isAfter(now) || !dates.add(isoDay(at))) continue;
          await _plugin.zonedSchedule(
            id: p.alarmBase + dates.length,
            title: l.text('My budget'),
            body: l.text('Upcoming payment. Review your commitments.'),
            scheduledDate: at,
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: 'budget:${p.alarmBase}',
          );
          if (dates.length >= 20) break;
        }
        if (now.year != s.year || now.month != s.month) return;
        final key = '${p.key}.alert.${s.year}.${s.month}';
        final unpaid = s.items.where((e) => !e.isPaid).length;
        final saved = s.sum(
          s.items.where((e) => e.isPaid && e.category == SalaryExpenseCategory.savings),
        );
        final text = s.netPayable > 0 && s.spentRatio >= .8
            ? 'You allocated at least 80% of your income'
            : unpaid >= 3
            ? 'You have several unpaid commitments'
            : saved > (s.info.data['previousSaved'] ?? 0)
            ? 'Your savings exceeded last month'
            : null;
        if (text != null && p.prefs?.getString(key) != text) {
          await _plugin.show(
            id: 1610000000,
            title: l.text('My budget'),
            body: l.text(text),
            notificationDetails: _details,
            payload: 'budget:${p.alarmBase}',
          );
          await p.prefs?.setString(key, text);
        }
      })
      .catchError((Object _) {});
}
