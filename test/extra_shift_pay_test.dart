import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/reports/domain/report_metrics_calculator.dart';

import 'support/report_fixtures.dart';

void main() {
  test(
    'extra shifts respect approved minutes without changing worked time',
    () {
      for (final minutes in [120, 0, null]) {
        final record = reportRecord(
          extra: true,
          work: 600,
          overrideMinutes: minutes,
        );
        final totals = calculateEmployeeMetrics([record], 'Africa/Cairo');
        expect(totals.workMinutes, 600);
        expect(totals.extraMinutes, minutes ?? 600);
        expect(totals.excessMinutes, 0);
      }
    },
  );
}
