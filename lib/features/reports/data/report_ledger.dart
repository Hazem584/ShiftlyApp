import 'package:dio/dio.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

typedef ReportLedger = ({
  WorkspacePayrollPolicy policy,
  Map<String, ({double advances, double bonuses, double penalties})> totals,
});

Future<ReportLedger> fetchReportLedger(
  Dio dio,
  String workspaceId,
  ReportRange range,
) async {
  final response = await dio.get<Object?>(
    '/workspaces/$workspaceId/payroll/report-totals',
    queryParameters: {'from': range.startKey, 'to': range.endKey},
  );
  final body = ApiModelParser.map(response.data);
  if (body['workspaceId'] != workspaceId ||
      body['from'] != range.startKey ||
      body['to'] != range.endKey) {
    throw const FormatException('Invalid ledger scope');
  }
  final employees = ApiModelParser.map(body['employees']);
  return (
    policy: WorkspacePayrollPolicy.fromJson(ApiModelParser.map(body['policy'])),
    totals: employees.map((id, raw) {
      final row = ApiModelParser.map(raw);
      return MapEntry(id, (
        advances: (row['advances'] as num).toDouble(),
        bonuses: (row['bonuses'] as num).toDouble(),
        penalties: (row['penalties'] as num).toDouble(),
      ));
    }),
  );
}

Future<ReportLedger?> loadReportLedger(
  PayrollRepository? repository,
  Dio? client,
  String workspaceId,
  ReportRange range,
) async {
  if (client != null) return fetchReportLedger(client, workspaceId, range);
  if (repository == null) return null;
  final bundle = await repository.listEntries(
    workspaceId,
    from: range.startKey,
    to: range.endKey,
  );
  return (policy: bundle.policy, totals: bundle.totalsByEmployee());
}
