import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../widgets/purple_page.dart';

/// Public contact list (Our Leadership = group 'office', Media Support = 'media').
class ContactUsScreen extends StatelessWidget {
  final String title;
  final String group;
  const ContactUsScreen({super.key, this.title = 'Contact Us', this.group = 'office'});

  static const Color _bg = Color(0xFFEDE4FB);
  static const Color _purple = Color(0xFF5B1A8F);
  static const Color _gold = Color(0xFFFFC107);

  @override
  Widget build(BuildContext context) =>
      PurplePage(title: title, topGap: 40, child: _list());

  Widget _list() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('contacts').snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(child: Text('Could not load contacts right now.'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator(color: _purple));
        }
        final docs = snap.data!.docs.where((x) {
          final g = ((x.data() as Map<String, dynamic>)['group'] ?? 'office').toString();
          return g == group;
        }).toList()
          ..sort((a, b) {
            final ta = (a.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
            final tb = (b.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
            if (ta == null && tb == null) return 0;
            if (ta == null) return 1;
            if (tb == null) return -1;
            return ta.compareTo(tb);
          });
        if (docs.isEmpty) return const Center(child: Text('No contacts added yet.'));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, i) => _card(docs[i].data() as Map<String, dynamic>),
        );
      },
    );
  }

  Widget _card(Map<String, dynamic> d) {
    final photo = (d['photoBase64'] ?? '').toString();
    final desig = (d['designation'] ?? '').toString().trim();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6A1B9A), Color(0xFF4A1285), Color(0xFF3B0F6B)],
        ),
        boxShadow: [
          BoxShadow(color: _purple.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: const Color(0xFF9C4DCC),
              backgroundImage: photo.isEmpty ? null : MemoryImage(base64Decode(photo)),
              child: photo.isEmpty
                  ? const Icon(Icons.person_outline, color: Colors.white, size: 36)
                  : null,
            ),
            const SizedBox(width: 14),
            Container(width: 1, color: Colors.white24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text((d['name'] ?? '').toString(),
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white)),
                  if (desig.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(desig,
                        style: const TextStyle(
                            fontSize: 14, fontStyle: FontStyle.italic, color: Colors.white)),
                  ],
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.phone, color: _gold, size: 22),
                    const SizedBox(width: 8),
                    Flexible(
                      child: SelectableText((d['phone'] ?? '').toString(),
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800, color: _gold)),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

