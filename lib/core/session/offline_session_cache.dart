import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';

const _offlineSessionUserKey = 'shiftly_offline_session_user_v1';

Map<String, Object?> _encodeUser(CurrentUser user) => {
  'id': user.id,
  'email': user.email,
  'fullName': user.fullName,
  'phone': user.phone,
  'avatarUrl': user.avatarUrl,
  'createdAt': user.createdAt.toUtc().toIso8601String(),
  'updatedAt': user.updatedAt.toUtc().toIso8601String(),
  'memberships': user.memberships
      .map(
        (m) => {
          'id': m.id,
          'role': m.role.name.toUpperCase(),
          'status': m.status.name.toUpperCase(),
          'jobTitle': m.jobTitle,
          'joinedAt': m.joinedAt?.toUtc().toIso8601String(),
          'workspace': {
            'id': m.workspace.id,
            'name': m.workspace.name,
            'code': m.workspace.code,
            'timezone': m.workspace.timezone,
          },
        },
      )
      .toList(growable: false),
};

Future<void> saveOfflineSessionUser(CurrentUser user) async {
  if (!getIt.isRegistered<SharedPreferences>()) return;
  try {
    await getIt<SharedPreferences>().setString(
      _offlineSessionUserKey,
      jsonEncode(_encodeUser(user)),
    );
  } catch (_) {}
}

Future<CurrentUser?> readOfflineSessionUser() async {
  if (!getIt.isRegistered<SharedPreferences>()) return null;
  try {
    final raw = getIt<SharedPreferences>().getString(_offlineSessionUserKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    return CurrentUser.fromJson(Map<String, Object?>.from(decoded));
  } catch (_) {
    return null;
  }
}

Future<void> clearOfflineSessionUser() async {
  if (!getIt.isRegistered<SharedPreferences>()) return;
  try {
    await getIt<SharedPreferences>().remove(_offlineSessionUserKey);
  } catch (_) {}
}
