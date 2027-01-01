import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';

const _maxSelfieBytes = 1572864;

Future<Uint8List> readAttendanceSelfieBytes(XFile photo) async {
  final bytes = await photo.readAsBytes().whenComplete(() async {
    try {
      await File(photo.path).delete();
    } on FileSystemException {
      // Temporary-file cleanup must not discard a successful capture.
    }
  });
  if (bytes.isEmpty || bytes.length > _maxSelfieBytes) {
    throw const FormatException('Invalid selfie image size');
  }
  return bytes;
}

Future<String> readAttendanceSelfiePhoto(XFile photo) async =>
    base64Encode(await readAttendanceSelfieBytes(photo));
