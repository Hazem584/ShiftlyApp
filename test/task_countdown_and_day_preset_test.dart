import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/tasks/domain/personal_task.dart';
import 'package:shiftly/features/tasks/presentation/widgets/task_additional_times.dart';
import 'package:shiftly/features/tasks/presentation/widgets/task_card.dart';
import 'package:shiftly/features/tasks/presentation/widgets/task_countdown.dart';

Widget _app(String language, Widget child) => MaterialApp(
  locale: Locale(language),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: child),
);

PersonalTask _task({required DateTime dueAt, int? durationMinutes}) =>
    PersonalTask(
      id: 't1',
      ownerId: 'u1',
      workspaceId: 'w1',
      title: 'Review report',
      description: '',
      dueAt: dueAt,
      revision: 1,
      completed: false,
      durationMinutes: durationMinutes,
    );

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets(
      'compact countdown formats >=24h as days/hours/minutes in $language',
      (tester) async {
        final now = DateTime.utc(2026, 12, 22, 10, 0);
        final futureTask = _task(
          dueAt: now.add(const Duration(days: 2, hours: 3, minutes: 15)),
        );
        await tester.pumpWidget(
          _app(
            language,
            TaskCountdown(task: futureTask, now: () => now, compact: true),
          ),
        );
        expect(
          find.text(language == 'ar' ? 'بعد 2 يوم 3 س 15 د' : 'In 2d 3h 15m'),
          findsOneWidget,
        );

        final runningTask = _task(
          dueAt: now.subtract(const Duration(minutes: 5)),
          durationMinutes: 1510,
        );
        await tester.pumpWidget(
          _app(
            language,
            TaskCountdown(task: runningTask, now: () => now, compact: true),
          ),
        );
        expect(
          find.text(language == 'ar' ? 'باقي 1 يوم 1 س 5 د' : '1d 1h 5m left'),
          findsOneWidget,
        );

        final shortTask = _task(
          dueAt: now.add(const Duration(hours: 5, minutes: 20)),
        );
        await tester.pumpWidget(
          _app(
            language,
            TaskCountdown(task: shortTask, now: () => now, compact: true),
          ),
        );
        expect(
          find.text(language == 'ar' ? 'بعد 5 س 20 د' : 'In 5h 20m'),
          findsOneWidget,
        );

        final minsTask = _task(dueAt: now.add(const Duration(minutes: 15)));
        await tester.pumpWidget(
          _app(
            language,
            TaskCountdown(task: minsTask, now: () => now, compact: true),
          ),
        );
        expect(
          find.text(language == 'ar' ? 'بعد 15 دقيقة' : 'In 15 min'),
          findsOneWidget,
        );
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('TaskCard formats multi-day duration in $language', (
      tester,
    ) async {
      final task = _task(
        dueAt: DateTime.now().add(const Duration(days: 3)),
        durationMinutes: 1500,
      );
      await tester.pumpWidget(
        _app(
          language,
          TaskCard(
            task: task,
            busy: false,
            onOpen: () {},
            onToggle: () {},
            onDelete: () {},
          ),
        ),
      );
      expect(
        find.textContaining(language == 'ar' ? '1 يوم 1 س 0 د' : '1d 1h 0m'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'TaskAdditionalTimes adds +1 day and +1 week presets in $language',
      (tester) async {
        final base = DateTime.now().add(const Duration(days: 2));
        final primary = DateTime(base.year, base.month, base.day, 9, 30);
        List<DateTime> dates = const [];
        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) => _app(
              language,
              TaskAdditionalTimes(
                primary: primary,
                dates: dates,
                enabled: true,
                onChanged: (next) => setState(() => dates = next),
              ),
            ),
          ),
        );
        expect(
          find.text(language == 'ar' ? 'إضافة بعد يوم' : 'Add next day'),
          findsOneWidget,
        );
        expect(
          find.text(language == 'ar' ? 'إضافة الأسبوع الجاي' : 'Add next week'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('add-task-day')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('add-task-day')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('add-task-week')));
        await tester.pumpAndSettle();

        expect(dates, [
          DateTime(primary.year, primary.month, primary.day + 1, 9, 30),
          DateTime(primary.year, primary.month, primary.day + 2, 9, 30),
          DateTime(primary.year, primary.month, primary.day + 9, 9, 30),
        ]);
      },
    );
  }
}
