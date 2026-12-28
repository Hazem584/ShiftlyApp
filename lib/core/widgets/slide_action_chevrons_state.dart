import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/core/widgets/slide_action_chevrons.dart';

class SlideActionChevronsState extends State<SlideActionChevrons>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SlideActionChevrons oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.idle && canRunAmbientAnimation(context)) {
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
    final dx = widget.rtl ? -4.0 : 4.0;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Transform.translate(
        offset: Offset(Curves.easeInOut.transform(_ctrl.value) * dx, 0),
        child: child,
      ),
      child: Icon(
        widget.rtl
            ? Icons.keyboard_double_arrow_left_rounded
            : Icons.keyboard_double_arrow_right_rounded,
        color: widget.accent,
      ),
    );
  }
}
