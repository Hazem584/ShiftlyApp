import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Widget budgetFormTitle(BuildContext context, bool adding) => Row(
  children: [
    Expanded(
      child: Text(
        context.tr(adding ? 'Add expense' : 'Edit expense'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
    ),
    const CloseButton(),
  ],
);
