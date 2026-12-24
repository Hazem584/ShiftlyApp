import 'book_repository.dart';

PayData defaultRule(String date) => {
  'unit': 'daily',
  'rate': 0.0,
  'minutes': 480,
  'divisor': 26,
  'weekdays': [0, 1, 2, 3, 4, 6],
  'cadence': 'monthly',
  'payday': 7,
  'anchor': date,
  'overtime': 'fixed',
  'extra': 0.0,
  'grace': 0,
  'round': 1,
  'manual': false,
  'paidBreak': false,
  'paidLeave': true,
  'partial': 'actual',
  'threshold': 240,
  'restFactor': 1.0,
};
({double daily, double hourly, double extra}) simulateRate(PayData rule) {
  final rate = (rule['rate'] as num).toDouble();
  final hours = (rule['minutes'] as int) / 60;
  final days = (rule['weekdays'] as List).length;
  final daily = switch (rule['unit']) {
    'monthly' => rate / (rule['divisor'] as int).clamp(1, 31),
    'weekly' => rate / days.clamp(1, 7),
    'hourly' => rate * hours,
    _ => rate,
  };
  final hourly = hours == 0 ? 0.0 : daily / hours;
  final value = (rule['extra'] as num).toDouble();
  return (
    daily: daily,
    hourly: hourly,
    extra: rule['overtime'] == 'none'
        ? 0.0
        : rule['overtime'] == 'fixed'
        ? value
        : hourly * value,
  );
}
