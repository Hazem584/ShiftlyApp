import 'dart:async';
import 'dart:convert';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/location/attendance_selfie_photo.dart';
import 'package:shiftly/core/location/captured_selfie.dart';

import 'attendance_selfie_camera.dart';
import 'attendance_selfie_camera_view.dart';
import 'selfie_liveness_helper.dart';

class AttendanceSelfieCameraState extends State<AttendanceSelfieCamera> {
  late final Future<CameraController?> _preview = _openCamera();
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onPause: _closeIfCurrent,
  );
  late final String _livenessPrompt = pickLivenessPrompt();
  CameraController? _camera;
  bool _taking = false;
  String? _error;

  Future<CameraController?> _openCamera() async {
    final cameras = await widget.loadCameras();
    final front = cameras
        .where((c) => c.lensDirection == CameraLensDirection.front)
        .firstOrNull;
    if (front == null || !mounted) return null;
    final cam = _camera = CameraController(
      front,
      ResolutionPreset.low,
      enableAudio: false,
    );
    await cam.initialize();
    return cam;
  }

  void _closeIfCurrent() {
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _capture(CameraController camera) async {
    if (_taking) return;
    setState(() => (_taking = true, _error = null));
    try {
      final first = await readAttendanceSelfieBytes(await camera.takePicture());
      await Future<void>.delayed(const Duration(milliseconds: 750));
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final second = await readAttendanceSelfieBytes(
        await camera.takePicture(),
      );
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      Navigator.of(context).pop(
        CapturedSelfie(
          base64: base64Encode(second),
          livenessVerified: verifyLivenessFrames(first, second),
        ),
      );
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
      livenessPrompt: _livenessPrompt,
      error: snapshot.hasError
          ? 'Could not open the front camera. Check camera access and try again.'
          : _error,
      onCapture: _capture,
    ),
  );
}
