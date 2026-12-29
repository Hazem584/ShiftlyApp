import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Widget searchShortcut(BuildContext context, FocusNode focus, Widget child) =>
    CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            focus.requestFocus,
      },
      child: child,
    );
