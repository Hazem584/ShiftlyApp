import 'package:flutter/material.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/core/widgets/brand_session_loading.dart';
import 'package:shiftly/core/widgets/role_entrance.dart';

class RoleEntranceState extends State<RoleEntrance> {
  SessionStatus? _shown;
  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(RoleEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final status = widget.status;
    if (status != SessionStatus.authenticatedManager &&
        status != SessionStatus.authenticatedEmployee) {
      _visible = false;
      if (status != SessionStatus.loadingCurrentUser) _shown = null;
      return;
    }
    if (_shown != status) _visible = true;
    _shown = status;
    if (MediaQuery.disableAnimationsOf(context)) _visible = false;
  }

  void _dismiss() => setState(() => _visible = false);

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          excluding: _visible,
          child: ExcludeFocus(excluding: _visible, child: widget.child),
        ),
        if (_visible)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _dismiss,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(_shown),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1150),
              onEnd: _dismiss,
              builder: (_, t, child) => Opacity(
                opacity: 1 - const Interval(.76, 1).transform(t),
                child: child,
              ),
              child: BrandSessionLoading(
                manager: _shown == SessionStatus.authenticatedManager,
              ),
            ),
          ),
      ],
    );
  }
}
