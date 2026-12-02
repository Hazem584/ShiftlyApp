import 'package:shiftly/features/workspaces/domain/repositories/workspace_exit_repository.dart';
import 'package:shiftly/features/workspaces/domain/repositories/workspace_join_code_repository.dart';
import 'package:shiftly/features/workspaces/domain/repositories/workspace_repository.dart';

class MockWorkspaceRepository
    implements
        WorkspaceRepository,
        WorkspaceExitRepository,
        WorkspaceJoinCodeRepository {
  final List<WorkspaceRecord> _items = [];
  @override
  Future<void> leaveWorkspace(
    String workspaceId, {
    String? confirmation,
  }) async {
    final workspace = await getWorkspace(workspaceId);
    if (workspace.role == WorkspaceAccessRole.manager &&
        confirmation != workspace.name) {
      throw StateError('Confirmation required');
    }
    _items.removeWhere((e) => e.id == workspaceId);
  }

  @override
  Future<WorkspaceRecord> createWorkspace({
    required String name,
    String? timezone,
  }) async {
    final item = WorkspaceRecord(
      id: 'workspace-${_items.length + 1}',
      name: name.trim(),
      code: 'PREVIEW${_items.length + 1}',
      timezone: timezone?.trim().isNotEmpty == true
          ? timezone!.trim()
          : 'Africa/Cairo',
      role: WorkspaceAccessRole.manager,
      status: WorkspaceAccessStatus.active,
    );
    _items.add(item);
    return item;
  }

  @override
  Future<WorkspaceRecord> getWorkspace(String workspaceId) async =>
      _items.singleWhere((item) => item.id == workspaceId);
  @override
  Future<List<WorkspaceRecord>> listWorkspaces() async =>
      List.unmodifiable(_items);

  @override
  Future<WorkspaceRecord> joinWorkspaceByCode(
    String code, {
    String? jobTitle,
  }) async {
    final normalized = code.trim().toUpperCase();
    for (final existing in _items) {
      if (existing.code.toUpperCase() == normalized) return existing;
    }
    final joined = WorkspaceRecord(
      id: 'workspace-joined-${_items.length + 1}',
      name: 'Preview Team',
      code: normalized,
      timezone: 'Africa/Cairo',
      role: WorkspaceAccessRole.employee,
      status: WorkspaceAccessStatus.active,
    );
    _items.add(joined);
    return joined;
  }

  @override
  Future<String> rotateWorkspaceCode(String workspaceId) async {
    final index = _items.indexWhere((item) => item.id == workspaceId);
    final nextCode = 'ROTATED${DateTime.now().millisecondsSinceEpoch % 10000}';
    if (index >= 0) {
      final current = _items[index];
      _items[index] = WorkspaceRecord(
        id: current.id,
        name: current.name,
        code: nextCode,
        timezone: current.timezone,
        role: current.role,
        status: current.status,
      );
    }
    return nextCode;
  }
}
