import 'pdf_viewer_screen.dart';
import '../services/event_doc_service.dart';
import '../services/event_photo_service.dart';
import 'event_gallery_screen.dart';
import '../services/member_session.dart';
import 'phone_login_screen.dart';
import 'gallery_section.dart';
import 'general_updates_strip.dart';
import 'history_screen.dart';
import 'about_us_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/purple_page.dart';
import 'login_screen.dart';
import 'contact_us_screen.dart';
import 'admin/admin_login_screen.dart';

/// Public landing page: church photo, pastor details, Events and Upcoming Events
/// (managed by admins) in two columns, and Member / Admin login links.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  static const Color _lavender = Color(0xFF5B2C83);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(children: [
        const Positioned.fill(child: PurpleBackdrop()),
        Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: SingleChildScrollView(
            child: Column(
              children: [
                _header(context),
                const GeneralUpdatesStrip(),
                const GallerySection(),
                _twoColumns(),
                const PurpleWave(),
                // Bottom band: About Us + logins with icons
                Container(
                  width: double.infinity,
                  color: _lavender,
                  // extra bottom space on phones with a home-swipe bar (newer iPhones)
                  padding: EdgeInsets.only(top: 12, bottom: 12 + MediaQuery.of(context).padding.bottom),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _bottomBtn(context, Icons.info_outline, 'About Us', () => const AboutUsScreen()),
                      _bottomBtn(context, Icons.person_outline, 'Member Login',
                          () => kPhoneLoginEnabled ? const PhoneLoginScreen() : const LoginScreen()),
                      _bottomBtn(context, Icons.admin_panel_settings_outlined, 'Admin Login', () => const AdminLoginScreen()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ]),
    );
  }

  Widget _bottomBtn(BuildContext context, IconData icon, String label, Widget Function() page) =>
      InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page())),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
        ),
      );


  Widget _twoColumns() {
    return Container(
      width: double.infinity,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _column('Announcements', 'notices', Icons.campaign_outlined, newestFirst: true),
                const SizedBox(height: 22),
                _column('Upcoming Events', 'announcements', Icons.event_available_outlined, newestFirst: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String heading, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.navy, width: 1.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppTheme.navy, size: 22),
              ),
              const SizedBox(width: 12),
              Text(heading,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.navy, letterSpacing: 0.3)),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            width: 90,
            height: 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: const LinearGradient(colors: [Color(0xFFD9A93B), Color(0x00D9A93B)]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _column(String heading, String collection, IconData defaultIcon, {required bool newestFirst}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(heading, defaultIcon),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection(collection).snapshots(),
          builder: (context, snap) {
            if (snap.hasError) {
              return const Text('Could not load right now.',
                  style: TextStyle(fontSize: 11, color: AppTheme.navy));
            }
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.navy))),
              );
            }
            final docs = [...snap.data!.docs]..sort((a, b) {
                final ta = (a.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
                final tb = (b.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
                if (ta == null && tb == null) return 0;
                if (ta == null) return 1;
                if (tb == null) return -1;
                return newestFirst ? tb.compareTo(ta) : ta.compareTo(tb);
              });
            final cards = docs.map((d) {
                final m = d.data() as Map<String, dynamic>;
                final title = (m['title'] ?? '').toString().trim();
                final desc = (m['description'] ?? '').toString().trim();
                final venue = (m['location'] ?? '').toString().trim();
                if (title.isEmpty && desc.isEmpty && venue.isEmpty) return const SizedBox.shrink();
                return _card(context, title, desc, venue, EventPhotoService.photosOf(m), defaultIcon,
                    docUrl: EventDocService.urlOf(m), docTitle: EventDocService.titleOf(m));
              }).toList();
            if (cards.isEmpty) return const SizedBox.shrink();
            return Column(children: cards);
          },
        ),
      ],
    );
  }

  IconData _iconFor(String title, IconData fallback) {
    final t = title.toLowerCase();
    bool has(List<String> k) => k.any(t.contains);
    if (has(['christmas', 'carol', 'nativity', 'advent'])) return Icons.auto_awesome;
    if (has(['sunday school', 'school', 'kids', 'children', 'vbs'])) return Icons.menu_book_outlined;
    if (has(['women', 'ladies', 'mother'])) return Icons.face_3_outlined;
    if (has(['youth', 'young', 'fellowship', 'group'])) return Icons.groups_outlined;
    if (has(['prayer', 'intercession'])) return Icons.volunteer_activism_outlined;
    if (has(['choir', 'music', 'song'])) return Icons.music_note_outlined;
    if (has(['service', 'worship', 'mass', 'communion', 'church'])) return Icons.church_outlined;
    return fallback;
  }

  Widget _tileShell({required VoidCallback onTap, required Widget child}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.25)),
        ),
        child: child,
      ),
    );
  }

  Widget _photoTile(BuildContext context, String title, List<Map<String, dynamic>> photos) {
    return _tileShell(
      onTap: () => openPhotoViewer(context, title, photos),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(width: 42, height: 42, child: networkPhoto(photos.first['url'].toString())),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text('${photos.length} photo${photos.length == 1 ? '' : 's'} ›',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      ]),
    );
  }

  Widget _docTile(BuildContext context, String url, String title) {
    return _tileShell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PdfViewerScreen(url: url, title: title))),
      child: Row(children: [
        const Icon(Icons.picture_as_pdf_outlined, size: 30, color: Color(0xFFFFC107)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      ]),
    );
  }

  Widget _card(BuildContext context, String title, String desc, String venue,
      List<Map<String, dynamic>> photos, IconData fallbackIcon,
      {String docUrl = '', String docTitle = ''}) {
    const ink = Colors.white;
    const gold = Color(0xFFFFC107);
    Widget line(IconData i, String text) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(i, size: 15, color: gold),
              const SizedBox(width: 6),
              Expanded(
                child: Text(text,
                    style: const TextStyle(fontSize: 13, color: Color(0xFFE6D8F6), height: 1.25)),
              ),
            ],
          ),
        );
    final divider = Container(width: 1, margin: const EdgeInsets.symmetric(horizontal: 12), color: Colors.white24);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: photos.isEmpty ? null : () => openPhotoViewer(context, title, photos),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 84),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.brandLight, AppTheme.navy, AppTheme.brandDark],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.18), width: 1),
          boxShadow: const [
            BoxShadow(color: Color(0x44000000), blurRadius: 8, offset: Offset(0, 5)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0x33FFFFFF), Color(0x14FFFFFF)]),
                    boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 3, offset: Offset(0, 2))],
                  ),
                  child: Icon(_iconFor(title, fallbackIcon), size: 30, color: gold),
                ),
              ),
              divider,
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title.isNotEmpty)
                      Text(title,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink)),
                    if (desc.isNotEmpty) line(Icons.schedule, desc),
                    if (venue.isNotEmpty) line(Icons.location_on, 'Venue: $venue'),
                  ],
                ),
              ),
              if (photos.isNotEmpty && docUrl.isEmpty) ...[
                divider,
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(width: 52, height: 52, child: networkPhoto(photos.first['url'].toString())),
                      ),
                      const SizedBox(width: 8),
                      Text('${photos.length} photo${photos.length == 1 ? '' : 's'} ›',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ink)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
            if (docUrl.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  if (photos.isNotEmpty) ...[
                    Expanded(child: _photoTile(context, title, photos)),
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: _docTile(context, docUrl, docTitle)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _logo(String asset) => Container(
        width: 34,
        height: 34,
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: ClipOval(child: Image.asset(asset, fit: BoxFit.contain)),
      );

  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      color: _lavender,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 24, 16, 10),
            // colours sampled from the top edge of the banner so the two blend
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [
                Color(0xFF4A0288), Color(0xFF430373), Color(0xFF410672),
                Color(0xFF400674), Color(0xFF3B076C),
              ]),
            ),
            child: Row(
              children: [
                _logo('assets/images/csi_logo.png'),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'They devoted themselves to the apostles’ teaching and to fellowship, to the breaking of bread and to prayer. - Acts 2:42',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 8.75, fontStyle: FontStyle.italic, height: 1.3),
                  ),
                ),
                const SizedBox(width: 8),
                _logo('assets/images/medak_logo.png'),
              ],
            ),
          ),
          // Header banner: full width, whole picture visible (no crop)
          SizedBox(
            width: double.infinity,
            child: Image.asset('assets/images/banner.jpg', fit: BoxFit.fitWidth),
          ),
        ],
      ),
    );
  }
}
