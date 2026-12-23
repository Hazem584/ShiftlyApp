int cents(num amount) => (amount * 100).round();
double? parseMoney(String input, {bool zero = false}) {
  var value = input.trim().replaceAll('٫', '.').replaceAll(',', '.');
  for (var i = 0; i < 10; i++) {
    value = value
        .replaceAll('٠١٢٣٤٥٦٧٨٩'[i], '$i')
        .replaceAll('۰۱۲۳۴۵۶۷۸۹'[i], '$i');
  }
  if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(value)) return null;
  final amount = double.parse(value);
  return amount > 0 || zero ? amount : null;
}

String isoDay(DateTime d) => d.toIso8601String().substring(0, 10);
DateTime budgetPayday(DateTime today, int day) {
  DateTime at(int m) => DateTime.utc(
    today.year,
    m,
    day.clamp(1, DateTime.utc(today.year, m + 1, 0).day),
  );
  return at(today.month).day > today.day
      ? at(today.month)
      : at(today.month + 1);
}

int daysLeft(DateTime now, int payday) => budgetPayday(
  now,
  payday,
).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
int occurrenceCount(DateTime start, DateTime end, String frequency) {
  if (frequency == 'weekly') {
    return DateTime.utc(end.year, end.month, end.day)
                .difference(DateTime.utc(start.year, start.month, start.day))
                .inDays ~/
            7 +
        1;
  }
  final months = (end.year - start.year) * 12 + end.month - start.month;
  return months +
      (end.day >= start.day.clamp(1, DateTime(end.year, end.month + 1, 0).day)
          ? 1
          : 0);
}
