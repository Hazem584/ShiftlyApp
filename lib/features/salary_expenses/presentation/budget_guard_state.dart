import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'budget_guard.dart';

class BudgetGuardState extends State<BudgetGuard> with WidgetsBindingObserver {
  Future<void> protect(bool active) async {
    if (!widget.settings.mobile) return;
    try {
      await const MethodChannel('shiftly/budget_privacy')
          .invokeMethod<void>('protect', active);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  final nav = GlobalKey<NavigatorState>();
  late bool locked = widget.settings.locked;
  bool inactive = false, checking = false;
  @override
  void initState() {
    super.initState();
    unawaited(protect(true));
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(protect(false));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      inactive = state != AppLifecycleState.resumed;
      if (!checking &&
          state == AppLifecycleState.paused &&
          widget.settings.locked) {
        locked = true;
      }
    });
  }

  Future<void> unlock() async {
    if (checking) return;
    checking = true;
    final ok = await widget.settings.verify(context.tr('Unlock my budget'));
    checking = false;
    if (mounted && ok) setState(() => locked = false);
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (!locked)
        NavigatorPopHandler<Object?>(
          onPopWithResult: (v) => nav.currentState?.pop(v),
          child: Navigator(
            key: nav,
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => widget.child),
          ),
        ),
      if (inactive || locked)
        Scaffold(
          appBar: AppBar(),
          body: Center(
            child: inactive
                ? const Icon(Icons.lock)
                : FilledButton.icon(
                    onPressed: unlock,
                    icon: const Icon(Icons.lock_open),
                    label: Text(context.tr('Unlock my budget')),
                  ),
          ),
        ),
    ],
  );
}
