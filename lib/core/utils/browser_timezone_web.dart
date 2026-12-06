import 'dart:js_interop';
import 'dart:js_interop_unsafe';

String? readBrowserIanaTimezone() {
  try {
    final intl = globalContext.getProperty<JSObject?>('Intl'.toJS);
    final formatterCtor = intl?.getProperty<JSFunction?>('DateTimeFormat'.toJS);
    final formatter = formatterCtor?.callAsConstructor<JSObject>();
    final options = formatter?.callMethod<JSObject?>('resolvedOptions'.toJS);
    final tz = options?.getProperty<JSString?>('timeZone'.toJS)?.toDart;
    return tz != null && tz.isNotEmpty ? tz : null;
  } catch (_) {
    return null;
  }
}
