import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/employees/presentation/widgets/excel_employee_parser.dart';

void main() {
  test(
    'parseEmployeesExcelBytes extracts valid email, job title, and salary',
    () {
      final book = Excel.createExcel();
      final sheet = book[book.getDefaultSheet()!];
      sheet.appendRow([
        TextCellValue('Email'),
        TextCellValue('Job title'),
        TextCellValue('Salary'),
      ]);
      sheet.appendRow([
        TextCellValue('adel@example.com'),
        TextCellValue('Cashier'),
        IntCellValue(5000),
      ]);
      sheet.appendRow([TextCellValue('invalid-row'), TextCellValue('Nope')]);
      sheet.appendRow([
        TextCellValue('sara@example.com'),
        TextCellValue('Supervisor'),
      ]);

      final bytes = book.encode()!;
      final parsed = parseEmployeesExcelBytes(bytes);
      expect(parsed.length, 2);
      expect(parsed[0].email, 'adel@example.com');
      expect(parsed[0].jobTitle, 'Cashier');
      expect(parsed[0].baseSalary, 5000);
      expect(parsed[1].email, 'sara@example.com');
    },
  );

  test('parseEmployeesExcelBytes rejects oversized compressed payload', () {
    final oversized = Uint8List(maxEmployeeImportBytes + 1);
    expect(() => parseEmployeesExcelBytes(oversized), throwsFormatException);
  });

  test(
    'parseEmployeesExcelBytes rejects ZIP-bomb entries exceeding budget',
    () {
      final archive = Archive();
      final bombBytes = Uint8List(4 * 1024 * 1024 + 1024);
      archive.addFile(
        ArchiveFile('xl/sharedStrings.xml', bombBytes.length, bombBytes),
      );
      final zipped = ZipEncoder().encode(archive)!;
      expect(zipped.length, lessThan(maxEmployeeImportBytes));
      expect(() => parseEmployeesExcelBytes(zipped), throwsFormatException);
    },
  );
}
