enum PayType { monthly, weekly, daily }

PayType parsePayType(Object? value) => switch (value) {
  'DAILY' => PayType.daily,
  'WEEKLY' => PayType.weekly,
  _ => PayType.monthly,
};

String payTypeApiValue(PayType type) => switch (type) {
  PayType.monthly => 'MONTHLY',
  PayType.weekly => 'WEEKLY',
  PayType.daily => 'DAILY',
};

String payTypeLabel(PayType type) => switch (type) {
  PayType.monthly => 'Monthly',
  PayType.weekly => 'Weekly',
  PayType.daily => 'Daily',
};

double? computeEmployeeDailyRate({
  required PayType payType,
  double? monthlySalary,
  double? configuredDailyRate,
  double? weeklySalary,
  int weeklyWorkDays = 6,
  int payrollWorkDays = 26,
}) => switch (payType) {
  PayType.daily => configuredDailyRate,
  PayType.weekly =>
    weeklySalary == null
        ? null
        : weeklySalary / (weeklyWorkDays < 1 ? 1 : weeklyWorkDays),
  PayType.monthly =>
    monthlySalary == null
        ? null
        : monthlySalary / (payrollWorkDays < 1 ? 1 : payrollWorkDays),
};
