import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_calendar_repository.dart';
import 'package:shiftly/features/employees/domain/team_directory.dart';
import 'package:shiftly/features/employees/presentation/cubit/team_month_cubit.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_list_employee_card.dart';

class Fixture implements AttendanceCalendarRepository, TeamTools {
  bool fail = false;
  @override
  Future<AttendanceCalendarMonth> loadMonth({
    required String workspaceId,
    required String timezone,
    required int year,
    required int month,
  }) async => AttendanceCalendarMonth(
    year: year,
    month: month,
    timezone: timezone,
    days: const {},
  );
  @override
  Future<TeamData> insights(String ws, String id, String month) async {
    if (fail) throw StateError('failed');
    return {'notes': [], 'tasks': 0, 'completed': 0};
  }

  @override
  Future<TeamData> addNote(String ws, String id, String body) async => {
    'body': body,
  };
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final e = Employee(
    id: 'a',
    fullName: '=Test',
    phone: '+123',
    email: null,
    jobTitle: 'Sales',
    location: null,
    shift: null,
    startDate: null,
    employmentStatus: EmploymentStatus.active,
    today: (
      start: DateTime.now().subtract(const Duration(hours: 1)),
      end: DateTime.now().add(const Duration(hours: 2)),
      paused: true,
      status: 'LATE',
    ),
  );
  test('view filters and exports safely', () {
    expect(teamView([e], 'Name', 'On break'), [e]);
    expect(teamView([e], 'Name', 'Inactive'), isEmpty);
    expect(teamCsv([e]), contains("'=Test"));
    expect(teamCsv([e]), contains("'+123"));
    expect(rateText(0, 0), '—');
  });
  test(
    'monthly stats recover on retry and private notes stay scoped',
    () async {
      final f = Fixture()..fail = true;
      final c = TeamMonthCubit(f, f, 'w', 'a', 'UTC', DateTime.utc(2026, 1));
      addTearDown(c.close);
      await c.load();
      expect(c.state.failed, true);
      f.fail = false;
      await c.load(-1);
      expect(c.state.month, DateTime.utc(2025, 12));
      expect(await c.save(''), false);
      expect(await c.save(' test '), true);
      expect(c.state.info!['notes'], [
        {'body': 'test'},
      ]);
    },
  );
  for (final width in [360.0, 768.0, 1280.0]) {
    testWidgets('active team card at $width', (t) async {
      t.view.physicalSize = Size(width, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(children: [EmployeeListEmployeeCard(employee: e)]),
          ),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      expect(find.text('On break'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
