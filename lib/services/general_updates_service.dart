import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_selector/file_selector.dart';
import 'package:image_picker/image_picker.dart';
import 'video_thumb.dart';

/// General Updates: photos shown as a slideshow on the front page.
/// One Firestore doc per item in `generalupdates`: {url, path, createdAt, title?, type?}.
/// type is 'video' for videos (max 100 MB); photos have no type.
/// Files are stored under gallery/general/ (already allowed by Storage rules).
class GeneralUpdatesService {
  static CollectionReference<Map<String, dynamic>> get col =>
      FirebaseFirestore.instance.collection('generalupdates');

  static List<Map<String, dynamic>> parse(QuerySnapshot<Map<String, dynamic>> s) {
    final list = s.docs.map((d) => {...d.data(), 'id': d.id}).toList();
    list.sort((a, b) {
      final ta = a['createdAt'] as Timestamp?;
      final tb = b['createdAt'] as Timestamp?;
      if (ta == null && tb == null) return 0;
      if (ta == null) return -1;
      if (tb == null) return 1;
      return tb.compareTo(ta);
    });
    return list;
  }

  static Future<int> pickAndUpload({String title = '', void Function(int done, int total)? onProgress}) async {
    final files = await ImagePicker()
        .pickMultiImage(maxWidth: 1800, maxHeight: 1800, imageQuality: 80);
    if (files.isEmpty) return 0;
    var done = 0;
    for (final f in files) {
      final bytes = await f.readAsBytes();
      final path = 'gallery/general/${DateTime.now().microsecondsSinceEpoch}_$done.jpg';
      final ref = FirebaseStorage.instance.ref(path);
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      final url = await ref.getDownloadURL();
      await col.add({
        'url': url,
        'path': path,
        'createdAt': FieldValue.serverTimestamp(),
        if (title.trim().isNotEmpty) 'title': title.trim(),
      });
      done++;
      onProgress?.call(done, files.length);
    }
    return done;
  }

  static const int maxVideoBytes = 100 * 1024 * 1024;

  /// Pick one video (max 100 MB) and upload it. Returns an error text, or null when done/cancelled.
  static Future<String?> pickAndUploadVideo({String title = '', void Function(double)? onProgress}) async {
    final f = await openFile(acceptedTypeGroups: [
      const XTypeGroup(label: 'Video', extensions: ['mp4', 'mov', 'webm', 'm4v'],
          mimeTypes: ['video/mp4', 'video/quicktime', 'video/webm'])
    ]);
    if (f == null) return null;
    final size = await f.length();
    if (size > maxVideoBytes) {
      return 'That video is ${(size / 1048576).toStringAsFixed(0)} MB. The limit is 100 MB.';
    }
    final bytes = await f.readAsBytes();
    final name = f.name.toLowerCase();
    final ext = name.endsWith('.webm') ? 'webm' : name.endsWith('.mov') ? 'mov' : 'mp4';
    final ct = ext == 'webm' ? 'video/webm' : ext == 'mov' ? 'video/quicktime' : 'video/mp4';
    final path = 'gallery/general/${DateTime.now().microsecondsSinceEpoch}_v.$ext';
    final ref = FirebaseStorage.instance.ref(path);
    final task = ref.putData(bytes, SettableMetadata(contentType: ct));
    task.snapshotEvents.listen((s) {
      if (s.totalBytes > 0) onProgress?.call(s.bytesTransferred / s.totalBytes);
    });
    await task;
    final url = await ref.getDownloadURL();
    // thumbnail: a frame grabbed from the video (best effort)
    String? thumbUrl, thumbPath;
    try {
      final tb = await videoThumbnail(bytes, ct);
      if (tb != null) {
        thumbPath = 'gallery/general/${DateTime.now().microsecondsSinceEpoch}_thumb.jpg';
        final tr = FirebaseStorage.instance.ref(thumbPath);
        await tr.putData(tb, SettableMetadata(contentType: 'image/jpeg'));
        thumbUrl = await tr.getDownloadURL();
      }
    } catch (_) {
      thumbUrl = null;
      thumbPath = null;
    }
    await col.add({
      'url': url,
      'path': path,
      'type': 'video',
      if (thumbUrl != null) 'thumbUrl': thumbUrl,
      if (thumbPath != null) 'thumbPath': thumbPath,
      'createdAt': FieldValue.serverTimestamp(),
      if (title.trim().isNotEmpty) 'title': title.trim(),
    });
    return null;
  }

  static bool isVideo(Map<String, dynamic> m) => m['type'] == 'video';

  static Future<void> setTitle(String id, String title) =>
      col.doc(id).update({'title': title.trim().isEmpty ? FieldValue.delete() : title.trim()});

  static Future<void> remove(Map<String, dynamic> photo) async {
    try {
      await FirebaseStorage.instance.ref((photo['path'] ?? '').toString()).delete();
    } catch (_) {}
    if ((photo['thumbPath'] ?? '').toString().isNotEmpty) {
      try {
        await FirebaseStorage.instance.ref(photo['thumbPath'].toString()).delete();
      } catch (_) {}
    }
    await col.doc(photo['id'].toString()).delete();
  }
}
