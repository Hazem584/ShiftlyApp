import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

bool get _useSecure => !kIsWeb && getIt.isRegistered<FlutterSecureStorage>();

Future<void> saveOfflineSessionUser(CurrentUser user) async {
  final encoded = jsonEncode(_encodeUser(user));
  if (_useSecure) {
    try {
      await getIt<FlutterSecureStorage>().write(
        key: _offlineSessionUserKey,
        value: encoded,
      );
      if (getIt.isRegistered<SharedPreferences>()) {
        await getIt<SharedPreferences>().remove(_offlineSessionUserKey);
      }
    } catch (_) {}
    return;
  }
  if (!getIt.isRegistered<SharedPreferences>()) return;
  try {
    await getIt<SharedPreferences>().setString(_offlineSessionUserKey, encoded);
  } catch (_) {}
}

Future<CurrentUser?> readOfflineSessionUser() async {
  String? raw;
  try {
    if (_useSecure) {
      final secure = getIt<FlutterSecureStorage>();
      raw = await secure.read(key: _offlineSessionUserKey);
      if ((raw == null || raw.isEmpty) &&
          getIt.isRegistered<SharedPreferences>()) {
        final prefs = getIt<SharedPreferences>();
        raw = prefs.getString(_offlineSessionUserKey);
        if (raw != null && raw.isNotEmpty) {
          await secure.write(key: _offlineSessionUserKey, value: raw);
          await prefs.remove(_offlineSessionUserKey);
        }
      }
    } else if (getIt.isRegistered<SharedPreferences>()) {
      raw = getIt<SharedPreferences>().getString(_offlineSessionUserKey);
    }
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    return CurrentUser.fromJson(Map<String, Object?>.from(decoded));
  } catch (_) {
    return null;
  }
}

Future<void> clearOfflineSessionUser() async {
  if (_useSecure) {
    try {
      await getIt<FlutterSecureStorage>().delete(key: _offlineSessionUserKey);
    } catch (_) {}
  }
  if (!getIt.isRegistered<SharedPreferences>()) return;
  try {
    await getIt<SharedPreferences>().remove(_offlineSessionUserKey);
  } catch (_) {}
}
