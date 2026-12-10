import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/departments/domain/entities/department_analytics_item.dart';
import 'package:shiftly/features/departments/domain/entities/department_item.dart';
import 'package:shiftly/features/departments/domain/entities/department_member_assignment.dart';
import 'package:shiftly/features/departments/presentation/screens/departments_hub_screen.dart';
import 'package:shiftly/features/departments/presentation/widgets/employee_departments_section.dart';
import 'package:shiftly/features/departments/presentation/widgets/manager_departments_overview_card.dart';

void main() {
  test('DepartmentItem and DepartmentMemberAssignment parse API JSON cleanly', () {
    final dept = DepartmentItem.fromJson({
      'id': 'd1',
      'workspaceId': 'w1',
      'parentId': null,
      'name': 'Pick',
      'code': 'PCK',
      'color': '#00B894',
      'restrictByCapabilities': true,
      '_count': {'members': 12, 'children': 0},
      'capabilities': [
        {'permissionKey': 'attendance.view', 'maxScope': 'DEPARTMENT'},
      ],
    });
    expect(dept.name, 'Pick');
    expect(dept.memberCount, 12);
    expect(dept.capabilities.single.permissionKey, 'attendance.view');

    final assignment = DepartmentMemberAssignment.fromJson({
      'id': 'dm1',
      'departmentId': 'd1',
      'memberId': 'm1',
      'isPrimary': true,
      'department': {'id': 'd1', 'name': 'Pick'},
      'role': {'id': 'r1', 'name': 'Team Lead'},
    });
    expect(assignment.departmentName, 'Pick');
    expect(assignment.roleName, 'Team Lead');
    expect(assignment.isPrimary, isTrue);
  });

  testWidgets('DepartmentsHubScreen renders empty state without registered DI repo', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DepartmentsHubScreen(workspaceId: 'w1')));
    await tester.pumpAndSettle();
    expect(find.text('No departments yet'), findsOneWidget);
    expect(find.text('Apply industry template'), findsOneWidget);
  });

  testWidgets('EmployeeDepartmentsSection renders gracefully without registered DI repo', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: EmployeeDepartmentsSection(workspaceId: 'w1', membershipId: 'm1')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Departments & roles'), findsOneWidget);
    expect(find.text('No departments assigned yet'), findsOneWidget);
  });

  test('DepartmentAnalyticsItem parses summary JSON', () {
    final item = DepartmentAnalyticsItem.fromJson({
      'departmentId': 'd1',
      'name': 'Pick',
      'memberCount': 10,
      'totalCheckIns': 20,
      'onTimeCheckIns': 18,
      'lateCheckIns': 2,
      'punctualityRate': 90,
    });
    expect(item.name, 'Pick');
    expect(item.punctualityRate, 90);
    expect(item.lateCheckIns, 2);
  });

  testWidgets('ManagerDepartmentsOverviewCard shrinks cleanly when unregistered', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ManagerDepartmentsOverviewCard(workspaceId: 'w1'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Department punctuality (30d)'), findsNothing);
  });
}
