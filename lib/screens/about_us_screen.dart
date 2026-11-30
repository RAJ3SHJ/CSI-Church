import 'package:flutter/material.dart';
import '../services/pastor_service.dart';
import 'contact_us_screen.dart';
import 'history_screen.dart';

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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF7F1FD), Color(0xFFDCCBF2)]),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.8)),
                boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 8, offset: Offset(0, 5))],
              ),
              child: Row(
                children: [
                  Icon(icon, color: _brinjal, size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(label,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF4A1A7A))),
                  ),
                  const Icon(Icons.chevron_right, color: _brinjal),
                ],
              ),
            ),
          ),
        );

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF5B2C83), Color(0xFF3A1767), Color(0xFF2A0F4D)]),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: Colors.white)),
                      const Expanded(
                        child: Text('About Us',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 130,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2C98A), width: 1.5),
                      image: const DecorationImage(
                          image: AssetImage('assets/images/church.jpg'), fit: BoxFit.contain),
                      color: _brinjal,
                    ),
                  ),
                  item(Icons.menu_book_outlined, 'Our History', () => const HistoryScreen()),
                  item(Icons.track_changes, 'Our Vision & Mission', () => const VisionMissionScreen()),
                  item(Icons.person_outline, 'Pastorate', () => const PastorateScreen()),
                  item(Icons.groups_outlined, 'Our Leadership', () => const ContactUsScreen(title: 'Our Leadership')),
                  item(Icons.perm_camera_mic_outlined, 'Media Support',
                      () => const ContactUsScreen(title: 'Media Support', group: 'media')),
                ],
              ),
            ),
          ),
        ),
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
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FA),
      appBar: AppBar(
        backgroundColor: _brinjal,
        foregroundColor: Colors.white,
        title: const Text('Our Vision & Mission', style: TextStyle(fontSize: 18)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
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
class PastorateScreen extends StatelessWidget {
  const PastorateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FA),
      appBar: AppBar(
        backgroundColor: _brinjal,
        foregroundColor: Colors.white,
        title: const Text('Pastorate', style: TextStyle(fontSize: 18)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: StreamBuilder<List<Pastor>>(
            stream: PastorService.stream(),
            initialData: PastorService.defaults,
            builder: (context, snap) {
              final list = snap.data ?? PastorService.defaults;
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, i) {
                  final p = list[i];
                  final img = p.image;
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 4))],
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
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _brinjal)),
                              if (p.designation.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(p.designation,
                                    style: const TextStyle(fontSize: 9.5, color: Color(0xFF2B1B3F))),
                              ],
                              if (p.specialization.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(p.specialization,
                                    style: const TextStyle(
                                        fontSize: 9, fontStyle: FontStyle.italic, color: Color(0xFF6B5A80))),
                              ],
                            ],
                          ),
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
