import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_join_link.dart';

class PendingJoinCodeStore {
  static const _key = 'shiftly_pending_join_code';
  static String? _cached;

  static Future<void> save(String rawCode) async {
    final normalized = extractWorkspaceJoinCode(rawCode);
    if (normalized.length < 4) return;
    _cached = normalized;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, normalized);
    } catch (_) {
      // Ignore storage errors in environments without SharedPreferences plugin.
    }
  }

  static Future<String?> load() async {
    if (_cached != null && _cached!.length >= 4) return _cached;
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_key)?.trim().toUpperCase();
      if (value != null && value.length >= 4) {
        _cached = value;
        return value;
      }
    } catch (_) {
      // Ignore storage errors in environments without SharedPreferences plugin.
    }
    return null;
  }

  static Future<void> clear() async {
    _cached = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {
      // Ignore storage errors in environments without SharedPreferences plugin.
    }
  }
}
