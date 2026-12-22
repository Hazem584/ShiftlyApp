import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String normalizeTotpDigits(String raw) {
  final buffer = StringBuffer();
  for (final rune in raw.runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      buffer.writeCharCode(rune);
    } else if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + (rune - 0x0660));
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + (rune - 0x06F0));
    }
  }
  return buffer.toString();
}

String twoFactorErrorMessage(BuildContext context, Object error) {
  if (error is TimeoutException) {
    return context.tr('The request timed out. Please try again.');
  }
  if (error is AuthRetryableFetchException) {
    return context.tr('Check your internet connection and try again.');
  }
  if (error is AuthException) {
    final msg = error.message.toLowerCase();
    final status = int.tryParse(error.statusCode ?? '');
    if (status == 429 || msg.contains('rate') || msg.contains('too many')) {
      return context.tr('Too many attempts. Please wait and try again.');
    }
    if (status != null && status >= 500) {
      return context.tr(
        'Verification service is temporarily unavailable. Please try again.',
      );
    }
    return context.tr('Invalid verification code. Please try again.');
  }
  if (error is DioException || error is ApiException) {
    final parsed = ApiErrorParser.parse(error).message.trim();
    if (parsed.isNotEmpty) return context.tr(parsed);
  }
  return context.tr('Invalid verification code. Please try again.');
}
