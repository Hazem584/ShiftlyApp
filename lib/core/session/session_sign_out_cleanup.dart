import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sembast/sembast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/features/chat/data/cache/chat_cache_database.dart';

const _prefixKeys = [
  'shiftly_attendance_v2_',
  'fixed_shift.pending_clock_in.',
  'extra_shift.intent.',
  'shiftly.break.',
];
const _exactKeys = [
  'shiftly_offline_punch_queue_v1',
  'shiftly_pending_join_code',
  'shiftly_biometric_lock_v1',
];

Future<void> runSessionSignOutCleanup() async {
  try {
    if (getIt.isRegistered<SharedPreferences>()) {
      final prefs = getIt<SharedPreferences>();
      for (final key in prefs.getKeys().toList(growable: false)) {
        if (_exactKeys.contains(key) ||
            _prefixKeys.any((p) => key.startsWith(p))) {
          await prefs.remove(key);
        }
      }
    }
  } catch (_) {}
  try {
    if (getIt.isRegistered<FlutterSecureStorage>()) {
      final secure = getIt<FlutterSecureStorage>();
      final all = await secure.readAll();
      for (final key in all.keys) {
        if (key.startsWith('shiftly_offline_selfie_')) {
          await secure.delete(key: key);
        }
      }
    }
  } catch (_) {}
  try {
    if (getIt.isRegistered<ChatCacheDatabase>()) {
      final db = getIt<ChatCacheDatabase>();
      await db.ready;
      await db.purge(Filter.matches('user', r'.*'));
    }
  } catch (_) {}
}
