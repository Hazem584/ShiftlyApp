import '../../domain/entities/evaluated_access.dart';

class RbacAccessState {
  const RbacAccessState({
    this.workspaceId,
    this.loading = false,
    this.access = const EvaluatedAccess.empty(),
    this.error,
  });

  final String? workspaceId;
  final bool loading;
  final EvaluatedAccess access;
  final String? error;

  RbacAccessState copyWith({
    String? workspaceId,
    bool clearWorkspace = false,
    bool? loading,
    EvaluatedAccess? access,
    String? error,
    bool clearError = false,
  }) {
    return RbacAccessState(
      workspaceId: clearWorkspace ? null : (workspaceId ?? this.workspaceId),
      loading: loading ?? this.loading,
      access: access ?? this.access,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
