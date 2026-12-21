import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

class BusyIndicator extends StatelessWidget {
  const BusyIndicator({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: context.tr('Updating…'),
    excludeSemantics: true,
    child: MediaQuery.disableAnimationsOf(context)
        ? const FittedBox(child: Icon(Icons.hourglass_top_rounded))
        : CircularProgressIndicator(
            strokeWidth: 2,
            color: DefaultTextStyle.of(context).style.color,
          ),
  );
}
