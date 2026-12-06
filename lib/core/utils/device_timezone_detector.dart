import 'dart:ui' show PlatformDispatcher;

import 'package:shiftly/core/utils/browser_timezone_stub.dart'
    if (dart.library.js_interop) 'package:shiftly/core/utils/browser_timezone_web.dart';
import 'package:shiftly/core/utils/workspace_time.dart';

const _countryToTimezone = <String, String>{
  'EG': 'Africa/Cairo',
  'SA': 'Asia/Riyadh',
  'AE': 'Asia/Dubai',
  'KW': 'Asia/Kuwait',
  'QA': 'Asia/Qatar',
  'BH': 'Asia/Bahrain',
  'OM': 'Asia/Muscat',
  'JO': 'Asia/Amman',
  'IQ': 'Asia/Baghdad',
  'LB': 'Asia/Beirut',
  'MA': 'Africa/Casablanca',
  'TN': 'Africa/Tunis',
  'TR': 'Europe/Istanbul',
  'GB': 'Europe/London',
  'FR': 'Europe/Paris',
  'US': 'America/New_York',
};

const _offsetMinutesToTimezone = <int, String>{
  120: 'Africa/Cairo',
  180: 'Asia/Riyadh',
  240: 'Asia/Dubai',
  60: 'Europe/Paris',
  0: 'Europe/London',
  -300: 'America/New_York',
};

String? _matchTimeZoneNameHint(String tzName) {
  final lower = tzName.toLowerCase();
  if (lower.contains('egypt')) return 'Africa/Cairo';
  if (lower.contains('arabian')) return 'Asia/Dubai';
  if (lower.contains('arab standard')) return 'Asia/Riyadh';
  if (lower.contains('jordan')) return 'Asia/Amman';
  if (lower.contains('turkey')) return 'Europe/Istanbul';
  if (lower.contains('morocco')) return 'Africa/Casablanca';
  return null;
}

String detectDeviceWorkspaceTimezone({
  Duration? offset,
  String? timeZoneName,
  String? countryCode,
  String? browserIana,
}) {
  final browserTz = browserIana ?? readBrowserIanaTimezone();
  if (browserTz != null && WorkspaceTime.isValid(browserTz)) {
    return browserTz;
  }

  final now = DateTime.now();
  final tzName = timeZoneName ?? now.timeZoneName;
  if (tzName.contains('/') && WorkspaceTime.isValid(tzName)) {
    return tzName;
  }

  final hintMatch = _matchTimeZoneNameHint(tzName);
  if (hintMatch != null) return hintMatch;

  final country =
      (countryCode ?? PlatformDispatcher.instance.locale.countryCode ?? '')
          .toUpperCase();
  final countryMatch = _countryToTimezone[country];
  if (countryMatch != null) return countryMatch;

  final minutes = (offset ?? now.timeZoneOffset).inMinutes;
  return _offsetMinutesToTimezone[minutes] ?? 'Africa/Cairo';
}
