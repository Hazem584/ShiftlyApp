import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/breaks/application/shift_break_controller.dart';

import 'employee_break_panel.dart';
import 'employee_break_panel_content.dart';
import 'employee_confirm_break.dart';

class EmployeeBreakPanelState extends State<EmployeeBreakPanel> {
  ShiftBreakController? _breaks;
  Timer? _ticker;
  bool _wasRunning = false, _couldStart = false;
  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !TickerMode.valuesOf(context).enabled) return;
      final b = _breaks;
      if (b != null &&
          (b.running || _wasRunning || b.canStart != _couldStart)) {
        setState(() {});
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = context.read<ShiftBreakController?>();
    if (next != _breaks) {
      _breaks?.removeListener(_changed);
      _breaks = next;
      _breaks?.addListener(_changed);
    }
    _restore();
  }

  @override
  void didUpdateWidget(covariant EmployeeBreakPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _restore();
  }

  void _restore() {
    _breaks?.restore(
      widget.attendance.id,
      policy: widget.attendance.breakState,
      arabic: Localizations.localeOf(context).languageCode == 'ar',
    );
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _breaks?.removeListener(_changed);
    super.dispose();
  }

  Future<void> _toggle() async {
    final b = _breaks;
    if (!widget.enabled || b == null || b.busy) return;
    if (b.running) return b.end();
    if (!b.canStart) return;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final id = widget.attendance.id;
    final ok = await confirmBreak(context, b.availableSeconds, arabic);
    if (ok &&
        mounted &&
        widget.enabled &&
        b.attendance == id &&
        widget.attendance.id == id &&
        b.canStart) {
      await b.start(arabic: arabic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = _breaks;
    if (b == null) return const SizedBox.shrink();
    _wasRunning = b.running;
    _couldStart = b.canStart;
    return EmployeeBreakPanelContent(
      breaks: b,
      attendance: widget.attendance,
      timezone: widget.timezone,
      enabled: widget.enabled,
      onToggle: _toggle,
    );
  }
}
