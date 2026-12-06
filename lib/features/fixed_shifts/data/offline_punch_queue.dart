import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/offline_punch_item.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/offline_punch_store.dart';

class OfflinePunchQueue implements OfflinePunchStore {
  OfflinePunchQueue([SharedPreferences? prefs]) : _prefs = prefs;
  static const _storageKey = 'shiftly_offline_punch_queue_v1';
  final SharedPreferences? _prefs;

  Future<SharedPreferences> _store() async =>
      _prefs ?? await SharedPreferences.getInstance();

  @override
  Future<List<OfflinePunchItem>> listAll() async {
    final prefs = await _store();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((m) => OfflinePunchItem.fromJson(Map<String, Object?>.from(m)))
        .toList(growable: false);
  }

  @override
  Future<List<OfflinePunchItem>> listForScope(
    String userId,
    String workspaceId,
  ) async {
    final all = await listAll();
    return all
        .where((i) => i.userId == userId && i.workspaceId == workspaceId)
        .toList(growable: false);
  }

  @override
  Future<void> enqueue(OfflinePunchItem item) async {
    final prefs = await _store();
    final current = List<OfflinePunchItem>.of(await listAll());
    current.removeWhere((e) => e.id == item.id);
    current.add(item);
    await prefs.setString(
      _storageKey,
      jsonEncode(current.map((e) => e.toJson()).toList(growable: false)),
    );
  }

  @override
  Future<void> removeById(String id) async {
    final prefs = await _store();
    final current = List<OfflinePunchItem>.of(await listAll())
      ..removeWhere((e) => e.id == id);
    await prefs.setString(
      _storageKey,
      jsonEncode(current.map((e) => e.toJson()).toList(growable: false)),
    );
  }
}
