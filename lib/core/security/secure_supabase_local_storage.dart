import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SecureSupabaseLocalStorage extends LocalStorage {
  SecureSupabaseLocalStorage({
    required this.persistSessionKey,
    FlutterSecureStorage? secureStorage,
    SharedPreferences? legacyPreferences,
  }) : _secure = secureStorage ?? const FlutterSecureStorage(),
       _legacyPrefs = legacyPreferences,
       _webStorage = kIsWeb
           ? SharedPreferencesLocalStorage(persistSessionKey: persistSessionKey)
           : null;

  final String persistSessionKey;
  final FlutterSecureStorage _secure;
  SharedPreferences? _legacyPrefs;
  final SharedPreferencesLocalStorage? _webStorage;

  Future<SharedPreferences?> _prefs() async {
    if (_legacyPrefs != null) return _legacyPrefs;
    try {
      _legacyPrefs = await SharedPreferences.getInstance();
    } catch (_) {}
    return _legacyPrefs;
  }

  @override
  Future<void> initialize() async {
    if (_webStorage != null) {
      await _webStorage.initialize();
      return;
    }
    await _migrateLegacy();
  }

  Future<String?> _migrateLegacy() async {
    final existing = await _secure.read(key: persistSessionKey);
    if (existing != null) return existing;
    final prefs = await _prefs();
    final legacy = prefs?.getString(persistSessionKey);
    if (legacy == null || legacy.isEmpty) return null;
    await _secure.write(key: persistSessionKey, value: legacy);
    await prefs?.remove(persistSessionKey);
    return legacy;
  }

  @override
  Future<bool> hasAccessToken() async {
    if (_webStorage != null) return _webStorage.hasAccessToken();
    final value = await accessToken();
    return value != null && value.isNotEmpty;
  }

  @override
  Future<String?> accessToken() async {
    if (_webStorage != null) return _webStorage.accessToken();
    try {
      return await _migrateLegacy();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    if (_webStorage != null) {
      await _webStorage.persistSession(persistSessionString);
      return;
    }
    await _secure.write(key: persistSessionKey, value: persistSessionString);
    await (await _prefs())?.remove(persistSessionKey);
  }

  @override
  Future<void> removePersistedSession() async {
    if (_webStorage != null) {
      await _webStorage.removePersistedSession();
      return;
    }
    try {
      await _secure.delete(key: persistSessionKey);
    } catch (_) {}
    try {
      await (await _prefs())?.remove(persistSessionKey);
    } catch (_) {}
  }
}
