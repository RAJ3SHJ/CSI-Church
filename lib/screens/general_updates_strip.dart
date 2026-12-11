import 'dart:async';
import 'package:flutter/material.dart';
import '../services/general_updates_service.dart';
import '../theme/app_theme.dart';
import 'event_gallery_screen.dart';
import 'video_player_screen.dart';

/// Front page slideshow of General Updates photos (hidden when there are none).
class GeneralUpdatesStrip extends StatefulWidget {
  const GeneralUpdatesStrip({super.key});

  @override
  State<GeneralUpdatesStrip> createState() => _GeneralUpdatesStripState();
}

class _GeneralUpdatesStripState extends State<GeneralUpdatesStrip> {
  Timer? _t;
  int _i = 0;
  int _n = 0;
  final PageController _pc = PageController();

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted && _n > 1 && _pc.hasClients) {
        final next = (_i + 1) % _n;
        if (next == 0) {
          _pc.jumpToPage(0);
        } else {
          _pc.animateToPage(next, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
        }
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  void _go(int to, int n) {
    if (!_pc.hasClients) return;
    _pc.animateToPage((to + n) % n, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
  }

  Widget _arrow(IconData ic, VoidCallback f) => GestureDetector(
        onTap: f,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: Colors.black.withOpacity(0.35), shape: BoxShape.circle),
          child: Icon(ic, color: Colors.white, size: 28),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: GeneralUpdatesService.col.snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        final photos = GeneralUpdatesService.parse(snap.data!);
        _n = photos.length;
        if (photos.isEmpty) return const SizedBox.shrink();
        final idx = _i % photos.length;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pc,
                        itemCount: photos.length,
                        onPageChanged: (v) => setState(() => _i = v),
                        itemBuilder: (context, k) => GestureDetector(
                          onTap: () {
                            final cur = photos[k];
                            if (GeneralUpdatesService.isVideo(cur)) {
                              Navigator.push(context, MaterialPageRoute(
                                  builder: (_) => VideoPlayerScreen(
                                      url: cur['url'].toString(), title: (cur['title'] ?? '').toString())));
                            } else {
                              final pics = photos.where((p) => !GeneralUpdatesService.isVideo(p)).toList();
                              openPhotoViewer(context, 'General Updates', pics, initial: pics.indexOf(cur));
                            }
                          },
                          child: Container(color: Colors.white, child: Stack(
                            fit: StackFit.expand,
                            children: [
                              GeneralUpdatesService.isVideo(photos[k])
                                  ? Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        (photos[k]['thumbUrl'] ?? '').toString().isNotEmpty
                                            ? networkPhoto(photos[k]['thumbUrl'].toString())
                                            : Container(
                                                decoration: const BoxDecoration(
                                                    gradient: LinearGradient(
                                                        begin: Alignment.topLeft,
                                                        end: Alignment.bottomRight,
                                                        colors: [Color(0xFF7A4BA3), Color(0xFF3F1D63)]))),
                                        const Center(
                                            child: Icon(Icons.play_circle_fill_rounded,
                                                size: 72, color: Color(0xFFFFC107))),
                                      ],
                                    )
                                  : networkPhoto(photos[k]['url'].toString()),
                              if ((photos[k]['title'] ?? '').toString().trim().isNotEmpty)
                                Positioned(
                                  left: 10,
                                  bottom: 10,
                                  right: 10,
                                  child: Align(
                                    alignment: Alignment.bottomLeft,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.72),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        photos[k]['title'].toString().trim(),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF2A0F4D)),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),),
                        ),
                      ),
                      if (photos.length > 1) ...[
                        Positioned(left: 4, top: 0, bottom: 0, child: Center(child: _arrow(Icons.chevron_left_rounded, () => _go(idx - 1, photos.length)))),
                        Positioned(right: 4, top: 0, bottom: 0, child: Center(child: _arrow(Icons.chevron_right_rounded, () => _go(idx + 1, photos.length)))),
                      ],
                    ],
                  ),
                ),
              ),
              if (photos.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var k = 0; k < photos.length && k < 12; k++)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: k == idx ? const Color(0xFF5B2C83) : const Color(0xFFCDB9E3)),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
