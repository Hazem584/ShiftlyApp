import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/security/totp_code_input_formatter.dart';

Widget buildTotpCodeField(
  BuildContext context, {
  required TextEditingController controller,
  Key? fieldKey,
  FocusNode? focusNode,
  bool autofocus = false,
  bool enabled = true,
  String? error,
  ValueChanged<String>? onChanged,
  VoidCallback? onSubmitted,
}) => ValueListenableBuilder<TextEditingValue>(
  valueListenable: controller,
  builder: (context, value, _) => TextField(
    key: fieldKey,
    controller: controller,
    focusNode: focusNode,
    autofocus: autofocus,
    enabled: enabled,
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.done,
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.center,
    autocorrect: false,
    enableSuggestions: false,
    enableIMEPersonalizedLearning: false,
    spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
    smartDashesType: SmartDashesType.disabled,
    smartQuotesType: SmartQuotesType.disabled,
    inputFormatters: const [TotpCodeInputFormatter()],
    onChanged: onChanged,
    onSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
    decoration: InputDecoration(
      labelText: context.tr('6-digit verification code'),
      hintText: '000000',
      errorText: error,
      errorMaxLines: 2,
      counterText: '${value.text.length}/6',
      suffixIcon: value.text.isEmpty
          ? null
          : IconButton(
              key: const Key('totp-clear-button'),
              onPressed: enabled
                  ? () {
                      controller.value = TextEditingValue.empty;
                      onChanged?.call('');
                    }
                  : null,
              icon: const Icon(Icons.close),
            ),
    ),
  ),
);
