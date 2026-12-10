import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/rbac/domain/entities/custom_role.dart';
import 'package:shiftly/features/rbac/domain/entities/evaluated_access.dart';
import 'package:shiftly/features/rbac/domain/entities/rbac_catalog.dart';
import 'package:shiftly/features/rbac/domain/entities/role_permission_entry.dart';
import 'package:shiftly/features/rbac/domain/repositories/rbac_repository.dart';
import 'package:shiftly/features/rbac/presentation/cubit/rbac_access_cubit.dart';
import 'package:shiftly/features/rbac/presentation/screens/roles_studio_screen.dart';
import 'package:shiftly/features/rbac/presentation/widgets/permission_gate.dart';

class _FakeRbacRepo implements RbacRepository {
  @override
  Future<EvaluatedAccess> getMyAccess(String workspaceId) async =>
      EvaluatedAccess.fromJson({
        'isWorkspaceAdmin': false,
        'permissions': {
          'payroll.view': {'scope': 'WORKSPACE', 'departmentIds': []},
        },
        'departments': [],
      });

  @override
  Future<RbacCatalog> getCatalog(String workspaceId) async =>
      const RbacCatalog(permissions: [], presets: []);
  @override
  Future<List<CustomRole>> listRoles(String workspaceId) async => const [];
  @override
  Future<List<CustomRole>> seedPresets(String workspaceId) async => const [];
  @override
  Future<CustomRole> createRole(String workspaceId, {required String name, String? description, String? departmentId, int hierarchyLevel = 1, String color = '#6C5CE7', bool isDefault = false, required List<RolePermissionEntry> permissions}) => throw UnimplementedError();
  @override
  Future<CustomRole> updateRole(String workspaceId, String roleId, {String? name, String? description, int? hierarchyLevel, String? color, bool? isDefault, List<RolePermissionEntry>? permissions}) => throw UnimplementedError();
  @override
  Future<void> deleteRole(String workspaceId, String roleId) async {}
}

void main() {
  test('EvaluatedAccess.fromJson parses permissions and evaluates can()', () {
    final access = EvaluatedAccess.fromJson({
      'isWorkspaceAdmin': false,
      'permissions': {
        'attendance.view': {'scope': 'DEPARTMENT', 'departmentIds': ['d1', 'd2']},
      },
      'departments': [
        {'departmentId': 'd1', 'name': 'Pick', 'roleId': 'r1', 'roleName': 'Team Lead', 'isPrimary': true},
      ],
    });
    expect(access.can('attendance.view'), isTrue);
    expect(access.can('payroll.lock'), isFalse);
    expect(access.scopeOf('attendance.view'), 'DEPARTMENT');
    expect(access.departments.single.name, 'Pick');
  });

  testWidgets('PermissionGate shows/hides child based on RbacAccessCubit', (tester) async {
    final cubit = RbacAccessCubit(_FakeRbacRepo());
    await cubit.bindWorkspace('ws-1', isManagerFallback: false);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const Column(
            children: [
              PermissionGate(permission: 'payroll.view', child: Text('PAYROLL_VISIBLE')),
              PermissionGate(permission: 'roles.manage', child: Text('ROLES_HIDDEN')),
            ],
          ),
        ),
      ),
    );
    expect(find.text('PAYROLL_VISIBLE'), findsOneWidget);
    expect(find.text('ROLES_HIDDEN'), findsNothing);
    await cubit.close();
  });

  testWidgets('RolesStudioScreen renders gracefully without registered DI repo', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RolesStudioScreen(workspaceId: 'ws-1')));
    await tester.pumpAndSettle();
    expect(find.text('No custom roles yet'), findsOneWidget);
    expect(find.text('Seed starter roles'), findsOneWidget);
  });
}
