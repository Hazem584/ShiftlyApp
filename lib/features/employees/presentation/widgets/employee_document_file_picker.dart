import 'package:file_selector/file_selector.dart';

typedef PickedDocumentFile = ({List<int> bytes, String name, String mimeType});
const _maxDocumentBytes = 5 * 1024 * 1024;
const _allowedDocumentMimes = {
  'image/jpeg',
  'image/png',
  'image/webp',
  'application/pdf',
};

String? _inferMime(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  return null;
}

Future<PickedDocumentFile?> pickEmployeeDocumentFile() async {
  const group = XTypeGroup(
    label: 'Documents',
    extensions: ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
    mimeTypes: ['image/jpeg', 'image/png', 'image/webp', 'application/pdf'],
  );
  final picked = await openFile(acceptedTypeGroups: [group]);
  if (picked == null) return null;
  if (await picked.length() > _maxDocumentBytes) {
    throw const FormatException('Document must be 5 MB or smaller');
  }
  final rawMime = picked.mimeType?.split(';').first.trim().toLowerCase();
  final mime = rawMime?.isNotEmpty == true ? rawMime : _inferMime(picked.name);
  if (mime == null || !_allowedDocumentMimes.contains(mime)) {
    throw const FormatException('Unsupported document file type');
  }
  final bytes = await picked.readAsBytes();
  if (bytes.isEmpty || bytes.length > _maxDocumentBytes) {
    throw const FormatException('Document must be 5 MB or smaller');
  }
  return (bytes: bytes, name: picked.name, mimeType: mime);
}
