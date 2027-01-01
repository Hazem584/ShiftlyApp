import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'attendance_selfie_camera_state.dart';

class AttendanceSelfieCamera extends StatefulWidget {
  const AttendanceSelfieCamera({
    super.key,
    this.loadCameras = availableCameras,
  });

  final Future<List<CameraDescription>> Function() loadCameras;

  @override
  State<AttendanceSelfieCamera> createState() => AttendanceSelfieCameraState();
}
