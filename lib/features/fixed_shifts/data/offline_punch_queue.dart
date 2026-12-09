import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/offline_punch_item.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_punch_store.dart';

class OfflinePunchQueue implements OfflinePunchStore {
  OfflinePunchQueue([this._prefs, this._photos = const FlutterSecureStorage()]);
  static const _storageKey = 'shiftly_offline_punch_queue_v1';
  final SharedPreferences? _prefs;
  final FlutterSecureStorage _photos;
  Future<void> _writes = Future<void>.value();

  Future<SharedPreferences> _store() async => _prefs ?? await SharedPreferences.getInstance();
  String _photoKey(String id) => 'shiftly_offline_selfie_$id';

  @override
  Future<List<OfflinePunchItem>> listAll() async {
    final store = await _store();
    final raw = store.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) throw const FormatException('Invalid offline punches');
      return decoded
          .map((item) => OfflinePunchItem.fromJson(Map<String, Object?>.from(item as Map)))
          .toList(growable: false);
    } catch (_) {
      await store.remove(_storageKey);
      return const [];
    }
  }

  @override
  Future<List<OfflinePunchItem>> listForScope(String userId, String workspaceId) async =>
      (await listAll()).where((i) => i.userId == userId && i.workspaceId == workspaceId).toList(growable: false);

  @override
  Future<String?> readSelfie(String id) => _photos.read(key: _photoKey(id));

  @override
  Future<void> enqueue(OfflinePunchItem item, {String? selfieBase64}) => _serialize(() async {
    final exists = (await listAll()).any((entry) => entry.id == item.id);
    if (exists && !item.rejected) return;
    if (selfieBase64 != null) await _photos.write(key: _photoKey(item.id), value: selfieBase64);
    try {
      await _save(item.id, item);
    } catch (_) {
      if (selfieBase64 != null) await _photos.delete(key: _photoKey(item.id));
      rethrow;
    }
    if (item.rejected && item.hasSelfie) await _photos.delete(key: _photoKey(item.id));
  });

  @override
  Future<void> removeById(String id) => _serialize(() async {
    final existing = (await listAll()).where((i) => i.id == id).firstOrNull;
    if (existing?.hasSelfie == true) await _photos.delete(key: _photoKey(id));
    await _save(id, null);
  });

  @override
  Future<void> clearRejected(String userId, String workspaceId) => _removeWhere(
    (i) => i.userId == userId && i.workspaceId == workspaceId && i.rejected,
  );

  @override
  Future<void> clearWorkspace(String userId, String workspaceId) => _removeWhere(
    (i) => i.userId == userId && i.workspaceId == workspaceId,
  );

  Future<void> _removeWhere(bool Function(OfflinePunchItem) match) => _serialize(() async {
    final all = await listAll();
    final kept = <Map<String, Object?>>[];
    for (final entry in all) {
      if (match(entry)) {
        if (entry.hasSelfie) await _photos.delete(key: _photoKey(entry.id));
      } else {
        kept.add(entry.toJson());
      }
    }
    await (await _store()).setString(_storageKey, jsonEncode(kept));
  });

  Future<void> _save(String id, OfflinePunchItem? item) async {
    final entries = [for (final e in await listAll()) if (e.id != id) e.toJson(), if (item != null) item.toJson()];
    if (!await (await _store()).setString(_storageKey, jsonEncode(entries))) {
      throw StateError('Could not save offline attendance.');
    }
  }

  Future<void> _serialize(Future<void> Function() action) {
    final result = _writes.then((_) => action());
    _writes = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}
