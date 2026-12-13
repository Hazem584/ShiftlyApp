import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';

Widget buildTotpManualKey(BuildContext context, String secret) => ListTile(
  contentPadding: EdgeInsets.zero,
  title: SelectableText(
    secret,
    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
  ),
  trailing: IconButton(
    icon: const Icon(Icons.copy_rounded),
    onPressed: () {
      Clipboard.setData(ClipboardData(text: secret));
      ToastService.success(context, message: context.tr('Copied'));
    },
  ),
);
