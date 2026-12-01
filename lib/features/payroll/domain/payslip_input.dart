class PayslipInput {
  const PayslipInput({
    required this.workspaceName,
    required this.employeeName,
    this.jobTitle,
    required this.periodLabel,
    required this.currency,
    this.monthlySalary,
    required this.payrollWorkDays,
    required this.dailyRate,
    required this.hourlyRate,
    required this.workedMinutes,
    required this.overtimeMinutes,
    required this.absentDays,
    required this.lateCount,
    required this.lateMinutes,
    required this.basePay,
    required this.overtimePay,
    required this.bonuses,
    required this.absenceDeduction,
    required this.lateDeduction,
    required this.penalties,
    required this.advances,
    required this.netPay,
  });

  final String workspaceName;
  final String employeeName;
  final String? jobTitle;
  final String periodLabel;
  final String currency;
  final double? monthlySalary;
  final int payrollWorkDays;
  final double dailyRate;
  final double hourlyRate;
  final int workedMinutes;
  final int overtimeMinutes;
  final int absentDays;
  final int lateCount;
  final int lateMinutes;
  final double basePay;
  final double overtimePay;
  final double bonuses;
  final double absenceDeduction;
  final double lateDeduction;
  final double penalties;
  final double advances;
  final double netPay;

  double get totalEarnings => basePay + overtimePay + bonuses;
  double get totalDeductions =>
      absenceDeduction + lateDeduction + penalties + advances;
}
