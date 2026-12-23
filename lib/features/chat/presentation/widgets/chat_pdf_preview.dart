import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'chat_pdf_preview_state.dart';

class ChatPdfPreview extends StatefulWidget {
  const ChatPdfPreview({required this.bytes, super.key});
  final Uint8List bytes;
  @override
  State<ChatPdfPreview> createState() => ChatPdfPreviewState();
}
