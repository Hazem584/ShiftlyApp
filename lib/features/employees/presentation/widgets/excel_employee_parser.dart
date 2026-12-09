import 'package:excel/excel.dart';
import 'package:shiftly/features/employees/domain/entities/bulk_invite_row.dart';

final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

List<BulkInviteRow> parseEmployeesExcelBytes(List<int> bytes) {
  final book = Excel.decodeBytes(bytes);
  if (book.tables.isEmpty) return const [];
  final sheet = book.tables.values.first;
  if (sheet.rows.isEmpty) return const [];

  var emailCol = 0;
  var titleCol = 1;
  var salaryCol = 2;
  var startRow = 0;

  final firstRow = sheet.rows.first;
  for (var i = 0; i < firstRow.length; i++) {
    final header = firstRow[i]?.value?.toString().trim().toLowerCase() ?? '';
    if (header.contains('email') || header.contains('بريد')) {
      emailCol = i;
      startRow = 1;
    } else if (header.contains('title') || header.contains('وظيفة') || header.contains('role')) {
      titleCol = i;
      startRow = 1;
    } else if (header.contains('salary') || header.contains('راتب')) {
      salaryCol = i;
      startRow = 1;
    }
  }

  final out = <BulkInviteRow>[];
  for (var r = startRow; r < sheet.rows.length; r++) {
    final row = sheet.rows[r];
    if (emailCol >= row.length) continue;
    final email = row[emailCol]?.value?.toString().trim() ?? '';
    if (!_emailRe.hasMatch(email)) continue;
    final title = titleCol < row.length ? row[titleCol]?.value?.toString().trim() : null;
    final salaryStr = salaryCol < row.length ? row[salaryCol]?.value?.toString().trim() : null;
    final salary = salaryStr == null ? null : double.tryParse(salaryStr);
    out.add(BulkInviteRow(email: email, jobTitle: title, baseSalary: salary));
  }
  return out;
}
