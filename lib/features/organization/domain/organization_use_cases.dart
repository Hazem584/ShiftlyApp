import 'package:shiftly/core/error/api_result.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/utils/new_uuid.dart';

import 'organization_command.dart';
import 'organization_models.dart';
import 'organization_repository.dart';

class OrganizationUseCases {
  const OrganizationUseCases(this._repository);
  final OrganizationRepository _repository;
  Future<ApiResult<List<Employee>>> chatCandidates(
    String workspaceId,
    String groupId,
  ) => _repository.chatCandidates(workspaceId, groupId);
  Future<ApiResult<List<OrganizationTemplate>>> templates(String w, String m) =>
      _repository.templates(w, m);
  bool canSubmit(OrganizationPerson person, String section) =>
      person.permissions.contains(switch (section) {
        'profile' => person.role == 'MANAGER' ? '' : 'employees.manage',
        'payroll' => 'payroll.manage',
        'schedules' => person.role == 'MANAGER' ? '' : 'schedules.manage',
        _ => '',
      });
  Future<ApiResult<void>> submit(
    String w,
    OrganizationSnapshot snapshot,
    OrganizationPerson person,
    OrganizationCommand command,
  ) {
    final section = switch (command) {
      OrganizationEmployeeChange() => 'profile',
      OrganizationPayrollAdjustment() => 'payroll',
      OrganizationScheduleAssignment() => 'schedules',
    };
    if (!canSubmit(person, section) ||
        command is OrganizationPayrollAdjustment &&
            person.id == snapshot.actorId) {
      return Future.value(
        const ApiFailure(
          Failure(
            message:
                'This action is outside your assigned permissions or teams',
            kind: FailureKind.authorization,
          ),
        ),
      );
    }
    return _repository.submit(w, person.id, command);
  }

  OrganizationConfiguration department(
    OrganizationConfiguration draft,
    String? id,
    String name,
    String? parentId,
    List<String> members,
  ) => draft.withDepartment((
    id: id ?? newUuid(),
    name: name.trim(),
    parentId: parentId,
    memberIds: List.unmodifiable(members),
  ));
  OrganizationConfiguration role(
    OrganizationConfiguration draft,
    String? id,
    String name,
    List<String> permissions,
  ) => draft.withRole((
    id: id ?? newUuid(),
    name: name.trim(),
    permissions: List.unmodifiable(permissions),
  ));
  OrganizationConfiguration grant(
    OrganizationConfiguration draft,
    String? id,
    String memberId,
    String roleId,
    String? departmentId,
    bool descendants,
  ) => draft.withGrant((
    id: id ?? newUuid(),
    roleId: roleId,
    membershipId: memberId,
    departmentId: departmentId,
    includeDescendants: descendants,
  ));
  Future<ApiResult<OrganizationSnapshot>> load(String workspaceId) =>
      _repository.load(workspaceId);
  Future<ApiResult<int>> save(
    String workspaceId,
    OrganizationSnapshot snapshot,
    OrganizationConfiguration draft,
  ) {
    if (!snapshot.canManage) {
      return Future.value(
        const ApiFailure(
          Failure(
            message: 'Only workspace managers can assign authority',
            kind: FailureKind.authorization,
          ),
        ),
      );
    }
    return _repository.save(workspaceId, snapshot.revision, draft);
  }

  List<String> sections(OrganizationPerson person) => [
    if (person.permissions.contains('employees.read')) 'profile',
    if (person.permissions.contains('attendance.read')) 'attendance',
    if (person.permissions.contains('leave.review')) 'leave',
    if (person.permissions.contains('corrections.review')) 'corrections',
    if (person.permissions.contains('payroll.read')) 'payroll',
    if (person.permissions.contains('reports.read')) 'reports',
    if (person.permissions.contains('schedules.manage')) 'schedules',
  ];
  bool mayReview(
    OrganizationSnapshot snapshot,
    OrganizationPerson person,
    OrganizationEntry entry,
  ) =>
      snapshot.actorId != person.id &&
      entry.status == 'PENDING' &&
      person.permissions.contains(switch (entry.section) {
        'attendance' => 'attendance.review',
        'leave' => 'leave.review',
        'corrections' => 'corrections.review',
        'payroll' => 'payroll.approve',
        _ => '',
      });
  Future<ApiResult<List<OrganizationEntry>>> entries(
    String w,
    String m,
    String section,
    int page,
  ) => _repository.entries(w, m, section, page);
  Future<ApiResult<void>> review(
    String w,
    OrganizationSnapshot snapshot,
    OrganizationPerson person,
    OrganizationEntry entry,
    bool approve,
    String? reason,
  ) {
    if (!mayReview(snapshot, person, entry)) {
      return Future.value(
        const ApiFailure(
          Failure(
            message: 'Another authorized person must review your own request',
            kind: FailureKind.authorization,
          ),
        ),
      );
    }
    if (!approve && (reason?.trim().length ?? 0) < 3) {
      return Future.value(
        const ApiFailure(
          Failure(
            message: 'Please add a reason.',
            kind: FailureKind.validation,
          ),
        ),
      );
    }
    return _repository.review(
      w,
      entry.section,
      entry.id,
      approve,
      reason?.trim(),
    );
  }

  Future<ApiResult<void>> createChat(
    String w,
    String name,
    String kind,
    String? departmentId,
    List<String> members,
    bool allHistory,
  ) => _repository.createChat(
    w,
    name.trim(),
    kind,
    departmentId,
    members,
    kind == 'OFFICIAL' && allHistory,
  );
}
