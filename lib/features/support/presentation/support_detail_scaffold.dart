import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/settings/presentation/communication_appearance.dart';

Widget supportDetailScaffold(VoidCallback refresh, WidgetBuilder content) =>
    CommunicationAppearance(
      child: Builder(
        builder: (c) => Scaffold(
          appBar: AppBar(
            title: Text(c.tr('Support report')),
            actions: [
              IconButton(
                onPressed: refresh,
                icon: const Icon(Icons.refresh),
                tooltip: c.tr('Refresh'),
              ),
            ],
          ),
          body: content(c),
        ),
      ),
    );

Timer pollVisibleSupportTicket(BuildContext context, VoidCallback refresh) =>
    Timer.periodic(const Duration(seconds: 20), (_) {
      if (!context.mounted) return;
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      if (ModalRoute.of(context)?.isCurrent == false) return;
      if (TickerMode.valuesOf(context).enabled) refresh();
    });
