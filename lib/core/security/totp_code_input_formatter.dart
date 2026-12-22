import 'package:flutter/services.dart';
import 'package:shiftly/core/security/totp_error_message.dart';

class TotpCodeInputFormatter extends TextInputFormatter {
  const TotpCodeInputFormatter();

  static const int maxDigits = 6;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final oldDigits = normalizeTotpDigits(oldValue.text);
    final digits = normalizeTotpDigits(newValue.text);
    final String limited;
    if (digits.length <= maxDigits) {
      limited = digits;
    } else if (oldDigits.length == maxDigits &&
        oldValue.selection.isCollapsed &&
        digits.startsWith(oldDigits)) {
      limited = oldDigits;
    } else {
      limited = digits.substring(0, maxDigits);
    }
    return TextEditingValue(
      text: limited,
      selection: TextSelection.collapsed(offset: limited.length),
      composing: TextRange.empty,
    );
  }
}
