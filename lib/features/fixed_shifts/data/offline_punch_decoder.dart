import 'dart:convert';

import 'package:shiftly/features/fixed_shifts/domain/entities/offline_punch_item.dart';

List<OfflinePunchItem> decodeOfflinePunches(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    final items = <OfflinePunchItem>[];
    for (final item in decoded) {
      try {
        items.add(
          OfflinePunchItem.fromJson(Map<String, Object?>.from(item as Map)),
        );
      } catch (_) {}
    }
    return items;
  } catch (_) {
    return const [];
  }
}
