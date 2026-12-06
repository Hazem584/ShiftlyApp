import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiometricLockService {
  BiometricLockService(this._prefs, [LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  static const _enabledKey = 'shiftly_biometric_lock_v1';
  final SharedPreferences _prefs;
  final LocalAuthentication _auth;

  Future<bool> isSupported() async {
    if (kIsWeb) return false;
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  bool isEnabled() => _prefs.getBool(_enabledKey) == true;

  Future<void> setEnabled(bool value) => _prefs.setBool(_enabledKey, value);

  Future<bool> authenticate(String reason) async {
    if (kIsWeb) return false;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}
