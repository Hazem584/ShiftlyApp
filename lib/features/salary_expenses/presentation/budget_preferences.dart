import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/security/biometric_lock_service.dart';
import 'package:shiftly/core/utils/workspace_time.dart';

class BudgetPreferences {
  const BudgetPreferences(this.key, this.zone);
  final String key, zone;
  SharedPreferences? get prefs => getIt.isRegistered<SharedPreferences>()
      ? getIt<SharedPreferences>()
      : null;
  DateTime get now => WorkspaceTime.inWorkspace(DateTime.now(), zone);
  bool get mobile =>
      !kIsWeb &&
      [
        TargetPlatform.android,
        TargetPlatform.iOS,
      ].contains(defaultTargetPlatform);
  int get alarmBase {
    final digest = sha256.convert(utf8.encode(key)).bytes;
    final slot = (digest[0] << 16) + (digest[1] << 8) + digest[2];
    return 1610000000 + (slot % 4000000) * 21;
  }

  bool get locked => prefs?.getBool('$key.lock') == true;
  bool get notify => prefs?.getBool('$key.notify') == true;
  int get payday => prefs?.getInt('$key.day') ?? 1;
  Future<bool> verify(String message) =>
      getIt<BiometricLockService>().authenticate(message);
}
