import 'package:shiftly/features/fixed_shifts/domain/entities/offline_punch_item.dart';

abstract interface class OfflinePunchStore {
  Future<List<OfflinePunchItem>> listAll();

  Future<List<OfflinePunchItem>> listForScope(
    String userId,
    String workspaceId,
  );

  Future<void> enqueue(OfflinePunchItem item);

  Future<void> removeById(String id);
}
