import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'push_stub.dart' if (dart.library.js_interop) 'push_web.dart';

/// Registers this device for phone notifications. The token is saved in
/// fcmTokens/{token}; a Firebase function sends the notifications.
class PushService {
  /// Firebase console -> Project settings -> Cloud Messaging -> Web Push
  /// certificates -> "Key pair".
  static const String vapidKey = 'BDopF_tLY9tGDCGaTYaPNKkxYm1_xCjzsRyqfnnrZCJju1KP48QlwTysEBX0WRYqO-6UGbZ9_Sf3wLPpJMJzJpo';

  /// Silent attempt used at login (does nothing visible if it fails).
  static Future<void> register(String role) async {
    await enable(role);
  }

  /// Asks for permission and saves the token. Returns a short message for the user.
  static Future<String> enable(String role) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'Please sign in first.';
    final r = await registerPushToken(vapidKey);
    if (r == 'DENIED') {
      return 'Notifications are blocked. Allow them in the browser site settings, then try again.';
    }
    if (r.startsWith('ERR:')) return 'Could not turn on notifications: ${r.substring(4)}';
    if (r.isEmpty) return 'Could not get a notification token.';
    try {
      await FirebaseFirestore.instance.collection('fcmTokens').doc(r).set({
        'token': r,
        'role': role,
        'uid': user.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return 'Notifications are ON for this device.';
    } catch (e) {
      return 'Could not save the device: $e';
    }
  }
}
