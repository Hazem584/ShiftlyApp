import 'package:dio/dio.dart';
import 'package:shiftly/features/chat/domain/entities/chat_models.dart';

List<String> uniqueChatUuids(List<String> values, String label) {
  if (values.length > 500) throw FormatException('Invalid $label');
  final unique = <String>{};
  for (final value in values) {
    final id = chatOptionalUuid(value);
    if (id == null) throw FormatException('Invalid $label');
    unique.add(id);
  }
  return unique.toList(growable: false);
}

void validateChatGroupFields(String name, String? description) {
  if (name.isEmpty || name.length > 80) {
    throw const FormatException('Invalid group name');
  }
  if (description != null && description.length > 500) {
    throw const FormatException('Invalid group description');
  }
}

Future<void> addChatGroupMembers(
  Dio dio,
  String groupPath,
  List<String> membershipIds,
) async {
  final body = chatMap(
    (await dio.post<Object?>(
      '$groupPath/members',
      data: {'membershipIds': uniqueChatUuids(membershipIds, 'membershipIds')},
    )).data,
    'add members acknowledgement',
  );
  final count = body['addedCount'];
  if (count is! int || count < 0) {
    throw const FormatException('Invalid add members acknowledgement');
  }
}

Future<void> removeChatGroupMember(
  Dio dio,
  String groupPath,
  String membershipId,
) async {
  final body = chatMap(
    (await dio.delete<Object?>('$groupPath/members/$membershipId')).data,
    'remove member acknowledgement',
  );
  if (body['removed'] != true) {
    throw const FormatException('Invalid remove member acknowledgement');
  }
}
