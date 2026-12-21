import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/employees/presentation/cubit/employees_state.dart';
import 'package:shiftly/features/invitations/domain/repositories/invitation_repository.dart';

final class EmployeesLoaded extends EmployeesState {
  const EmployeesLoaded({
    required this.employees,
    required this.query,
    this.status,
    this.attendanceFilter,
    this.summary = const EmployeeTeamSummary(),
    this.page = 1,
    this.total = 0,
    this.totalPages = 0,
    this.loadingMore = false,
    this.refreshing = false,
    this.mutatingMembershipId,
    this.pendingInvitations = const [],
    this.inviting = false,
    this.failure,
  });

  final List<Employee> employees;
  final String query;
  final EmployeeStatusFilter? status;
  final EmployeeAttendanceFilter? attendanceFilter;
  final EmployeeTeamSummary summary;
  final int page, total, totalPages;
  final bool loadingMore, refreshing, inviting;
  final String? mutatingMembershipId;
  final List<WorkspaceInvitation> pendingInvitations;
  final Failure? failure;
  bool get hasMore => page < totalPages;

  EmployeesLoaded copyWith({
    List<Employee>? employees,
    String? query,
    EmployeeStatusFilter? status,
    bool clearStatus = false,
    EmployeeAttendanceFilter? attendanceFilter,
    bool clearAttendanceFilter = false,
    EmployeeTeamSummary? summary,
    int? page,
    int? total,
    int? totalPages,
    bool? loadingMore,
    bool? refreshing,
    String? mutatingMembershipId,
    bool clearMutatingMembership = false,
    List<WorkspaceInvitation>? pendingInvitations,
    bool? inviting,
    Failure? failure,
    bool clearFailure = false,
  }) => EmployeesLoaded(
    employees: employees ?? this.employees,
    query: query ?? this.query,
    status: clearStatus ? null : status ?? this.status,
    attendanceFilter: clearAttendanceFilter
        ? null
        : attendanceFilter ?? this.attendanceFilter,
    summary: summary ?? this.summary,
    page: page ?? this.page,
    total: total ?? this.total,
    totalPages: totalPages ?? this.totalPages,
    loadingMore: loadingMore ?? this.loadingMore,
    refreshing: refreshing ?? this.refreshing,
    mutatingMembershipId: clearMutatingMembership
        ? null
        : mutatingMembershipId ?? this.mutatingMembershipId,
    pendingInvitations: pendingInvitations ?? this.pendingInvitations,
    inviting: inviting ?? this.inviting,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    employees,
    query,
    status,
    attendanceFilter,
    summary,
    page,
    total,
    totalPages,
    loadingMore,
    refreshing,
    mutatingMembershipId,
    pendingInvitations,
    inviting,
    failure,
  ];
}
