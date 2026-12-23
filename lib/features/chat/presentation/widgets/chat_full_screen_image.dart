import 'package:flutter/material.dart';
import 'package:shiftly/core/storage/platform_file.dart';
import 'package:shiftly/features/chat/domain/entities/chat_cache_scope.dart';
import 'package:shiftly/features/chat/domain/repositories/chat_media_store.dart';

import 'chat_full_screen_image_state.dart';

class ChatFullScreenImage extends StatefulWidget {
  const ChatFullScreenImage({
    super.key,
    this.url,
    this.file,
    required this.heroTag,
    this.cache,
    this.scope,
    this.saveImage,
  });

  final ChatMediaStore? cache;
  final ChatCacheScope? scope;
  final Uri? url;
  final ChatLocalFile? file;
  final String heroTag;
  final Future<void> Function()? saveImage;

  @override
  State<ChatFullScreenImage> createState() => ChatFullScreenImageState();
}
