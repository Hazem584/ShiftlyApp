import 'package:flutter/material.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/core/widgets/slide_action_button.dart';
import 'package:shiftly/core/widgets/slide_action_track.dart';

class SlideActionButtonState extends State<SlideActionButton>
    with SingleTickerProviderStateMixin {
  bool get _ready => _progress.value >= 0.7;
  late final _progress = AnimationController(vsync: this);

  bool _cancelled = false;
  bool get _enabled => !widget.busy && widget.onConfirmed != null;

  @override
  void didUpdateWidget(SlideActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.busy && !oldWidget.busy) {
      _finish();
    } else if (!widget.busy && (oldWidget.busy || !_enabled)) {
      _reset();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _reset() {
    _progress.animateBack(
      0,
      duration: motionDuration(context, 280),
      curve: Curves.easeOutCubic,
    );
  }

  TickerFuture _finish() => _progress.animateTo(
    1,
    duration: motionDuration(context, 160),
    curve: Curves.easeOutCubic,
  );

  void _confirm() {
    if (!_enabled) return;
    hapticMedium();
    _finish().then((_) {
      if (mounted && !widget.busy) _reset();
    });
    widget.onConfirmed!();
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return LayoutBuilder(
      builder: (context, constraints) {
        final travel = constraints.maxWidth - SlideActionTrack.height;
        final active = _enabled && travel > 0;
        return Semantics(
          button: true,
          enabled: active,
          label: widget.label,
          excludeSemantics: true,
          onTap: active ? _confirm : null,
          child: Listener(
            onPointerCancel: (_) => _cancelled = true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: active && widget.allowTap ? _confirm : null,
              onHorizontalDragStart: active
                  ? (_) {
                      _cancelled = false;
                      _progress.reset();
                      hapticLight();
                    }
                  : null,
              onHorizontalDragUpdate: active
                  ? (d) => _progress.value += direction * d.delta.dx / travel
                  : null,
              onHorizontalDragEnd: active
                  ? (_) => !_cancelled && _ready ? _confirm() : _reset()
                  : null,
              onHorizontalDragCancel: active ? _reset : null,
              child: AnimatedBuilder(
                animation: _progress,
                builder: (context, _) => SlideActionTrack(
                  action: widget,
                  progress: _progress.value,
                  ready: _ready,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
