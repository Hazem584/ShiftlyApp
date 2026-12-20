import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shiftly/features/payroll/domain/payslip_input.dart';
import 'package:shiftly/features/reports/data/attendance_pdf_widgets.dart';

List<pw.Widget> payslipRows(
  PayslipInput p,
  pw.Font font,
  String Function(String) tr,
) {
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

  return [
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
    lineItem(tr('Overtime hours'), hrs(p.overtimeMinutes)),
    lineItem(tr('Absent days'), '${p.absentDays}'),
    lineItem(tr('Late minutes'), '${p.lateMinutes} min (${p.lateCount})'),
    pw.Divider(height: 20, color: PdfColors.grey300),
    pw.Text(tr('Earnings'), style: pw.TextStyle(font: font, fontSize: 12)),
    pw.SizedBox(height: 4),
    lineItem(tr('Base pay'), '+ ${money(p.basePay)}'),
    lineItem(tr('Overtime pay'), '+ ${money(p.overtimePay)}'),
    lineItem(tr('Bonuses'), '+ ${money(p.bonuses)}'),
    pw.SizedBox(height: 10),
    pw.Text(tr('Deductions'), style: pw.TextStyle(font: font, fontSize: 12)),
    pw.SizedBox(height: 4),
    lineItem(tr('Absence deduction'), '- ${money(p.absenceDeduction)}'),
    lineItem(tr('Lateness deduction'), '- ${money(p.lateDeduction)}'),
    lineItem(tr('Penalties'), '- ${money(p.penalties)}'),
    lineItem(tr('Salary advances'), '- ${money(p.advances)}'),
    pw.Divider(height: 24, color: PdfColors.grey400),
  ];
}
