import 'package:flutter/material.dart';
import '../services/front_page_service.dart';
import '../services/gallery_service.dart';
import '../theme/app_theme.dart';
import 'event_gallery_screen.dart';

/// Public page for one front-page section: title, description, venue, photos.
class SectionScreen extends StatelessWidget {
  final String sectionKey;
  const SectionScreen({super.key, required this.sectionKey});

  @override
  Widget build(BuildContext context) {
    final name = FrontPageService.label(sectionKey);
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.navy,
        foregroundColor: AppTheme.white,
        title: Text(name, style: const TextStyle(fontSize: 18)),
      ),
      body: StreamBuilder(
        stream: FrontPageService.col.doc(sectionKey).snapshots(),
        builder: (context, snap) {
          final d = snap.data?.data() ?? {};
          final title = (d['title'] ?? '').toString().trim();
          final desc = (d['description'] ?? '').toString().trim();
          final venue = (d['venue'] ?? '').toString().trim();
          return StreamBuilder(
            stream: GalleryService.col.snapshots(),
            builder: (context, gs) {
              final photos = gs.hasData
                  ? GalleryService.inCategory(GalleryService.parse(gs.data!), sectionKey)
                  : <Map<String, dynamic>>[];
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(title.isEmpty ? FrontPageService.defaultTitle(sectionKey) : title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF5B2C83))),
                  const SizedBox(height: 14),
                  if (desc.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.border)),
                      child: Text(desc, style: const TextStyle(fontSize: 15, height: 1.5)),
                    ),
                  if (venue.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.border)),
                      child: Row(children: [
                        const Icon(Icons.location_on_outlined, color: Color(0xFF5B2C83)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(venue,
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
                      ]),
                    ),
                  ],
                  if (desc.isEmpty && venue.isEmpty && photos.isEmpty)
                    const Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: Center(child: Text('Details will be updated soon.'))),
                  if (photos.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 180, crossAxisSpacing: 8, mainAxisSpacing: 8),
                      itemCount: photos.length,
                      itemBuilder: (c, i) => GestureDetector(
                        onTap: () => openPhotoViewer(c, name, photos, initial: i),
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: networkPhoto(photos[i]['url'].toString())),
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}
