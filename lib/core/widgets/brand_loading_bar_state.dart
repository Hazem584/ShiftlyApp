import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/brand_loading_bar.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class BrandLoadingBarState extends State<BrandLoadingBar>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(BrandLoadingBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (canRunAmbientAnimation(context)) {
      if (!_ctrl.isAnimating) _ctrl.repeat();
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
    final track = dark ? const Color(0xFF232C4A) : const Color(0xFFE1E5EF);
    final accent = dark ? const Color(0xFFB1A7FF) : const Color(0xFF4338CA);
    return ExcludeSemantics(
      child: SizedBox(
        width: 112,
        height: 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: ColoredBox(
            color: track,
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, _) {
                final animating = _ctrl.isAnimating;
                final progress = Curves.easeInOutCubic.transform(_ctrl.value);
                return Align(
                  alignment: animating
                      ? Alignment(-1.5 + 3.0 * progress, 0)
                      : Alignment.center,
                  child: Container(
                    width: animating ? 38 : 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
