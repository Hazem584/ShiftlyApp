import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:shiftly/features/employees/domain/entities/bulk_invite_row.dart';

const maxEmployeeImportBytes = 5 * 1024 * 1024;
final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

List<BulkInviteRow> parseEmployeesExcelBytes(List<int> bytes) {
  final data = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  if (data.isEmpty || data.length > maxEmployeeImportBytes) {
    throw const FormatException('Workbook exceeds import size limit');
  }
  final directory = ZipDirectory.read(InputStream(data));
  final expanded = directory.fileHeaders.fold<int>(
    0,
    (sum, entry) => sum + (entry.uncompressedSize ?? 0),
  );
  if (directory.fileHeaders.length > 500 ||
      expanded > 8 * 1024 * 1024 ||
      directory.fileHeaders.any(
        (entry) => (entry.uncompressedSize ?? 0) > 4 * 1024 * 1024,
      )) {
    throw const FormatException('Workbook exceeds import budget');
  }
  final book = Excel.decodeBytes(data);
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
    } else if (header.contains('title') ||
        header.contains('وظيفة') ||
        header.contains('role')) {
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
    final title = titleCol < row.length
        ? row[titleCol]?.value?.toString().trim()
        : null;
    final salaryStr = salaryCol < row.length
        ? row[salaryCol]?.value?.toString().trim()
        : null;
    final salary = salaryStr == null ? null : double.tryParse(salaryStr);
    out.add(BulkInviteRow(email: email, jobTitle: title, baseSalary: salary));
  }
  return out;
}
