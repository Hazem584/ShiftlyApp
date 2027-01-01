import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/location/captured_selfie.dart';

import 'attendance_selfie_camera.dart';

Future<CapturedSelfie?> showFrontCamera(BuildContext context) {
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
      return Navigator.of(context).push<CapturedSelfie>(
        MaterialPageRoute(builder: (_) => const AttendanceSelfieCamera()),
      );
    default:
      return showDialog<CapturedSelfie>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Front camera unavailable'),
          content: const Text('Use a supported device to take your selfie.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
  }
}
