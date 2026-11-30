import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Public contact list (Our Leadership = group 'office', Media Support = 'media').
class ContactUsScreen extends StatelessWidget {
  final String title;
  final String group;
  const ContactUsScreen({super.key, this.title = 'Contact Us', this.group = 'office'});

  static const Color _bg = Color(0xFFEDE4FB);
  static const Color _purple = Color(0xFF5B1A8F);
  static const Color _gold = Color(0xFFFFC107);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // faded church picture, top right
          Positioned(
            top: 0,
            right: 0,
            child: SizedBox(
              width: 230,
              height: 150,
              child: Stack(children: [
                Opacity(
                  opacity: 0.55,
                  child: Image.asset('assets/images/church.jpg',
                      width: 230, height: 150, fit: BoxFit.cover, alignment: Alignment.topCenter),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [_bg, _bg.withOpacity(0)],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [_bg.withOpacity(0), _bg],
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 10, 16, 12),
                      child: Row(children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: _purple, size: 28),
                        ),
                        Expanded(
                          child: Text(title,
                              style: const TextStyle(
                                  fontSize: 26, fontWeight: FontWeight.w800, color: _purple)),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 40),
                    Expanded(child: _list()),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(left: 0, right: 0, bottom: 0, child: IgnorePointer(child: _Wave())),
        ],
      ),
    );
  }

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

/// Purple wave with a gold edge along the bottom of the page.
class _Wave extends StatelessWidget {
  const _Wave();
  @override
  Widget build(BuildContext context) => const SizedBox(
      height: 70, width: double.infinity, child: CustomPaint(painter: _WavePainter()));
}

class _WavePainter extends CustomPainter {
  const _WavePainter();
  @override
  void paint(Canvas canvas, Size s) {
    Path wave(double off) => Path()
      ..moveTo(0, s.height * (0.35 + off))
      ..quadraticBezierTo(s.width * 0.25, s.height * (0.05 + off), s.width * 0.55, s.height * (0.45 + off))
      ..quadraticBezierTo(s.width * 0.8, s.height * (0.75 + off), s.width, s.height * (0.3 + off))
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(wave(0), Paint()..color = const Color(0xFFD9A93B));
    canvas.drawPath(
        wave(0.07),
        Paint()
          ..shader = const LinearGradient(colors: [Color(0xFF4A1285), Color(0xFF9C4DCC), Color(0xFF4A1285)])
              .createShader(Offset.zero & s));
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
