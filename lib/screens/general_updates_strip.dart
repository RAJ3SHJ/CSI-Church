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

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted && _n > 1) setState(() => _i = (_i + 1) % _n);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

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
              GestureDetector(
                onTap: () {
                  final cur = photos[idx];
                  if (GeneralUpdatesService.isVideo(cur)) {
                    Navigator.push(context, MaterialPageRoute(
                        builder: (_) => VideoPlayerScreen(
                            url: cur['url'].toString(), title: (cur['title'] ?? '').toString())));
                  } else {
                    final pics = photos.where((p) => !GeneralUpdatesService.isVideo(p)).toList();
                    openPhotoViewer(context, 'General Updates', pics, initial: pics.indexOf(cur));
                  }
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      color: Colors.white,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 700),
                        child: SizedBox.expand(
                          key: ValueKey(photos[idx]['id']),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              GeneralUpdatesService.isVideo(photos[idx])
                                  ? Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        (photos[idx]['thumbUrl'] ?? '').toString().isNotEmpty
                                            ? networkPhoto(photos[idx]['thumbUrl'].toString())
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
                                  : networkPhoto(photos[idx]['url'].toString()),
                              if ((photos[idx]['title'] ?? '').toString().trim().isNotEmpty)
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
                                        photos[idx]['title'].toString().trim(),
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
                          ),
                        ),
                      ),
                    ),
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
