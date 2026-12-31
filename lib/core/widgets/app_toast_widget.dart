import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';

import 'motion_helpers.dart';
import 'toast_style.dart';

enum ToastType { success, error, warning, info }

class AppToastWidget extends StatelessWidget {
  const AppToastWidget({
    required this.message,
    required this.type,
    this.onClose,
    super.key,
  });

  final String message;
  final ToastType type;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colors = AppPalette.of(context);
    final style = ToastStyle.forType(type, colors);
    return SafeArea(
      minimum: const EdgeInsets.symmetric(horizontal: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: style.background,
          border: Border.all(color: style.accent.withValues(alpha: .22)),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22080414),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(
                  begin: type == ToastType.success ? 0.5 : 1.0,
                  end: 1,
                ),
                duration: motionDuration(context, 360),
                curve: Curves.easeOutBack,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Icon(style.icon, color: style.accent, size: 21),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  message,
                  style: TextStyle(
                    color: colors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
              if (onClose != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onClose,
                  tooltip: context.tr('Dismiss'),
                  color: colors.textSecondary,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
