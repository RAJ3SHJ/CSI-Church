import 'dart:js_interop';

@JS('registerPush')
external JSPromise<JSString> _registerPush(JSString vapidKey);

/// Asks the browser for permission. Returns the device token, or a text
/// starting with "ERR:" / "DENIED" explaining what went wrong.
Future<String> registerPushToken(String vapidKey) async {
  try {
    final r = await _registerPush(vapidKey.toJS).toDart;
    return r.toDart;
  } catch (e) {
    return 'ERR:$e';
  }
}
