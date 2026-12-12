import '../widgets/purple_page.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../widgets/pdf_frame_stub.dart' if (dart.library.js_interop) '../widgets/pdf_frame_web.dart';

/// Reads a PDF inside the app. The back arrow (top left) returns to the page
/// the document was opened from.
class PdfViewerScreen extends StatelessWidget {
  final String url;
  final String title;
  const PdfViewerScreen({super.key, required this.url, required this.title});

  @override
  Widget build(BuildContext context) {
    return BackdropScaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
              child: Row(children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: AppTheme.navy, size: 28),
                ),
                Expanded(
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.navy)),
                ),
                IconButton(
                  tooltip: 'Open in browser',
                  onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new, color: AppTheme.navy),
                ),
              ]),
            ),
            Expanded(child: buildPdfFrame(url)),
          ],
        ),
      ),
    );
  }
}
