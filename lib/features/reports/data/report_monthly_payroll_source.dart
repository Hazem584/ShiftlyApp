import 'package:dio/dio.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/reports/data/report_monthly_payroll_fallback.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

Future<Map<String, EmployeeDashboardSummary>> fetchMonthlyReportPayroll(
  Dio? dio,
  String workspaceId,
  ReportRange range,
  List<ReportEmployee> employees,
  bool Function() isCurrent, {
  bool includePartial = false,
}) async {
  if (dio == null || employees.isEmpty || !isCurrent()) return const {};
  final full =
      range.start.day == 1 &&
      range.end == DateTime.utc(range.start.year, range.start.month + 1, 0);
  if (!full && !includePartial) return const {};
  try {
    final response = await dio.get<Object?>(
      full
          ? '/workspaces/$workspaceId/dashboard/payroll'
          : '/workspaces/$workspaceId/payroll/book/range',
      queryParameters: full
          ? {'date': range.startKey}
          : {'from': range.startKey, 'to': range.endKey},
    );
    final body = ApiModelParser.map(response.data);
    final rawEmployees = ApiModelParser.map(body['employees']);
    final result = <String, EmployeeDashboardSummary>{};
    for (final entry in rawEmployees.entries) {
      final data = ApiModelParser.map(entry.value);
      if (data['netPayMonth'] is! num) {
        throw const FormatException('Monthly payroll summary incomplete');
      }
      result[entry.key] = EmployeeDashboardSummary.fromJson({
        'pendingLeaveRequests': 0,
        'approvedLeaveRequests': 0,
        'unreadNotifications': 0,
        ...data,
      });
    }
    return result;
  } on DioException catch (error) {
    if (error.response?.statusCode == 404) {
      if (!full) return const {};
      return fetchPerEmployeeMonthlyPayroll(
        dio,
        workspaceId,
        range,
        employees,
        isCurrent,
      );
    }
    rethrow;
  }
}
