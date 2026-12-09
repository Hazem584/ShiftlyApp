import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/presentation/widgets/correction_request_card.dart';

void main() {
  testWidgets(
    'review comparison uses desktop columns and preserves a partial overnight record',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 750,
                child: CorrectionRequestCard(
                  timezone: 'Etc/UTC',
                  request: CorrectionRequest.fromJson({
                    'id': 'request',
                    'requester': {
                      'profile': {'fullName': 'Adel'},
                    },
                    'status': 'APPROVED',
                    'reason': 'Updated by manager',
                    'reviewNote': 'Updated by manager',
                    'originalClockInAt': '2026-12-08T20:00:00Z',
                    'requestedClockInAt': '2026-12-08T21:00:00Z',
                    'requestedClockOutAt': '2026-12-09T04:00:00Z',
                    'approvedClockInAt': '2026-12-08T21:00:00Z',
                    'approvedClockOutAt': '2026-12-09T04:00:00Z',
                  }),
                ),
              ),
            ),
          ),
        ),
      );
      final original = tester.getTopLeft(find.text('Original times'));
      final requested = tester.getTopLeft(find.text('Requested times'));
      final approved = tester.getTopLeft(find.text('Approved times'));
      expect([requested.dy, approved.dy], everyElement(original.dy));
      expect(approved.dx, greaterThan(requested.dx));
      expect(find.text('Clock out · —'), findsOneWidget);
      expect(find.textContaining('2026-12-09'), findsNWidgets(2));
      expect(find.text('Updated by manager'), findsOneWidget);
    },
  );
}
