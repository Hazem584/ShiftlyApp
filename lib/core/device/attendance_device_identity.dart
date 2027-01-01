import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import 'attendance_device_info.dart';

const _deviceIdStorageKey = 'shiftly_trusted_device_id';
const _storage = FlutterSecureStorage();
const _uuid = Uuid();

Future<AttendanceDeviceInfo?> readAttendanceDeviceInfo() async {
  try {
    var id = await _storage.read(key: _deviceIdStorageKey);
    if (id == null || id.trim().isEmpty) {
      id = _uuid.v4();
      await _storage.write(key: _deviceIdStorageKey, value: id);
    }
    final name = await _readDeviceDisplayName();
    return AttendanceDeviceInfo(id: id.trim(), name: name);
  } catch (_) {
    return null;
  }
}

Future<String> _readDeviceDisplayName() async {
  if (kIsWeb) return 'Web browser';
  try {
    final plugin = DeviceInfoPlugin();
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => await () async {
        final info = await plugin.androidInfo;
        final label = '${info.manufacturer} ${info.model}'.trim();
        return label.isEmpty ? 'Android device' : label;
      }(),
      TargetPlatform.iOS => await () async {
        final info = await plugin.iosInfo;
        final label = info.name.trim();
        return label.isEmpty ? info.utsname.machine : label;
      }(),
      _ => 'Shiftly device',
    };
  } catch (_) {
    return 'Shiftly device';
  }
}
