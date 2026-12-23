import 'package:shiftly/features/employees/data/workforce_entity_mapper.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

EmployeePage parseEmployeePage(Map<String, dynamic> body) {
  final pg = asJsonMap(body["pagination"]);
  final sm = body['summary'] is Map
      ? asJsonMap(body['summary'])
      : const <String, Object?>{};
  return EmployeePage(
    data: asJsonList(body['data'])
        .map((i) => parseEmployee(asJsonMap(i)))
        .toList(growable: false),
    page: readInt(pg, 'page'),
    limit: readInt(pg, 'limit'),
    total: readInt(pg, 'total'),
    totalPages: readInt(pg, 'totalPages'),
    summary: EmployeeTeamSummary(
      present: (sm['present'] as num?)?.toInt() ?? 0,
      late: (sm['late'] as num?)?.toInt() ?? 0,
      absent: (sm['absent'] as num?)?.toInt() ?? 0,
      onShift: (sm['onShift'] as num?)?.toInt() ?? 0,
    ),
  );
}
