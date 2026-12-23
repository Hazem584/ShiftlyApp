import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';

List<EmployeeDocument> parseEmployeeDocumentList(Object? rawData) =>
    asJsonList(asJsonMap(rawData)['data'])
        .map((e) => EmployeeDocument.fromJson(asJsonMap(e)))
        .toList(growable: false);
