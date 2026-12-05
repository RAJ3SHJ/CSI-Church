import 'package:flutter/material.dart';
import '../services/front_page_service.dart';
import '../theme/app_theme.dart';
import 'section_screen.dart';

const _brinjal = Color(0xFF5B2C83);
const _gold = Color(0xFFD9A93B);

const _icons = <String, IconData>{
  'youth': Icons.groups_rounded,
  'women': Icons.face_3_rounded,
  'sunday': Icons.menu_book_rounded,
  'church': Icons.church_outlined,
};

/// Landing page: four icon tiles. Tapping one highlights it and opens its page.
class GallerySection extends StatefulWidget {
  const GallerySection({super.key});

  @override
  State<GallerySection> createState() => _GallerySectionState();
}

class _GallerySectionState extends State<GallerySection> {
  String? _selected;

  Future<void> _open(String key) async {
    setState(() => _selected = key);
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => SectionScreen(sectionKey: key)));
    if (mounted) setState(() => _selected = null);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 16),
      child: Row(
        children: [
          for (final k in FrontPageService.keys) Expanded(child: _tile(k)),
        ],
      ),
    );
  }

  Widget _tile(String key) {
    final sel = _selected == key;
    final label = FrontPageService.label(key);
    return GestureDetector(
      onTap: () => _open(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        height: 104,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: sel
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFA066D0), AppTheme.brandLight])
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppTheme.brandLight, AppTheme.navy, AppTheme.brandDark]),
          border: Border.all(color: sel ? _gold : Colors.white.withOpacity(0.18), width: sel ? 2 : 1),
          boxShadow: [
            BoxShadow(
                color: _brinjal.withOpacity(sel ? 0.45 : 0.2),
                blurRadius: sel ? 10 : 6,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_icons[key], size: 36, color: sel ? Colors.white : const Color(0xFFFFC107)),
            const SizedBox(height: 8),
            Text(label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    height: 1.15,
                    fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}
