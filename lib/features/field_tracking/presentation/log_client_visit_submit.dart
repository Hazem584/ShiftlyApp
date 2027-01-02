import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/location/location_reader.dart';
import 'package:shiftly/features/field_tracking/domain/repositories/field_tracking_repository.dart';

Future<bool> submitClientVisit(
  BuildContext context, {
  required String attendanceId,
  required String clientName,
  required String note,
}) async {
  final point = await readDeviceAttendanceLocation(requiredForPunch: true);
  if (point == null || !context.mounted) return false;
  await context.read<FieldTrackingRepository>().recordPoint(
    attendanceId: attendanceId,
    kind: 'VISIT',
    latitude: point.latitude,
    longitude: point.longitude,
    accuracyMeters: point.accuracyMeters?.round(),
    clientName: clientName,
    note: note.isEmpty ? null : note,
  );
  if (!context.mounted) return true;
  Navigator.of(context).pop();
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(context.tr('Client visit logged'))));
  return true;
}
