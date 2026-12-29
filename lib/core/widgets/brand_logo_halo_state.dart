import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/brand_logo.dart';
import 'package:shiftly/core/widgets/brand_logo_halo.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class BrandLogoHaloState extends State<BrandLogoHalo>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(BrandLogoHalo oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (canRunAmbientAnimation(context)) {
      if (!_ctrl.isAnimating) _ctrl.repeat(reverse: true);
    } else if (_ctrl.isAnimating || _ctrl.value != 0) {
      _ctrl
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? const Color(0xFFB1A7FF) : const Color(0xFF4338CA);
    final duration = motionDuration(context, 420);
    final begin = duration == Duration.zero ? 1.0 : 0.88;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: begin, end: 1.0),
      duration: duration,
      curve: Curves.easeOutBack,
      builder: (_, entrance, child) {
        final opacity = duration == Duration.zero
            ? 1.0
            : ((entrance - 0.88) / 0.12).clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          alwaysIncludeSemantics: true,
          child: Transform.scale(scale: entrance, child: child),
        );
      },
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, logo) {
          final pulse = Curves.easeInOut.transform(_ctrl.value);
          final ringSize = widget.size * (1.28 + pulse * 0.08);
          final glowAlpha = (dark ? 0.24 : 0.14) + pulse * 0.12;
          return SizedBox.square(
            dimension: widget.size * 1.42,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: ringSize,
                  height: ringSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accent.withValues(alpha: 0.18 + pulse * 0.14),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: glowAlpha),
                        blurRadius: 28 + pulse * 14,
                        spreadRadius: 2 + pulse * 4,
                      ),
                    ],
                  ),
                ),
                logo!,
              ],
            ),
          );
        },
        child: BrandLogo(size: widget.size),
      ),
    );
  }
}
