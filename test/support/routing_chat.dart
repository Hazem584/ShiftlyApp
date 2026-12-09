import 'package:shiftly/features/chat/data/mock_chat_repository.dart';
import 'package:shiftly/features/chat/domain/entities/chat_models.dart';

class RoutingChat extends MockChatRepository {
  ChatGroup _group(String workspaceId) => ChatGroup(
    id: '33333333-3333-4333-8333-333333333333',
    workspaceId: workspaceId,
    name: 'Operations team',
    memberCount: 2,
    unreadCount: 0,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  );
  @override
  Future<List<ChatGroup>> listGroups(String workspaceId) async => [
    _group(workspaceId),
  ];
  @override
  Future<ChatGroup> getGroup(String workspaceId, String groupId) async =>
      _group(workspaceId);
}
