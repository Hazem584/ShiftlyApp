import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';

void main() {
  group('Punctuality dashboard summary parsing', () {
    test('parses ManagerDashboardSummary with topPunctualEmployee', () {
      final summary = ManagerDashboardSummary.fromJson(<String, Object?>{
        'totalEmployees': 5,
        'scheduledToday': 4,
        'clockedInNow': 3,
        'completedToday': 1,
        'lateToday': 1,
        'missedToday': 0,
        'onApprovedLeave': 0,
        'pendingLeaveRequests': 1,
        'unreadNotifications': 2,
        'punctualityRateMonth': 88,
        'lateCountMonth': 3,
        'totalCheckInsMonth': 25,
        'topPunctualEmployee': <String, Object?>{
          'employeeMembershipId': 'm-1',
          'fullName': 'Omar Hassan',
          'jobTitle': 'Barista',
          'onTimeCount': 12,
          'totalCount': 12,
          'punctualityRate': 100,
        },
      });

      expect(summary.punctualityRateMonth, 88);
      expect(summary.lateCountMonth, 3);
      expect(summary.totalCheckInsMonth, 25);
      expect(summary.topPunctualEmployee?.fullName, 'Omar Hassan');
      expect(summary.topPunctualEmployee?.punctualityRate, 100);
    });

    test('parses EmployeeDashboardSummary punctuality fields safely', () {
      final summary = EmployeeDashboardSummary.fromJson(<String, Object?>{
        'pendingLeaveRequests': 0,
        'approvedLeaveRequests': 1,
        'unreadNotifications': 0,
        'punctualityRateMonth': 92,
        'onTimeCountMonth': 11,
        'totalCheckInsMonth': 12,
      });

      expect(summary.punctualityRateMonth, 92);
      expect(summary.onTimeCountMonth, 11);
      expect(summary.totalCheckInsMonth, 12);
    });
  });
}
