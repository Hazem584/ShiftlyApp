import 'package:dio/dio.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/features/chat/data/api_chat_group_members.dart';
import 'package:shiftly/features/chat/domain/entities/chat_models.dart';

class ApiChatGroupsRepository {
  ApiChatGroupsRepository(this.dio);

  final Dio dio;

  String _groupsPath(String workspaceId) =>
      '/workspaces/$workspaceId/chat/groups';
  String _groupPath(String workspaceId, String groupId) =>
      '${_groupsPath(workspaceId)}/$groupId';

  Future<T> _request<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } catch (error) {
      throw ApiErrorParser.parse(error);
    }
  }

  Future<List<ChatGroup>> listGroups(String workspaceId) => _request(() async {
    final body = chatMap(
      (await dio.get<Object?>(_groupsPath(workspaceId))).data,
      'chat groups response',
    );
    return chatList(body['data'], 'chat groups')
        .map((e) => ChatGroup.fromJson(chatMap(e, 'chat group')))
        .toList(growable: false);
  });

  Future<ChatGroup> getGroup(String workspaceId, String groupId) => _request(
    () async => ChatGroup.fromJson(
      chatMap(
        (await dio.get<Object?>(_groupPath(workspaceId, groupId))).data,
        'chat group',
      ),
    ),
  );

  Future<ChatGroup> createGroup(
    String workspaceId, {
    required String name,
    String? description,
    required List<String> memberMembershipIds,
  }) => _request(() async {
    final trimmed = name.trim(), desc = description?.trim();
    validateChatGroupFields(trimmed, desc);
    final ids = uniqueChatUuids(memberMembershipIds, 'memberMembershipIds');
    final data = {
      'name': trimmed,
      if (desc?.isNotEmpty == true) 'description': desc,
      'memberMembershipIds': ids,
    };
    return ChatGroup.fromJson(
      chatMap(
        (await dio.post<Object?>(_groupsPath(workspaceId), data: data)).data,
        'chat group',
      ),
    );
  });

  Future<void> updateGroup(
    String workspaceId,
    String groupId, {
    required String name,
    String? description,
  }) => _request(() async {
    final trimmed = name.trim(), desc = description?.trim();
    validateChatGroupFields(trimmed, desc);
    final data = {
      'name': trimmed,
      'description': desc?.isEmpty == true ? null : desc,
    };
    await dio.patch<Object?>(_groupPath(workspaceId, groupId), data: data);
  });

  Future<void> archiveGroup(String workspaceId, String groupId) => _request(
    () async =>
        dio.patch<Object?>('${_groupPath(workspaceId, groupId)}/archive'),
  );

  Future<void> addMembers(String w, String g, List<String> ids) =>
      _request(() => addChatGroupMembers(dio, _groupPath(w, g), ids));

  Future<void> removeMember(String w, String g, String memberId) =>
      _request(() => removeChatGroupMember(dio, _groupPath(w, g), memberId));
}
