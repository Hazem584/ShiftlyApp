import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:shiftly/core/models/employee.dart';

import '../domain/team_directory.dart';

Future<void> exportTeam(List<Employee> people) async {
  await FileSaver.instance.saveFile(
    name: 'team',
    fileExtension: 'csv',
    mimeType: MimeType.custom,
    customMimeType: 'text/csv',
    bytes: Uint8List.fromList(utf8.encode('\uFEFF${teamCsv(people)}')),
  );
}
