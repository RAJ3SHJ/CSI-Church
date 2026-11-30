import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// A pastor shown on the front page and on About Us -> Pastorate.
/// Managed by admins in the `pastors` collection. Until the first pastor is
/// added there, the two original pastors are shown so nothing disappears.
class Pastor {
  final String id;
  final String name;
  final String designation;
  final String specialization;
  final String photoBase64;
  final String asset;
  const Pastor({
    this.id = '',
    required this.name,
    required this.designation,
    this.specialization = '',
    this.photoBase64 = '',
    this.asset = '',
  });

  ImageProvider? get image {
    if (photoBase64.isNotEmpty) return MemoryImage(base64Decode(photoBase64));
    if (asset.isNotEmpty) return AssetImage(asset);
    return null;
  }
}

class PastorService {
  static const defaults = <Pastor>[
    Pastor(
        name: 'Rev. M. George Ebenezer Raju',
        designation: 'Presbyter-in-Charge & Chairman, MDCC',
        asset: 'assets/images/pastor.jpg'),
    Pastor(
        name: 'Rev. B. Sudheer Kumar',
        designation: 'Asst. Presbyter Sangareddy',
        asset: 'assets/images/pastor2.jpg'),
  ];

  static CollectionReference<Map<String, dynamic>> get col =>
      FirebaseFirestore.instance.collection('pastors');

  static List<Pastor> parse(QuerySnapshot<Map<String, dynamic>> snap) {
    final docs = [...snap.docs]..sort((a, b) {
        final ta = a.data()['createdAt'] as Timestamp?;
        final tb = b.data()['createdAt'] as Timestamp?;
        if (ta == null && tb == null) return 0;
        if (ta == null) return 1;
        if (tb == null) return -1;
        return ta.compareTo(tb);
      });
    final list = docs
        .map((d) => Pastor(
              id: d.id,
              name: (d.data()['name'] ?? '').toString(),
              designation: (d.data()['designation'] ?? '').toString(),
              specialization: (d.data()['specialization'] ?? '').toString(),
              photoBase64: (d.data()['photoBase64'] ?? '').toString(),
            ))
        .where((p) => p.name.trim().isNotEmpty)
        .toList();
    return list.isEmpty ? defaults : list;
  }

  /// Live list for display (falls back to the defaults on error or when empty).
  static Stream<List<Pastor>> stream() => col.snapshots().map(parse);
}
