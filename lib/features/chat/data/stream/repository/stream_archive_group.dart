import '../stream_chat_repository_base.dart';

mixin StreamArchiveGroup on StreamChatRepositoryBase {
  @override
  Future<void> archiveGroup(String workspaceId, String groupId) =>
      groups.archiveGroup(workspaceId, groupId);
}
