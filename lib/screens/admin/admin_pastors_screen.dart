import '../../widgets/purple_page.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/pastor_service.dart';
import '../../theme/app_theme.dart';

/// Admin / Super Admin master: pastors (name, designation, specialization, photo).
/// Shown on the front page and on About Us -> Pastorate.
class AdminPastorsScreen extends StatefulWidget {
  /// When set, the edit form for this pastor opens straight away (used by the
  /// Edit button on About Us -> Pastorate); the screen closes after saving.
  final String? editId;
  const AdminPastorsScreen({super.key, this.editId});

  @override
  State<AdminPastorsScreen> createState() => _AdminPastorsScreenState();
}

class _AdminPastorsScreenState extends State<AdminPastorsScreen> {
  @override
  void initState() {
    super.initState();
    final id = widget.editId;
    if (id != null && id.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          final doc = await PastorService.col.doc(id).get();
          if (doc.exists && mounted) await _openForm(doc: doc);
        } catch (_) {}
        if (mounted) Navigator.pop(context);
      });
    }
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: error ? AppTheme.error : AppTheme.success));
  }

  Future<void> _openForm({DocumentSnapshot<Map<String, dynamic>>? doc}) async {
    final existing = doc?.data() ?? {};
    final name = TextEditingController(text: (existing['name'] ?? '').toString());
    final designation = TextEditingController(text: (existing['designation'] ?? '').toString());
    final specialization = TextEditingController(text: (existing['specialization'] ?? '').toString());
    String photo = (existing['photoBase64'] ?? '').toString();
    final formKey = GlobalKey<FormState>();
    bool saving = false;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocal) {
          Future<void> save() async {
            if (!formKey.currentState!.validate()) return;
            setLocal(() => saving = true);
            try {
              final payload = {
                'name': name.text.trim(),
                'designation': designation.text.trim(),
                'specialization': specialization.text.trim(),
                'photoBase64': photo,
              };
              if (doc == null) {
                await PastorService.col.add({...payload, 'createdAt': FieldValue.serverTimestamp()});
              } else {
                await doc.reference.update(payload);
              }
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              _snack(doc == null ? 'Pastor added' : 'Pastor updated');
            } catch (e) {
              setLocal(() => saving = false);
              _snack('Could not save: $e', error: true);
            }
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(doc == null ? 'Add Pastor' : 'Edit Pastor',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.navy)),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: AppTheme.navyLight,
                        backgroundImage: photo.isEmpty ? null : MemoryImage(base64Decode(photo)),
                        child: photo.isEmpty
                            ? const Icon(Icons.person_outline, color: AppTheme.navy, size: 40)
                            : null,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: () async {
                              final x = await ImagePicker().pickImage(
                                  source: ImageSource.gallery,
                                  maxWidth: 360,
                                  maxHeight: 360,
                                  imageQuality: 75);
                              if (x == null) return;
                              final Uint8List bytes = await x.readAsBytes();
                              if (bytes.length > 110 * 1024) {
                                _snack('Photo is too large. Please pick a smaller one.', error: true);
                                return;
                              }
                              setLocal(() => photo = base64Encode(bytes));
                            },
                            icon: const Icon(Icons.photo_camera_outlined, size: 18),
                            label: Text(photo.isEmpty ? 'Add photo' : 'Change photo'),
                          ),
                          if (photo.isNotEmpty)
                            IconButton(
                              onPressed: () => setLocal(() => photo = ''),
                              icon: const Icon(Icons.close, size: 18),
                              tooltip: 'Remove photo',
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: name,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(labelText: 'Name *'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: designation,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                            labelText: 'Designation *', hintText: 'e.g. Presbyter-in-Charge'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Designation is required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: specialization,
                        decoration: const InputDecoration(
                            labelText: 'Specialization (education)', hintText: 'e.g. B.Tech., BD'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(dialogContext),
                child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
              ),
              ElevatedButton(
                onPressed: saving ? null : save,
                style: ElevatedButton.styleFrom(minimumSize: const Size(96, 44)),
                child: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white))
                    : const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
    name.dispose();
    designation.dispose();
    specialization.dispose();
  }

  Future<void> _delete(DocumentSnapshot<Map<String, dynamic>> doc) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete pastor?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        content: Text('"${doc.data()?['name'] ?? ''}" will be removed from the front page and About Us.',
            style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary))),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, minimumSize: const Size(88, 40)),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await doc.reference.delete();
      _snack('Pastor deleted');
    } catch (e) {
      _snack('Could not delete: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackdropScaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.navy,
        foregroundColor: AppTheme.white,
        title: const Text('Pastorate (Master)', style: TextStyle(fontSize: 16)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.navy,
        foregroundColor: AppTheme.white,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Pastor'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: PastorService.col.snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
                child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not load pastors: ${snap.error}', textAlign: TextAlign.center),
            ));
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AppTheme.navy));
          final docs = [...snap.data!.docs]..sort((a, b) {
              final ta = a.data()['createdAt'] as Timestamp?;
              final tb = b.data()['createdAt'] as Timestamp?;
              if (ta == null && tb == null) return 0;
              if (ta == null) return 1;
              if (tb == null) return -1;
              return ta.compareTo(tb);
            });
          if (docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                    'No pastors added yet. The front page is showing the two original pastors.\n\n'
                    'Tap "Add Pastor" to add them here. Once you add the first one, the front page '
                    'shows only the pastors in this list.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.5)),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final d = docs[i].data()!;
              final photo = (d['photoBase64'] ?? '').toString();
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.navyLight,
                      backgroundImage: photo.isEmpty ? null : MemoryImage(base64Decode(photo)),
                      child: photo.isEmpty ? const Icon(Icons.person_outline, color: AppTheme.navy) : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text((d['name'] ?? '').toString(),
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                          if ((d['designation'] ?? '').toString().isNotEmpty)
                            Text(d['designation'].toString(),
                                style: const TextStyle(fontSize: 13, color: AppTheme.navy)),
                          if ((d['specialization'] ?? '').toString().isNotEmpty)
                            Text(d['specialization'].toString(),
                                style: const TextStyle(
                                    fontSize: 12, fontStyle: FontStyle.italic, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openForm(doc: docs[i]),
                      icon: const Icon(Icons.edit_outlined, color: AppTheme.navy),
                      tooltip: 'Edit',
                    ),
                    IconButton(
                      onPressed: () => _delete(docs[i]),
                      icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                      tooltip: 'Delete',
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
