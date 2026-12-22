import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/attendance/data/api_attendance_calendar_repository.dart';
import 'package:shiftly/features/attendance/domain/entities/shift_models.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/attendance/domain/repositories/leave_request_repository.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';
import 'package:shiftly/features/reports/data/report_attendance_window.dart';
import 'package:shiftly/features/reports/data/report_payroll_days.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

class _Data implements AttendanceRepository, LeaveRequestRepository {
  final queries = <AttendanceQuery>[];
  @override
  Future<AttendancePage> listWorkspaceAttendance(
    String workspaceId,
    AttendanceQuery query,
  ) async {
    queries.add(query);
    final times = [
      DateTime.utc(2026, 4, 30, 23),
      DateTime.utc(2026, 5, 1),
      DateTime.utc(2026, 6, 1),
    ];
    final records = [
      for (final time in times)
        if (!time.isBefore(query.from!) && !time.isAfter(query.to!))
          AttendanceRecordApi(
            id: time.toIso8601String(),
            workspaceId: workspaceId,
            shiftId: 's',
            employeeMembershipId: 'm',
            clockInAt: time,
            reviewStatus: AttendanceReviewStatus.approved,
            minutesLate: 0,
            createdAt: time,
            updatedAt: time,
            employee: const ShiftEmployeeSummary(
              membershipId: 'm',
              profileId: 'p',
              role: WorkspaceRole.employee,
              membershipStatus: MembershipStatus.active,
            ),
          ),
    ];
    return AttendancePage(
      data: records,
      pagination: ApiPagination(
        page: 1,
        total: records.length,
        limit: 100,
        totalPages: 1,
      ),
    );
  }

  @override
  Future<LeaveRequestPage> listWorkspace(
    String workspaceId,
    LeaveRequestQuery query,
  ) async => LeaveRequestPage(
    data: const [],
    pagination: ApiPagination(page: 1, total: 0, limit: 100, totalPages: 0),
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'a full month shares one fetch but excludes adjacent days from report',
    () async {
      final repo = _Data();
      final calendar = ApiAttendanceCalendarRepository(repo, repo, dio: null);
      final range = ReportRange(
        DateTime.utc(2026, 5),
        DateTime.utc(2026, 5, 31),
      );
      final window = await loadAttendanceWindow(
        repo,
        calendar,
        'w',
        'Etc/UTC',
        range,
        () => true,
      );
      expect(window.shared, hasLength(3));
      expect(window.records.single.clockInAt, DateTime.utc(2026, 5));
      await fetchReportPayrollDays(
        calendar,
        'w',
        'Etc/UTC',
        range,
        () => true,
        window.shared,
      );
      expect(repo.queries, hasLength(1));
    },
  );
}
