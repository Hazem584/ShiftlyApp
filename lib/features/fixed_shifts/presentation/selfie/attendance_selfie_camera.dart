import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/location/attendance_selfie_photo.dart';

import 'attendance_selfie_camera_view.dart';

class AttendanceSelfieCamera extends StatefulWidget {
  const AttendanceSelfieCamera({
    super.key,
    this.loadCameras = availableCameras,
  });

  final Future<List<CameraDescription>> Function() loadCameras;

  @override
  State<AttendanceSelfieCamera> createState() => _AttendanceSelfieCameraState();
}

class _AttendanceSelfieCameraState extends State<AttendanceSelfieCamera> {
  late final Future<CameraController?> _preview;
  late final AppLifecycleListener _lifecycle;
  CameraController? _camera;
  bool _taking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _preview = _openCamera();
    _lifecycle = AppLifecycleListener(onPause: _closeIfCurrent);
  }

  Future<CameraController?> _openCamera() async {
    final cameras = await widget.loadCameras();
    final front = cameras
        .where((camera) => camera.lensDirection == CameraLensDirection.front)
        .firstOrNull;
    if (front == null || !mounted) return null;
    final camera = _camera = CameraController(
      front,
      ResolutionPreset.low,
      enableAudio: false,
    );
    await camera.initialize();
    return camera;
  }

  void _closeIfCurrent() {
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _capture(CameraController camera) async {
    if (_taking) return;
    setState(() {
      _taking = true;
      _error = null;
    });
    try {
      final selfie = await readAttendanceSelfiePhoto(
        await camera.takePicture(),
      );
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      Navigator.of(context).pop(selfie);
    } catch (_) {
      if (mounted) {
        setState(() {
          _taking = false;
          _error = 'Could not take the selfie. Please try again.';
        });
      }
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    if (_camera case final camera?) unawaited(camera.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<CameraController?>(
    future: _preview,
    builder: (context, snapshot) => AttendanceSelfieCameraView(
      camera: snapshot.data,
      loading: snapshot.connectionState != ConnectionState.done,
      taking: _taking,
      error: snapshot.hasError
          ? 'Could not open the front camera. Check camera access and try again.'
          : _error,
      onCapture: _capture,
    ),
  );
}
