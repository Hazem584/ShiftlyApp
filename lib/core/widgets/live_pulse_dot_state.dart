import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/live_pulse_dot.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class LivePulseDotState extends State<LivePulseDot>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(LivePulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.active && canRunAmbientAnimation(context)) {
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
    final s = widget.size;
    return SizedBox.square(
      dimension: s * 2,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) {
          final ring = 1 + (_ctrl.value * 0.9);
          final alpha = (1 - _ctrl.value) * 0.45;
          return Stack(
            alignment: Alignment.center,
            children: [
              if (widget.active && _ctrl.isAnimating)
                Transform.scale(
                  scale: ring,
                  child: Container(
                    width: s,
                    height: s,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: alpha),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              Container(
                width: s,
                height: s,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
