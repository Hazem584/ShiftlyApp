import 'dart:math' as math;

import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/reports/data/report_page_batch.dart';
import 'package:shiftly/features/reports/data/report_page_validator.dart';

Future<List<AttendanceRecordApi>> fetchAllReportAttendance(
  AttendanceRepository attendance,
  String workspaceId,
  ({DateTime from, DateTime to}) bounds,
  bool Function() isCurrent,
) async {
  Future<AttendancePage> loadPage(int page) =>
      attendance.listWorkspaceAttendance(
        workspaceId,
        AttendanceQuery(
          page: page,
          limit: ReportPageValidator.limit,
          from: bounds.from,
          to: bounds.to,
        ),
      );
  ReportPageValidator.checkCurrent(isCurrent);
  final first = await loadPage(1);
  ReportPageValidator.checkCurrent(isCurrent);
  final fp = first.pagination;
  ReportPageValidator.checkPage(
    1,
    fp.page,
    fp.limit,
    fp.total,
    fp.totalPages,
    first.data.length,
    null,
  );
  final pages = [
    first,
    ...await fetchRemainingPages(
      math.min(fp.totalPages, ReportPageValidator.maxPages),
      loadPage,
      isCurrent,
    ),
  ];
  final records = <AttendanceRecordApi>[];
  final ids = <String>{};
  for (var i = 0; i < pages.length; i++) {
    final res = pages[i];
    final p = res.pagination;
    if (i > 0) {
      ReportPageValidator.checkPage(
        i + 1,
        p.page,
        p.limit,
        p.total,
        p.totalPages,
        res.data.length,
        fp.total,
      );
    }
    for (final r in res.data) {
      if (!ids.add(r.id) ||
          r.workspaceId != workspaceId ||
          r.employee.membershipId != r.employeeMembershipId ||
          r.clockInAt.isBefore(bounds.from) ||
          r.clockInAt.isAfter(bounds.to)) {
        throw ReportPageValidator.changed();
      }
      records.add(r);
    }
  }
  if (records.length != fp.total) throw ReportPageValidator.changed();
  return records;
}
