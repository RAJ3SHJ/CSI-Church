import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Full-screen video player with play/pause and a seek bar.
class VideoPlayerScreen extends StatefulWidget {
  final String url;
  final String title;
  const VideoPlayerScreen({super.key, required this.url, this.title = ''});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late final VideoPlayerController _c;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _c.initialize().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      _c.play();
    }).catchError((_) {
      if (mounted) setState(() => _failed = true);
    });
    _c.addListener(() { if (mounted) setState(() {}); });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title, style: const TextStyle(fontSize: 16)),
      ),
      body: Center(
        child: _failed
            ? const Text('Could not play this video.', style: TextStyle(color: Colors.white))
            : !_ready
                ? const CircularProgressIndicator(color: Colors.white)
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AspectRatio(aspectRatio: _c.value.aspectRatio, child: VideoPlayer(_c)),
                      VideoProgressIndicator(_c, allowScrubbing: true,
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                          colors: const VideoProgressColors(playedColor: Color(0xFFFFC107))),
                      IconButton(
                        iconSize: 44,
                        color: Colors.white,
                        icon: Icon(_c.value.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled),
                        onPressed: () => _c.value.isPlaying ? _c.pause() : _c.play(),
                      ),
                    ],
                  ),
      ),
    );
  }
}
