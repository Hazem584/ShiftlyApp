import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/fixed_shifts/presentation/selfie/attendance_selfie_camera.dart';

void main() {
  testWidgets('a rear-only device cannot capture an attendance selfie', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AttendanceSelfieCamera(
          loadCameras: () async => const [
            CameraDescription(
              name: 'Rear camera',
              lensDirection: CameraLensDirection.back,
              sensorOrientation: 90,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No front camera is available on this device.'),
      findsOneWidget,
    );
    expect(find.byType(CameraPreview), findsNothing);
    final capture = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Take selfie'),
    );
    expect(capture.onPressed, isNull);
  });

  testWidgets('the camera screen shows English capture instructions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: AttendanceSelfieCamera(loadCameras: () async => [])),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Remove any glasses.'), findsOneWidget);
    expect(find.textContaining('bright, even lighting'), findsOneWidget);
    expect(find.textContaining('look straight at the camera'), findsOneWidget);
  });
}
