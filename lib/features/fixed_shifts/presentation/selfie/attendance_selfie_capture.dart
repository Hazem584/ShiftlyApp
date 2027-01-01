import 'package:flutter/material.dart';
import 'package:shiftly/core/location/captured_selfie.dart';

import 'attendance_selfie_capture_native.dart'
    if (dart.library.js_interop) 'attendance_selfie_capture_web.dart'
    as platform;

Future<String?> showAttendanceSelfieCamera(BuildContext context) async {
  final captured = await showAttendanceSelfieCapture(context);
  return captured?.base64;
}

Future<CapturedSelfie?> showAttendanceSelfieCapture(BuildContext context) =>
    platform.showFrontCamera(context);
