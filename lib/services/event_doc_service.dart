import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// One PDF document per announcement/event, stored in Firebase Storage under
/// events/ and referenced on the item as docTitle, docUrl, docPath.
class EventDocService {
  static String urlOf(Map<String, dynamic> d) => (d['docUrl'] ?? '').toString();
  static String titleOf(Map<String, dynamic> d) {
    final t = (d['docTitle'] ?? '').toString().trim();
    return t.isEmpty ? 'Document' : t;
  }

  static Future<void> upload(DocumentReference<Map<String, dynamic>> ref,
      Uint8List bytes, String title) async {
    final snap = await ref.get();
    final old = (snap.data()?['docPath'] ?? '').toString();
    final path =
        'events/${ref.parent.id}_${ref.id}/doc_${DateTime.now().microsecondsSinceEpoch}.pdf';
    final sref = FirebaseStorage.instance.ref(path);
    await sref.putData(bytes, SettableMetadata(contentType: 'application/pdf'));
    final url = await sref.getDownloadURL();
    await ref.update({'docTitle': title, 'docUrl': url, 'docPath': path});
    if (old.isNotEmpty) {
      try { await FirebaseStorage.instance.ref(old).delete(); } catch (_) {}
    }
  }

  static Future<void> setTitle(DocumentReference<Map<String, dynamic>> ref, String title) =>
      ref.update({'docTitle': title});

  static Future<void> remove(DocumentReference<Map<String, dynamic>> ref) async {
    final snap = await ref.get();
    final old = (snap.data()?['docPath'] ?? '').toString();
    await ref.update({
      'docTitle': FieldValue.delete(),
      'docUrl': FieldValue.delete(),
      'docPath': FieldValue.delete(),
    });
    if (old.isNotEmpty) {
      try { await FirebaseStorage.instance.ref(old).delete(); } catch (_) {}
    }
  }
}
