import 'package:shiftly/features/fixed_shifts/domain/entities/offline_punch_item.dart';

abstract interface class OfflinePunchStore {
  Future<List<OfflinePunchItem>> listAll();

  Future<List<OfflinePunchItem>> listForScope(
    String userId,
    String workspaceId,
  );

  Future<void> enqueue(OfflinePunchItem item, {String? selfieBase64});
  Future<String?> readSelfie(String id);

  Future<void> removeById(String id);
  Future<void> clearRejected(String userId, String workspaceId);
  Future<void> clearWorkspace(String userId, String workspaceId);
}
