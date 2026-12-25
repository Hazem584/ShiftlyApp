import 'package:flutter/material.dart';

class SlideActionThumb extends StatelessWidget {
  const SlideActionThumb({
    required this.size,
    required this.enabled,
    required this.busy,
    required this.accent,
    required this.icon,
    super.key,
  });

  final double size;
  final bool enabled;
  final bool busy;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: enabled ? accent : colors.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: busy
          ? Padding(
              padding: const EdgeInsets.all(13),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.onPrimary,
              ),
            )
          : Icon(icon, size: 20, color: colors.onPrimary),
    );
  }
}
