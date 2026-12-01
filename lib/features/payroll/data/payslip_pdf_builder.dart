import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shiftly/features/payroll/domain/payslip_input.dart';
import 'package:shiftly/features/reports/data/attendance_pdf_widgets.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

class PayslipPdfRequest {
  const PayslipPdfRequest({
    required this.input,
    required this.labels,
    required this.isArabic,
    required this.fontBytes,
  });

  final PayslipInput input;
  final Map<String, String> labels;
  final bool isArabic;
  final Uint8List fontBytes;
}

Future<ReportExportFile> buildPayslipPdf(PayslipPdfRequest req) async {
  String tr(String key) => req.labels[key] ?? key;
  final p = req.input;
  final rtl = req.isArabic;
  final dir = rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr;
  final font = pw.Font.ttf(ByteData.sublistView(req.fontBytes));
  final doc = pw.Document();
  String money(double v) => '${v.toStringAsFixed(2)} ${p.currency}';
  String hrs(int m) => '${(m / 60).toStringAsFixed(2)} h';

  pw.Widget lineItem(String label, String value, {bool bold = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 4),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              label,
              textDirection: pdfTextDirection(label),
              style: pw.TextStyle(font: font, fontSize: 10),
            ),
            pw.Text(
              value,
              textDirection: pdfTextDirection(value),
              style: pw.TextStyle(font: font, fontSize: bold ? 11 : 10),
            ),
          ],
        ),
      );

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      theme: pw.ThemeData.withFont(base: font, bold: font),
      textDirection: dir,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColors.indigo50,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  tr('Monthly payslip'),
                  style: pw.TextStyle(font: font, fontSize: 18),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  '${p.workspaceName}  •  ${p.periodLabel}',
                  textDirection: pdfTextDirection(p.workspaceName),
                  style: pw.TextStyle(font: font, fontSize: 11),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          lineItem(tr('Employee'), p.employeeName, bold: true),
          if (p.jobTitle != null && p.jobTitle!.trim().isNotEmpty)
            lineItem(tr('Job title'), p.jobTitle!),
          lineItem(
            tr('Monthly salary'),
            p.monthlySalary != null ? money(p.monthlySalary!) : tr('Not set'),
          ),
          lineItem(tr('Payroll workdays per month'), '${p.payrollWorkDays}'),
          lineItem(tr('Daily rate'), money(p.dailyRate)),
          lineItem(tr('Overtime hourly rate'), money(p.hourlyRate)),
          pw.Divider(height: 20, color: PdfColors.grey300),
          lineItem(tr('Worked hours'), hrs(p.workedMinutes)),
          lineItem(tr('Extra shift hours'), hrs(p.overtimeMinutes)),
          lineItem(tr('Absent days'), '${p.absentDays}'),
          lineItem(tr('Late minutes'), '${p.lateMinutes} min (${p.lateCount})'),
          pw.Divider(height: 20, color: PdfColors.grey300),
          pw.Text(
            tr('Earnings'),
            style: pw.TextStyle(font: font, fontSize: 12),
          ),
          pw.SizedBox(height: 4),
          lineItem(tr('Base pay'), '+ ${money(p.basePay)}'),
          lineItem(tr('Overtime pay'), '+ ${money(p.overtimePay)}'),
          lineItem(tr('Bonuses'), '+ ${money(p.bonuses)}'),
          pw.SizedBox(height: 10),
          pw.Text(
            tr('Deductions'),
            style: pw.TextStyle(font: font, fontSize: 12),
          ),
          pw.SizedBox(height: 4),
          lineItem(tr('Absence deduction'), '- ${money(p.absenceDeduction)}'),
          lineItem(tr('Lateness deduction'), '- ${money(p.lateDeduction)}'),
          lineItem(tr('Penalties'), '- ${money(p.penalties)}'),
          lineItem(tr('Salary advances'), '- ${money(p.advances)}'),
          pw.Divider(height: 24, color: PdfColors.grey400),
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey200,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  tr('Net payable'),
                  style: pw.TextStyle(font: font, fontSize: 14),
                ),
                pw.Text(
                  money(p.netPay),
                  textDirection: pw.TextDirection.ltr,
                  style: pw.TextStyle(font: font, fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  final safePeriod = p.periodLabel.replaceAll(RegExp(r'[^0-9A-Za-z_-]'), '_');
  return ReportExportFile(
    await doc.save(),
    'payslip_$safePeriod.pdf',
    'application/pdf',
  );
}
