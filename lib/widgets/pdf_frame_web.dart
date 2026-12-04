import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

final Set<String> _registered = {};

/// Shows a PDF inside the page using Google's viewer, which works on phones
/// (plain PDF embedding does not on Android Chrome and iPhone Safari).
Widget buildPdfFrame(String url) {
  final viewer = 'https://docs.google.com/gview?embedded=true&url=${Uri.encodeComponent(url)}';
  final id = 'pdf-frame-${viewer.hashCode}';
  if (_registered.add(id)) {
    ui_web.platformViewRegistry.registerViewFactory(id, (int _) {
      final f = web.HTMLIFrameElement()
        ..src = viewer
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
      return f;
    });
  }
  return HtmlElementView(viewType: id);
}
