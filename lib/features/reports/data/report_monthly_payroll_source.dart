import 'package:dio/dio.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

Future<Map<String, EmployeeDashboardSummary>> fetchMonthlyReportPayroll(
  Dio? dio,
  String workspaceId,
  ReportRange range,
  List<ReportEmployee> employees,
  bool Function() isCurrent,
) async {
  if (dio == null ||
      range.start.day != 1 ||
      range.end != DateTime.utc(range.start.year, range.start.month + 1, 0)) {
    return const {};
  }
  final result = <String, EmployeeDashboardSummary>{};
  for (var i = 0; i < employees.length && isCurrent(); i += 4) {
    await Future.wait(
      employees.skip(i).take(4).map((employee) async {
        try {
          final response = await dio.get<Object?>(
            '/workspaces/$workspaceId/dashboard/employees/${employee.id}/payroll',
            queryParameters: {'date': range.startKey},
          );
          final data = ApiModelParser.map(response.data);
          if (data['netPayMonth'] is! num) {
            throw const FormatException('Monthly payroll summary incomplete');
          }
          result[employee.id] = EmployeeDashboardSummary.fromJson(data);
        } on DioException catch (error) {
          if (error.response?.statusCode != 404) rethrow;
        }
      }),
    );
  }
  return result;
}
