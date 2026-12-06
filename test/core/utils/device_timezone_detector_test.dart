import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/utils/device_timezone_detector.dart';
import 'package:shiftly/core/utils/workspace_timezone_options.dart';

void main() {
  group('detectDeviceWorkspaceTimezone', () {
    test('prefers valid browser IANA timezone when provided', () {
      expect(
        detectDeviceWorkspaceTimezone(
          browserIana: 'Asia/Qatar',
          countryCode: 'EG',
          offset: const Duration(hours: 2),
        ),
        'Asia/Qatar',
      );
    });

    test('uses country code when timeZoneName is generic', () {
      expect(
        detectDeviceWorkspaceTimezone(
          timeZoneName: '+03',
          countryCode: 'SA',
          offset: const Duration(hours: 3),
        ),
        'Asia/Riyadh',
      );
      expect(
        detectDeviceWorkspaceTimezone(
          timeZoneName: 'EEST',
          countryCode: 'EG',
          offset: const Duration(hours: 3),
        ),
        'Africa/Cairo',
      );
      expect(
        detectDeviceWorkspaceTimezone(
          timeZoneName: '+04',
          countryCode: 'AE',
          offset: const Duration(hours: 4),
        ),
        'Asia/Dubai',
      );
      expect(
        detectDeviceWorkspaceTimezone(
          timeZoneName: '+04',
          countryCode: 'OM',
          offset: const Duration(hours: 4),
        ),
        'Asia/Muscat',
      );
    });

    test('falls back to offset and timeZoneName hints', () {
      expect(
        detectDeviceWorkspaceTimezone(
          timeZoneName: '+04',
          countryCode: '',
          offset: const Duration(hours: 4),
        ),
        'Asia/Dubai',
      );
      expect(
        detectDeviceWorkspaceTimezone(
          timeZoneName: 'Arab Standard Time',
          countryCode: '',
          offset: const Duration(hours: 3),
        ),
        'Asia/Riyadh',
      );
    });
  });

  group('buildTimezoneOptionsWithDetected', () {
    test('prepends unknown detected timezone and avoids duplicating known', () {
      final unknownList = buildTimezoneOptionsWithDetected('Asia/Tokyo');
      expect(unknownList.first.iana, 'Asia/Tokyo');
      expect(unknownList.length, workspaceTimezoneOptions.length + 1);

      final knownList = buildTimezoneOptionsWithDetected('Africa/Cairo');
      expect(knownList.length, workspaceTimezoneOptions.length);
      expect(
        knownList.where((o) => o.iana == 'Africa/Cairo').length,
        1,
      );
    });
  });
}
