import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shiftly/features/payroll/data/payslip_pdf_builder.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

const _payslipLabelKeys = <String>[
  'Monthly payslip',
  'Employee',
  'Job title',
  'Monthly salary',
  'Not set',
  'Payroll workdays per month',
  'Daily rate',
  'Overtime hourly rate',
  'Worked hours',
  'Extra shift hours',
  'Absent days',
  'Late minutes',
  'Earnings',
  'Base pay',
  'Overtime pay',
  'Bonuses',
  'Deductions',
  'Absence deduction',
  'Lateness deduction',
  'Penalties',
  'Salary advances',
  'Net payable',
];

class PdfPayslipExporter implements PayslipExporter {
  @override
  Future<ReportExportFile> createPayslip(
    PayslipInput input, {
    required ReportLabels strings,
  }) async {
    final labels = {for (final k in _payslipLabelKeys) k: strings.text(k)};
    final font = await rootBundle.load('assets/fonts/Cairo-Variable.ttf');
    final fontBytes = font.buffer.asUint8List(
      font.offsetInBytes,
      font.lengthInBytes,
    );
    return compute(
      buildPayslipPdf,
      PayslipPdfRequest(
        input: input,
        labels: labels,
        isArabic: strings.isArabic,
        fontBytes: fontBytes,
      ),
      debugLabel: 'shiftly.payslip.export',
    );
  }
}
