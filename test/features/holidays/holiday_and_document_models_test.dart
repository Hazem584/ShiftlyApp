import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';

void main() {
  test('HolidaysOverviewModel parses policy and regional holidays', () {
    final overview = HolidaysOverviewModel.fromJson(<String, Object?>{
      'policy': <String, Object?>{
        'countryCode': 'SA',
        'holidayDefaultPaid': true,
        'holidayWorkMultiplier': 2.0,
      },
      'holidays': [
        <String, Object?>{
          'id': 'h-1',
          'workspaceId': 'ws-1',
          'name': 'Saudi National Day',
          'date': '2026-09-23',
          'countryCode': 'SA',
          'isPaid': true,
          'workPayMultiplier': 3.0,
        },
      ],
    });

    expect(overview.policy.countryCode, 'SA');
    expect(overview.policy.holidayDefaultPaid, isTrue);
    expect(overview.policy.holidayWorkMultiplier, 2.0);
    expect(overview.holidays.length, 1);
    expect(overview.holidays.first.workPayMultiplier, 3.0);
  });

  test('EmployeeDocument parses expiry status and daysUntilExpiry', () {
    final doc = EmployeeDocument.fromJson(<String, Object?>{
      'id': 'd-1',
      'workspaceId': 'ws-1',
      'employeeMembershipId': 'm-1',
      'type': 'HEALTH_CERT',
      'title': 'Food Safety Cert',
      'expiresAt': '2026-12-20',
      'status': 'EXPIRING_SOON',
      'daysUntilExpiry': 14,
      'employeeName': 'Ali',
    });

    expect(doc.type, 'HEALTH_CERT');
    expect(doc.expiryStatus, 'EXPIRING_SOON');
    expect(doc.daysUntilExpiry, 14);
    expect(doc.employeeName, 'Ali');
  });
}
