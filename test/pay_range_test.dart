import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/reports/data/report_monthly_payroll_source.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';

void main() {
  test(
    'partial report requests configured pay for the selected dates',
    () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, h) {
            expect(options.path, '/workspaces/w/payroll/book/range');
            expect(options.queryParameters, {
              'from': '2026-10-02',
              'to': '2026-10-07',
            });
            h.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'employees': {
                    'm': {'netPayMonth': 1842},
                  },
                },
              ),
            );
          },
        ),
      );
      final result = await fetchMonthlyReportPayroll(
        dio,
        'w',
        ReportRange(DateTime.utc(2026, 10, 2), DateTime.utc(2026, 10, 7)),
        const [ReportEmployee('m', 'Omar')],
        () => true,
        includePartial: true,
      );
      expect(result['m']?.netPayMonth, 1842);
    },
  );
}
