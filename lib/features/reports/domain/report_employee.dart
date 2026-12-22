class ReportEmployee {
  const ReportEmployee(
    this.id,
    this.name, {
    this.monthlySalary,
    this.hourlyRate,
    this.payrollWorkDays = 26,
  });
  final String id, name;
  final double? monthlySalary, hourlyRate;
  final int payrollWorkDays;
  double get dailyRate =>
      (monthlySalary ?? 0) / (payrollWorkDays <= 0 ? 26 : payrollWorkDays);
}
