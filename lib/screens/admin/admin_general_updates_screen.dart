import '../../widgets/purple_page.dart';
import 'package:flutter/material.dart';
import '../../services/general_updates_service.dart';
import '../../theme/app_theme.dart';
import '../event_gallery_screen.dart';
import '../video_player_screen.dart';

/// Admin master: add many photos at once to the front-page General Updates slideshow.
class AdminGeneralUpdatesScreen extends StatefulWidget {
  const AdminGeneralUpdatesScreen({super.key});

  @override
  State<AdminGeneralUpdatesScreen> createState() => _AdminGeneralUpdatesScreenState();
}

class _AdminGeneralUpdatesScreenState extends State<AdminGeneralUpdatesScreen> {
  bool _busy = false;
  String _progress = '';

  void _snack(String m, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(m), backgroundColor: error ? AppTheme.error : AppTheme.success));
  }

  Future<String?> _askTitle({String initial = '', bool forNew = true, bool video = false}) {
    final c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(forNew ? (video ? 'Video title (optional)' : 'Photo title (optional)') : 'Edit title'),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLength: 80,
          decoration: InputDecoration(
              hintText: video ? 'Shown on the video' : 'Shown on the photo',
              helperText: forNew ? (video ? 'Applies to the video you pick next. Leave empty for none.' : 'Applies to all photos you pick next. Leave empty for none.') : 'Leave empty to remove the title.'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text),
              style: FilledButton.styleFrom(backgroundColor: AppTheme.navy),
              child: Text(forNew ? (video ? 'Choose video' : 'Choose photos') : 'Save')),
        ],
      ),
    );
  }

  Future<void> _editTitle(Map<String, dynamic> p) async {
    final t = await _askTitle(initial: (p['title'] ?? '').toString(), forNew: false);
    if (t == null) return;
    try { await GeneralUpdatesService.setTitle(p['id'].toString(), t); }
    catch (e) { _snack('Could not save: $e', error: true); }
  }

  Future<void> _upload() async {
    final title = await _askTitle();
    if (title == null) return;
    setState(() { _busy = true; _progress = ''; });
    try {
      final n = await GeneralUpdatesService.pickAndUpload(
          title: title,
          onProgress: (d, t) { if (mounted) setState(() => _progress = 'Uploading $d of $t...'); });
      if (n > 0) _snack('$n photo(s) added');
    } catch (e) {
      _snack('Upload failed: $e', error: true);
    }
    if (mounted) setState(() { _busy = false; _progress = ''; });
  }

  Future<void> _uploadVideo() async {
    final title = await _askTitle(video: true);
    if (title == null) return;
    setState(() { _busy = true; _progress = 'Choose a video (max 100 MB)...'; });
    try {
      final err = await GeneralUpdatesService.pickAndUploadVideo(
          title: title,
          onProgress: (p) { if (mounted) setState(() => _progress = 'Uploading video ${(p * 100).toStringAsFixed(0)}%'); });
      if (err != null) {
        _snack(err, error: true);
      } else if (_progress.startsWith('Uploading')) {
        _snack('Video added');
      }
    } catch (e) {
      _snack('Upload failed: $e', error: true);
    }
    if (mounted) setState(() { _busy = false; _progress = ''; });
  }

  Future<void> _delete(Map<String, dynamic> p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this item?'),
        content: const Text('This removes it from the front page.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      try { await GeneralUpdatesService.remove(p); } catch (e) { _snack('Could not delete: $e', error: true); }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackdropScaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.navy,
        foregroundColor: AppTheme.white,
        title: const Text('General Updates', style: TextStyle(fontSize: 18)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _upload,
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: Text(_busy ? 'Uploading...' : 'Add photos'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : _upload,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Add photos'),
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.navy),
                ),
                FilledButton.icon(
                  onPressed: _busy ? null : _uploadVideo,
                  icon: const Icon(Icons.videocam_outlined),
                  label: const Text('Add video'),
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.navy),
                ),
                const Text('Video limit: 100 MB', style: TextStyle(fontSize: 12)),
                if (_progress.isNotEmpty) Text(_progress),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: GeneralUpdatesService.col.snapshots(),
              builder: (context, snap) {
                if (snap.hasError) return const Center(child: Text('Could not load photos.'));
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final photos = GeneralUpdatesService.parse(snap.data!);
                if (photos.isEmpty) return const Center(child: Text('No photos yet.'));
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 90),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 150, crossAxisSpacing: 8, mainAxisSpacing: 8),
                  itemCount: photos.length,
                  itemBuilder: (context, i) => Stack(
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (GeneralUpdatesService.isVideo(photos[i])) {
                            Navigator.push(context, MaterialPageRoute(
                                builder: (_) => VideoPlayerScreen(
                                    url: photos[i]['url'].toString(),
                                    title: (photos[i]['title'] ?? '').toString())));
                          } else {
                            final pics = photos.where((p) => !GeneralUpdatesService.isVideo(p)).toList();
                            openPhotoViewer(context, 'General Updates', pics, initial: pics.indexOf(photos[i]));
                          }
                        },
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: GeneralUpdatesService.isVideo(photos[i])
                                ? Stack(fit: StackFit.expand, children: [
                                    (photos[i]['thumbUrl'] ?? '').toString().isNotEmpty
                                        ? networkPhoto(photos[i]['thumbUrl'].toString())
                                        : Container(color: const Color(0xFF3F1D63)),
                                    const Center(
                                        child: Icon(Icons.play_circle_fill_rounded,
                                            size: 44, color: Color(0xFFFFC107))),
                                  ])
                                : networkPhoto(photos[i]['url'].toString())),
                      ),
                      if ((photos[i]['title'] ?? '').toString().isNotEmpty)
                        Positioned(
                          left: 4, right: 4, bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            color: Colors.white70,
                            child: Text(photos[i]['title'].toString(),
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 10, color: Color(0xFF2A0F4D))),
                          ),
                        ),
                      Positioned(
                        top: 4, left: 4,
                        child: InkWell(
                          onTap: () => _editTitle(photos[i]),
                          child: const CircleAvatar(
                              radius: 13, backgroundColor: Colors.black54,
                              child: Icon(Icons.edit_outlined, size: 15, color: Colors.white)),
                        ),
                      ),
                      Positioned(
                        top: 4, right: 4,
                        child: InkWell(
                          onTap: () => _delete(photos[i]),
                          child: const CircleAvatar(
                              radius: 13, backgroundColor: Colors.black54,
                              child: Icon(Icons.delete_outline, size: 16, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
