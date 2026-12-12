import '../../widgets/purple_page.dart';
import 'package:flutter/material.dart';
import '../../services/front_page_service.dart';
import '../../services/gallery_service.dart';
import '../../theme/app_theme.dart';
import '../event_gallery_screen.dart';

/// Admin master "Front Page": pick one of the four sections, then edit its
/// title, description, venue and photos.
class AdminFrontPageScreen extends StatelessWidget {
  const AdminFrontPageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackdropScaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.navy,
        foregroundColor: AppTheme.white,
        title: const Text('Front Page', style: TextStyle(fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          for (final k in FrontPageService.keys)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.folder_open_outlined, color: Color(0xFF5B2C83)),
                title: Text(FrontPageService.label(k),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Title, description, venue, photos'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => _SectionEditor(sectionKey: k))),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionEditor extends StatefulWidget {
  final String sectionKey;
  const _SectionEditor({required this.sectionKey});

  @override
  State<_SectionEditor> createState() => _SectionEditorState();
}

class _SectionEditorState extends State<_SectionEditor> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _venue = TextEditingController();
  bool _loaded = false;
  bool _busy = false;
  String _progress = '';

  @override
  void initState() {
    super.initState();
    FrontPageService.col.doc(widget.sectionKey).get().then((d) {
      final m = d.data() ?? {};
      _title.text = (m['title'] ?? '').toString();
      _desc.text = (m['description'] ?? '').toString();
      _venue.text = (m['venue'] ?? '').toString();
      if (mounted) setState(() => _loaded = true);
    }).catchError((_) {
      if (mounted) setState(() => _loaded = true);
    });
  }

  void _snack(String m, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(m), backgroundColor: error ? AppTheme.error : AppTheme.success));
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await FrontPageService.save(widget.sectionKey,
          title: _title.text.trim(), description: _desc.text.trim(), venue: _venue.text.trim());
      _snack('Saved');
    } catch (e) {
      _snack('Could not save: $e', error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _upload() async {
    setState(() { _busy = true; _progress = ''; });
    try {
      final n = await GalleryService.pickAndUpload(widget.sectionKey,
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
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      try { await GalleryService.remove(p); } catch (e) { _snack('Could not delete: $e', error: true); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = FrontPageService.label(widget.sectionKey);
    return BackdropScaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.navy,
        foregroundColor: AppTheme.white,
        title: Text(name, style: const TextStyle(fontSize: 18)),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(14),
              children: [
                TextField(
                  controller: _title,
                  decoration: InputDecoration(
                      labelText: 'Title',
                      hintText: FrontPageService.defaultTitle(widget.sectionKey),
                      border: const OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _desc,
                  maxLines: 5,
                  decoration: const InputDecoration(
                      labelText: 'Description', alignLabelWithHint: true, border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _venue,
                  decoration: const InputDecoration(labelText: 'Venue', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _busy ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save details'),
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.navy),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('Photos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _upload,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Add photos'),
                    ),
                    if (_progress.isNotEmpty) Text(_progress),
                  ],
                ),
                const SizedBox(height: 10),
                StreamBuilder(
                  stream: GalleryService.col.snapshots(),
                  builder: (context, snap) {
                    if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                    final photos =
                        GalleryService.inCategory(GalleryService.parse(snap.data!), widget.sectionKey);
                    if (photos.isEmpty) return const Text('No photos yet.');
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 150, crossAxisSpacing: 8, mainAxisSpacing: 8),
                      itemCount: photos.length,
                      itemBuilder: (context, i) => Stack(
                        fit: StackFit.expand,
                        children: [
                          GestureDetector(
                            onTap: () => openPhotoViewer(context, name, photos, initial: i),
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
                const SizedBox(height: 80),
              ],
            ),
    );
  }
}
