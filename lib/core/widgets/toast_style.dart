import 'package:flutter/material.dart';
import 'package:shiftly/core/theme/app_palette.dart';

import 'app_toast_widget.dart';

class ToastStyle {
  const ToastStyle({
    required this.icon,
    required this.accent,
    required this.background,
  });

  final IconData icon;
  final Color accent;
  final Color background;

  factory ToastStyle.forType(ToastType type, AppPalette colors) {
    final dark = colors.brightness == Brightness.dark;
    final (icon, accent, lightBackground) = switch (type) {
      ToastType.success => (
        Icons.check_circle_rounded,
        colors.success,
        const Color(0xFFF0FFF6),
      ),
      ToastType.error => (
        Icons.error_rounded,
        colors.error,
        const Color(0xFFFFF3F2),
      ),
      ToastType.warning => (
        Icons.warning_amber_rounded,
        dark ? colors.warning : const Color(0xFF946800),
        const Color(0xFFFFFAE8),
      ),
      ToastType.info => (
        Icons.info_rounded,
        dark ? colors.info : const Color(0xFF087AB0),
        const Color(0xFFF0F9FF),
      ),
    };
    return ToastStyle(
      icon: icon,
      accent: accent,
      background: dark
          ? Color.alphaBlend(accent.withValues(alpha: .12), colors.surface)
          : lightBackground,
    );
  }
}
