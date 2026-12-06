import '../theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/pastor_service.dart';
import 'admin/admin_pastors_screen.dart';
import 'contact_us_screen.dart';
import 'history_screen.dart';
import '../widgets/purple_page.dart';
import 'package:url_launcher/url_launcher.dart';

const _brinjal = Color(0xFF5B2C83);

/// About Us: Our History, Vision & Mission, Pastorate, Our Leadership.
class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, Widget Function() page) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page())),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppTheme.brandGradient),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: _brinjal.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  Icon(icon, color: const Color(0xFFFFC107), size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(label,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
            ),
          ),
        );

    return PurplePage(
      title: 'About Us',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 60),
        children: [
          item(Icons.menu_book_outlined, 'Our History', () => const HistoryScreen()),
          item(Icons.track_changes, 'Our Vision & Mission', () => const VisionMissionScreen()),
          item(Icons.person_outline, 'Pastorate', () => const PastorateScreen()),
          item(Icons.groups_outlined, 'Our Leadership', () => const ContactUsScreen(title: 'Our Leadership')),
          item(Icons.perm_camera_mic_outlined, 'Media Support',
              () => const ContactUsScreen(title: 'Media Support', group: 'media')),
          item(Icons.privacy_tip_outlined, 'Privacy Policy', () => const PrivacyPolicyScreen()),
        ],
      ),
    );
  }
}

/// Our Vision & Mission (fixed text).
class VisionMissionScreen extends StatelessWidget {
  const VisionMissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget heading(String t) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text(t, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _brinjal)),
        );
    Widget para(String t) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(t, style: const TextStyle(fontSize: 15, height: 1.5, color: Color(0xFF2B1B3F))),
        );
    Widget bullet(String t) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                  padding: EdgeInsets.only(top: 6, right: 10),
                  child: Icon(Icons.circle, size: 7, color: _brinjal)),
              Expanded(child: Text(t, style: const TextStyle(fontSize: 15, height: 1.45, color: Color(0xFF2B1B3F)))),
            ],
          ),
        );
    return PurplePage(
      title: 'Our Vision & Mission',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 70),
            children: [
              heading('Our Vision'),
              para('To be a united, Christ-centred church family in Sangareddy where every person '
                  'comes to know the love of God, grows in faith, and serves the community with '
                  'humility, compassion and hope.'),
              para('"That they all may be one." (John 17:21)'),
              heading('Our Mission'),
              bullet('To worship God together and proclaim the Gospel of Jesus Christ in word and deed.'),
              bullet('To nurture every generation in the Word of God through Sunday School, youth, '
                  'women’s fellowship and regular worship.'),
              bullet('To care for the poor, the sick, the lonely and the needy, and to stand with '
                  'families in times of joy and sorrow.'),
              bullet('To pray for one another and to build a loving fellowship that welcomes everyone.'),
              bullet('To serve the wider community through education, health and acts of service, '
                  'as part of the Diocese of Medak and the Church of South India.'),
              bullet('To raise faithful leaders and to use our gifts, time and resources wisely '
                  'for the glory of God.'),
              heading('Our Values'),
              bullet('Faith in Christ and the authority of Scripture'),
              bullet('Unity and fellowship'),
              bullet('Compassion and service'),
              bullet('Integrity and accountability'),
              bullet('Prayer and thanksgiving'),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pastorate: pastors managed by admins (name, designation, specialization, photo).
class PastorateScreen extends StatefulWidget {
  const PastorateScreen({super.key});

  @override
  State<PastorateScreen> createState() => _PastorateScreenState();
}

class _PastorateScreenState extends State<PastorateScreen> {
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    final u = FirebaseAuth.instance.currentUser;
    if (u != null) {
      FirebaseFirestore.instance.collection('admins').doc(u.uid).get().then((d) {
        if (mounted && d.exists) setState(() => _isAdmin = true);
      }).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return PurplePage(
      title: 'Pastorate',
      topGap: 30,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: StreamBuilder<List<Pastor>>(
            stream: PastorService.stream(),
            initialData: PastorService.defaults,
            builder: (context, snap) {
              final list = snap.data ?? PastorService.defaults;
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 70),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, i) {
                  final p = list[i];
                  final img = p.image;
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: AppTheme.brandGradient),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: _brinjal.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 4))],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: const Color(0xFFF0E8F7),
                          backgroundImage: img,
                          child: img == null ? const Icon(Icons.person, color: _brinjal, size: 38) : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                              if (p.designation.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(p.designation,
                                    style: const TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.white)),
                              ],
                              if (p.specialization.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(p.specialization,
                                    style: const TextStyle(
                                        fontSize: 9.5, color: Color(0xFFFFC107))),
                              ],
                            ],
                          ),
                        ),
                        if (_isAdmin && p.id.isNotEmpty)
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit_outlined, color: Color(0xFFFFC107)),
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => AdminPastorsScreen(editId: p.id))),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}


/// Short privacy note with a link to the full policy page.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 15, height: 1.5, color: Color(0xFF2A0F4D));
    return PurplePage(
      title: 'Privacy Policy',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 60),
        children: [
          const Text(
              'We collect only what the church needs to run its membership: your name, phone number, '
              'email, address and family details, your subscription and giving records, and prayer '
              'requests you submit. Member records are not public: only authorised church administrators '
              'and you can see them. We do not sell your information or show advertising.',
              style: style),
          const SizedBox(height: 14),
          const Text(
              'To ask for your information to be corrected or deleted, email the address in the full policy.',
              style: style),
          const SizedBox(height: 22),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: AppTheme.navy, padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: () => launchUrl(Uri.parse('https://raj3shj.github.io/CSI-Church/privacy.html'),
                mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Read the full privacy policy'),
          ),
        ],
      ),
    );
  }
}
