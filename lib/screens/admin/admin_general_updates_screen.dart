import 'package:flutter/material.dart';
import '../../services/general_updates_service.dart';
import '../../theme/app_theme.dart';
import '../event_gallery_screen.dart';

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

  Future<void> _upload() async {
    setState(() { _busy = true; _progress = ''; });
    try {
      final n = await GeneralUpdatesService.pickAndUpload(
          onProgress: (d, t) { if (mounted) setState(() => _progress = 'Uploading $d of $t...'); });
      if (n > 0) _snack('$n photo(s) added');
    } catch (e) {
      _snack('Upload failed: $e', error: true);
    }
    if (mounted) setState(() { _busy = false; _progress = ''; });
  }

  Future<void> _delete(Map<String, dynamic> p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete photo?'),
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
    return Scaffold(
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
                        onTap: () => openPhotoViewer(context, 'General Updates', photos, initial: i),
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: networkPhoto(photos[i]['url'].toString())),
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
