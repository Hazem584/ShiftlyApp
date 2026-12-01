import 'package:shiftly/features/payroll/domain/payroll_models.dart';
import 'package:shiftly/features/payroll/domain/payslip_input.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

export 'package:shiftly/features/payroll/domain/payroll_models.dart';
export 'package:shiftly/features/payroll/domain/payslip_input.dart';

abstract interface class PayrollRepository {
  Future<WorkspacePayrollPolicy> getPolicy(String workspaceId);

  Future<WorkspacePayrollPolicy> updatePolicy(
    String workspaceId, {
    String? currency,
    String? latePolicyMode,
    double? lateDeductionMultiplier,
    int? lateThresholdCount,
    double? latePenaltyDays,
    int? standardMonthlyHours,
  });

  Future<PayrollEntriesBundle> listEntries(
    String workspaceId, {
    String? employeeMembershipId,
    String? kind,
    String? status,
    String? from,
    String? to,
  });

  Future<PayrollEntry> createEntry(
    String workspaceId, {
    required String employeeMembershipId,
    required String kind,
    required double amount,
    required String effectiveDate,
    required String reason,
  });

  Future<PayrollEntry> requestAdvance(
    String workspaceId, {
    required double amount,
    String? effectiveDate,
    required String reason,
  });

  Future<PayrollEntry> reviewEntry(
    String workspaceId,
    String entryId, {
    required String decision,
    String? reviewNote,
  });

  Future<void> cancelEntry(String workspaceId, String entryId);
}

abstract interface class PayslipExporter {
  Future<ReportExportFile> createPayslip(
    PayslipInput input, {
    required ReportLabels strings,
  });
}
