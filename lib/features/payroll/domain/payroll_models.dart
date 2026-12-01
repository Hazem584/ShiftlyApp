import 'package:shiftly/core/serialization/api_model_parser.dart';

class WorkspacePayrollPolicy {
  const WorkspacePayrollPolicy({
    this.currency = 'EGP',
    this.latePolicyMode = 'OVERTIME_ONLY',
    this.lateDeductionMultiplier = 1.0,
    this.lateThresholdCount = 3,
    this.latePenaltyDays = 0.25,
    this.standardMonthlyHours = 176,
  });

  final String currency;
  final String latePolicyMode;
  final double lateDeductionMultiplier;
  final int lateThresholdCount;
  final double latePenaltyDays;
  final int standardMonthlyHours;

  factory WorkspacePayrollPolicy.fromJson(Map<String, Object?> json) =>
      WorkspacePayrollPolicy(
        currency: ApiModelParser.optionalString(json['currency']) ?? 'EGP',
        latePolicyMode:
            ApiModelParser.optionalString(json['latePolicyMode']) ??
            'OVERTIME_ONLY',
        lateDeductionMultiplier:
            (json['lateDeductionMultiplier'] as num?)?.toDouble() ?? 1.0,
        lateThresholdCount:
            ApiModelParser.optionalInteger(json['lateThresholdCount']) ?? 3,
        latePenaltyDays: (json['latePenaltyDays'] as num?)?.toDouble() ?? 0.25,
        standardMonthlyHours:
            ApiModelParser.optionalInteger(json['standardMonthlyHours']) ?? 176,
      );

  double calculateLateDeduction({
    required double? monthlySalary,
    required double hourlyRate,
    required double dailyRate,
    required int lateCount,
    required int lateMinutes,
  }) {
    if (latePolicyMode == 'HOURLY_RATE') {
      if (lateMinutes <= 0) return 0;
      final stdHours = standardMonthlyHours <= 0 ? 176 : standardMonthlyHours;
      final effectiveHourly = hourlyRate > 0
          ? hourlyRate
          : (monthlySalary != null ? monthlySalary / stdHours : 0.0);
      final mult = lateDeductionMultiplier < 0 ? 0.0 : lateDeductionMultiplier;
      return double.parse(
        ((lateMinutes / 60) * effectiveHourly * mult).toStringAsFixed(2),
      );
    }
    if (latePolicyMode == 'TIERED_DAYS') {
      if (lateCount <= 0 || dailyRate <= 0) return 0;
      final threshold = lateThresholdCount <= 0 ? 3 : lateThresholdCount;
      final tiers = lateCount ~/ threshold;
      if (tiers <= 0) return 0;
      final days = latePenaltyDays < 0 ? 0.0 : latePenaltyDays;
      return double.parse((tiers * days * dailyRate).toStringAsFixed(2));
    }
    return 0;
  }
}

class PayrollEntry {
  const PayrollEntry({
    required this.id,
    required this.workspaceId,
    required this.employeeMembershipId,
    required this.employeeName,
    this.employeeJobTitle,
    required this.createdByName,
    this.reviewedByName,
    required this.kind,
    required this.amount,
    required this.effectiveDate,
    required this.reason,
    required this.status,
    this.reviewNote,
    required this.createdAt,
  });

  final String id;
  final String workspaceId;
  final String employeeMembershipId;
  final String employeeName;
  final String? employeeJobTitle;
  final String createdByName;
  final String? reviewedByName;
  final String kind;
  final double amount;
  final String effectiveDate;
  final String reason;
  final String status;
  final String? reviewNote;
  final DateTime createdAt;

  factory PayrollEntry.fromJson(Map<String, Object?> json) => PayrollEntry(
    id: ApiModelParser.string(json, 'id'),
    workspaceId: ApiModelParser.string(json, 'workspaceId'),
    employeeMembershipId: ApiModelParser.string(json, 'employeeMembershipId'),
    employeeName:
        ApiModelParser.optionalString(json['employeeName']) ?? 'Employee',
    employeeJobTitle: ApiModelParser.optionalString(json['employeeJobTitle']),
    createdByName:
        ApiModelParser.optionalString(json['createdByName']) ?? 'Member',
    reviewedByName: ApiModelParser.optionalString(json['reviewedByName']),
    kind: ApiModelParser.string(json, 'kind'),
    amount: (json['amount'] as num).toDouble(),
    effectiveDate: ApiModelParser.string(json, 'effectiveDate'),
    reason: ApiModelParser.string(json, 'reason'),
    status: ApiModelParser.string(json, 'status'),
    reviewNote: ApiModelParser.optionalString(json['reviewNote']),
    createdAt: ApiModelParser.date(json, 'createdAt'),
  );
}

class PayrollEntriesBundle {
  const PayrollEntriesBundle({
    required this.policy,
    required this.entries,
    this.advancesTotal = 0,
    this.bonusesTotal = 0,
    this.penaltiesTotal = 0,
    this.pendingAdvancesCount = 0,
  });

  final WorkspacePayrollPolicy policy;
  final List<PayrollEntry> entries;
  final double advancesTotal;
  final double bonusesTotal;
  final double penaltiesTotal;
  final int pendingAdvancesCount;

  Map<String, ({double advances, double bonuses, double penalties})>
  totalsByEmployee() {
    final result =
        <String, ({double advances, double bonuses, double penalties})>{};
    for (final entry in entries) {
      if (entry.status != 'APPROVED') continue;
      final prev =
          result[entry.employeeMembershipId] ??
          (advances: 0.0, bonuses: 0.0, penalties: 0.0);
      result[entry.employeeMembershipId] = switch (entry.kind) {
        'ADVANCE' => (
          advances: prev.advances + entry.amount,
          bonuses: prev.bonuses,
          penalties: prev.penalties,
        ),
        'BONUS' => (
          advances: prev.advances,
          bonuses: prev.bonuses + entry.amount,
          penalties: prev.penalties,
        ),
        'PENALTY' => (
          advances: prev.advances,
          bonuses: prev.bonuses,
          penalties: prev.penalties + entry.amount,
        ),
        _ => prev,
      };
    }
    return result;
  }
}
