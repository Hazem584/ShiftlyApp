import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'saved_read.dart';
import 'saved_read_decoder.dart';

export 'saved_read.dart';

/// Bounded, read-only snapshots. Credentials and mutation bodies are never saved.
class SavedReadStore {
  SavedReadStore([this._preferences]);
  final SharedPreferences? _preferences;
  final _memory = <String, String>{};
  final _timestamps = <String, String>{};
  final _owners = <String, String>{};
  Future<void> _writes = Future<void>.value();
  static const _prefix = 'saved.read.v1.';
  static const maxEntries = 64, maxBytes = 400000;
  static const maxAge = Duration(days: 7);

  String key(String owner, String url) =>
      '$_prefix${sha256.convert(utf8.encode('$owner|$url'))}';

  SavedRead? read(String key, String owner, DateTime now) {
    try {
      return decodeSavedRead(_raw(key), owner, now, maxAge);
    } catch (_) {
      return null;
    }
  }

  String? _raw(String key) => _memory[key] ?? _preferences?.getString(key);

  Future<void> write(String key, SavedRead value) {
    final ts = value.updatedAt.toIso8601String();
    final raw = jsonEncode({
      'owner': value.owner,
      'updatedAt': ts,
      'data': value.data,
    });
    if (utf8.encode(raw).length > maxBytes) return Future<void>.value();
    _memory[key] = raw;
    _timestamps[key] = ts;
    _owners[key] = value.owner;
    return _serialize(() async {
      await _preferences?.setString(key, raw);
      final keys = _keys().toList()
        ..sort((a, b) => _timestamp(a).compareTo(_timestamp(b)));
      final excess = (keys.length - maxEntries).clamp(0, maxEntries);
      for (final old in keys.take(excess)) {
        await _remove(old);
      }
    });
  }

  Future<void> remove(String key) {
    _evictMemory(key);
    return _serialize(() => _remove(key));
  }

  Future<void> clearOwner(String owner) => _clearMatching((v) => v == owner);
  Future<void> clearWorkspace(String userId, String workspaceId) =>
      _clearMatching((owner) => owner.startsWith('$userId|$workspaceId|'));
  Future<void> clearUser(String userId) =>
      _clearMatching((owner) => owner.startsWith('$userId|'));

  Future<void> _clearMatching(bool Function(String) matches) {
    final toRemove = <String>[];
    for (final key in _keys().toList()) {
      final owner = _owners[key] ?? (_owners[key] = _meta(key, 'owner') ?? '');
      if (owner.isEmpty || matches(owner)) {
        _evictMemory(key);
        toRemove.add(key);
      }
    }
    return _serialize(() async {
      for (final key in toRemove) {
        await _remove(key);
      }
    });
  }

  Future<void> _serialize(Future<void> Function() op) =>
      _writes = _writes.then((_) => op()).catchError((Object _) {});
  Iterable<String> _keys() => {
    ..._memory.keys,
    ...?_preferences?.getKeys(),
  }.where((k) => k.startsWith(_prefix));
  String _timestamp(String k) =>
      _timestamps[k] ?? (_timestamps[k] = _meta(k, 'updatedAt') ?? '');
  String? _meta(String key, String field) {
    try {
      final raw = _raw(key);
      return raw == null ? null : (jsonDecode(raw) as Map)[field] as String?;
    } catch (_) {
      return null;
    }
  }

  void _evictMemory(String k) {
    _memory.remove(k);
    _timestamps.remove(k);
    _owners.remove(k);
  }

  Future<void> _remove(String k) async {
    _evictMemory(k);
    await _preferences?.remove(k);
  }
}
