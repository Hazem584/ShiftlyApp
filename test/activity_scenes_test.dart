import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/core/widgets/scenes/activity.dart';
import 'package:shiftly/core/widgets/scenes/scene_painter.dart';
import 'package:shiftly/core/widgets/scenes/scene_view.dart';
import 'package:shiftly/features/employee_experience/presentation/shift_receipt.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/fixed_shift_models.dart';

void main() {
  test(
    'shuffle uses all twelve scenes before repeating, including across bags',
    () {
      final bag = SceneBag(random: Random(12));
      Activity? last;
      for (var cycle = 0; cycle < 10; cycle++) {
        final picks = List.generate(12, (_) => bag.take());
        expect(picks.toSet(), refreshScenes.toSet());
        expect(picks.first, isNot(last));
        last = picks.last;
      }
    },
  );
  test('both roles have six scenes and avoid the previous one', () {
    for (final manager in [false, true]) {
      final random = Random(24);
      final seen = <Activity>{};
      Activity? last;
      for (var i = 0; i < 200; i++) {
        final value = chooseScene(
          manager,
          i % 24,
          last: last?.name,
          random: random,
        );
        expect(value, isNot(last));
        expect(value.index ~/ 6, manager ? 1 : 0);
        last = value;
        seen.add(value);
      }
      expect(seen.length, 6);
    }
  });
  testWidgets('the refresh scene follows the request and rotates', (
    tester,
  ) async {
    var completer = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardRefresh(
            onRefresh: () => completer.future,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [Text('feed')],
            ),
          ),
        ),
      ),
    );
    final picks = <Activity>{};
    for (var i = 0; i < 2; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      picks.add(tester.widget<SceneView>(find.byType(SceneView)).activity);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      completer.complete();
      await tester.pumpAndSettle();
      expect(find.byType(SceneView), findsNothing);
      completer = Completer<void>();
    }
    expect(picks.length, 2);
  });
  testWidgets(
    'receipt uses confirmed net minutes, separates overtime and leaves missing breaks unknown',
    (tester) async {
      final date = DateTime.utc(2026, 12, 31, 8);
      final record = FlexibleAttendance(
        id: 'id',
        workspaceId: 'workspace',
        employeeMembershipId: 'employee',
        source: AttendanceSource.template,
        clockInAt: date,
        clockOutAt: date.add(const Duration(hours: 9)),
        minutesLate: 0,
        createdAt: date,
        updatedAt: date,
        workedMinutes: 540,
        netWorkedMinutes: 510,
        overtimeMinutes: 30,
      );
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: ShiftReceipt(record, 'UTC'))),
      );
      await tester.pumpAndSettle();
      expect(find.text('8 h 30 min'), findsOneWidget);
      expect(find.text('30 min'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
    },
  );
  testWidgets(
    'render all launch and refresh illustrations at different phases',
    (tester) async {
      for (final t in [.0, .19, .53, .79]) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..drawColor(const Color(0xfff7f8fc), BlendMode.src);
        final scenes = [...Activity.values.take(12), ...refreshScenes];
        for (final (i, scene) in scenes.indexed) {
          canvas.save();
          canvas.translate((i % 4) * 240.0, (i ~/ 4) * 168.0);
          ScenePainter(
            scene,
            [9, 13, 17, 22][i % 4],
            AlwaysStoppedAnimation<double>(t),
            compact: i >= 12,
          ).paint(canvas, const Size(240, 168));
          canvas.restore();
        }
        final picture = recorder.endRecording();
        if (t == .19 && const bool.fromEnvironment('SCENE_REVIEW')) {
          await tester.runAsync(() async {
            final image = await picture.toImage(960, 1008);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final output = File('.artifacts/shiftly-scenes.png');
            await output.parent.create(recursive: true);
            await output.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        picture.dispose();
      }
    },
  );
}
