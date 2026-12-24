import 'book_repository.dart';
import 'rate_simulation.dart';

int paidExtraMinutes(PayData r, int minutes) {
  if (r['overtime'] == 'none') return 0;
  final step = r['round'] as int;
  return ((minutes - (r['grace'] as int)).clamp(0, 1440) ~/ step) * step;
}

double money(num n) => (n * 100 + 0.0000001).round() / 100;

double fractionWorked(PayData r, int worked) {
  final shift = r['minutes'] as int;
  if (worked <= 0 || shift <= 0) return 0;
  if (worked >= shift) return 1;
  if (r['unit'] == 'hourly' || r['partial'] == 'actual') return worked / shift;
  if (r['partial'] == 'full' || worked >= r['threshold']) return 1;
  return r['partial'] == 'half' ? 0.5 : 0;
}

double ordinaryPay(PayData r, int worked) {
  final daily = simulateRate(r).daily, share = fractionWorked(r, worked);
  if (r['unit'] == 'monthly') return money(daily - money(daily * (1 - share)));
  return money(daily * share);
}

double extraPay(PayData r, int minutes) =>
    money(paidExtraMinutes(r, minutes) / 60 * simulateRate(r).extra);

/// A sample month of regular workdays. Extra time is entered per shift
/// so grace and rounding are applied independently to each day.
({double base, double extra, double shortfall, double net, int minutes})
previewPay(PayData r, PayData sample) {
  final days = sample['days'] as int;
  final worked = sample['worked'] as int;
  final count = (sample['extraDays'] as int).clamp(0, days);
  final overtime = sample['extraMinutes'] as int;
  final monthly = r['unit'] == 'monthly';
  final daily = simulateRate(r).daily;
  final base = monthly
      ? (r['rate'] as num).toDouble()
      : money(money(daily) * days);
  final shortfall = monthly
      ? money(money(daily * (1 - fractionWorked(r, worked))) * days)
      : money(base - ordinaryPay(r, worked) * days);
  final extra = worked == r['minutes']
      ? money(extraPay(r, overtime) * count)
      : 0.0;
  return (
    base: base,
    shortfall: shortfall,
    extra: extra,
    minutes: worked == r['minutes'] ? paidExtraMinutes(r, overtime) * count : 0,
    net: money(base - shortfall + extra - (sample['deduct'] as num))
        .clamp(0.0, double.infinity)
        .toDouble(),
  );
}
