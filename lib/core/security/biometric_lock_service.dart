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

  Future<bool> authenticate(String reason) async =>
      (await authenticateWithResult(reason)).ok;

  Future<({bool ok, String? errorKey})> authenticateWithResult(
    String reason,
  ) async {
    if (kIsWeb) return (ok: false, errorKey: null);
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
      return (ok: ok, errorKey: ok ? null : 'Biometric verification cancelled');
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noCredentialsSet ||
          e.code == LocalAuthExceptionCode.noBiometricsEnrolled ||
          e.code == LocalAuthExceptionCode.noBiometricHardware) {
        return (
          ok: false,
          errorKey:
              'Set up a screen lock or fingerprint in device settings first',
        );
      }
      if (e.code == LocalAuthExceptionCode.temporaryLockout ||
          e.code == LocalAuthExceptionCode.biometricLockout) {
        return (
          ok: false,
          errorKey:
              'Biometrics temporarily locked. Unlock your device and retry',
        );
      }
      return (ok: false, errorKey: 'Biometric verification cancelled');
    } catch (_) {
      return (ok: false, errorKey: 'Biometric verification cancelled');
    }
  }
}
