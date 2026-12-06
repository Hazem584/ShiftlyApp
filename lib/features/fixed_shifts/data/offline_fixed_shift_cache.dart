import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';

bool isOfflineNetworkError(Object error) =>
    error is ApiException &&
    (error.kind == FailureKind.network || error.kind == FailureKind.timeout);

Future<void> writeOfflineJsonCache(
  SharedPreferences prefs,
  String key,
  Object? data,
) async {
  try {
    await prefs.setString(key, jsonEncode(data));
  } catch (_) {}
}

Object? readOfflineJsonCache(SharedPreferences prefs, String key) {
  try {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    return jsonDecode(raw);
  } catch (_) {
    return null;
  }
}
