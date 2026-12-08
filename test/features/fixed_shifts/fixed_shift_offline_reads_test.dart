import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/features/fixed_shifts/data/fixed_shift_offline_reads.dart';
import 'package:shiftly/features/fixed_shifts/data/offline_eligibility_payload.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'network error uses only the active member’s verified attendance cache',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dio = Dio();
      addTearDown(dio.close);
      var online = true;
      var member = 'employee-a';
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            if (!online) {
              handler.reject(
                DioException(
                  requestOptions: request,
                  type: DioExceptionType.connectionError,
                ),
              );
              return;
            }
            handler.resolve(
              Response<Object?>(
                requestOptions: request,
                data: request.path == '/attendance/me/current'
                    ? null
                    : {
                        'workspaceId': 'ws',
                        'timezone': 'Africa/Cairo',
                        'status': 'ASSIGNED',
                        'evaluatedAt': '2026-12-08T06:00:00Z',
                        'eligibleTemplates': [],
                      },
              ),
            );
          },
        ),
      );
      final reads = FixedShiftOfflineReads(dio, prefs, (_) => member);

      expect((await reads.eligibility('ws')).cached, isFalse);
      expect(await reads.current('ws'), isNull);
      online = false;
      expect((await reads.eligibility('ws')).cached, isTrue);
      expect(await reads.current('ws'), isNull);

      member = 'employee-b';
      await expectLater(reads.eligibility('ws'), throwsA(isA<ApiException>()));
      await expectLater(reads.current('ws'), throwsA(isA<ApiException>()));
    },
  );

  test('saved occurrence becomes eligible only within the cached window', () {
    final saved = {
      'evaluatedAt': '2026-12-08T05:30:00Z',
      'status': 'ASSIGNED',
      'authorizedOccurrences': [
        {
          'scheduledStartAt': '2026-12-08T06:00:00Z',
          'checkInWindowStart': '2026-12-08T05:45:00Z',
          'checkInWindowEnd': '2026-12-08T07:00:00Z',
          'alreadyUsed': false,
          'template': {'graceMinutes': 5},
        },
      ],
    };
    expect(
      refreshOfflineEligibility(
        saved,
        DateTime.utc(2026, 12, 8, 5, 40),
      )['recommended'],
      isNull,
    );
    final eligible = refreshOfflineEligibility(
      saved,
      DateTime.utc(2026, 12, 8, 6, 10),
    );
    expect(eligible['recommended'], containsPair('lateMinutes', 10));
    expect(
      refreshOfflineEligibility(
        saved,
        DateTime.utc(2026, 12, 8, 7, 1),
      )['recommended'],
      isNull,
    );
  });
}
