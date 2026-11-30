import 'package:cloud_firestore/cloud_firestore.dart';
import 'gallery_service.dart';

/// Front Page master: four sections (Youth, Women's, Sunday School, Church).
/// Details live in `frontpage/{key}` {title, description, venue}; the photos of
/// each section are the `gallery` docs whose category equals the section key.
class FrontPageService {
  static CollectionReference<Map<String, dynamic>> get col =>
      FirebaseFirestore.instance.collection('frontpage');

  static const keys = ['youth', 'women', 'sunday', 'church'];

  static String label(String key) => GalleryService.labelOf(key);

  static String defaultTitle(String key) =>
      key == 'youth' ? 'Youth Meeting Timings' : '${label(key)} Timings';

  static Future<void> save(String key,
      {required String title, required String description, required String venue}) =>
      col.doc(key).set({
        'title': title,
        'description': description,
        'venue': venue,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
}
