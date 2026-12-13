import 'package:supabase_flutter/supabase_flutter.dart';

GoTrueClient? tryTotpClient() {
  try {
    return Supabase.instance.client.auth;
  } catch (_) {
    return null;
  }
}
