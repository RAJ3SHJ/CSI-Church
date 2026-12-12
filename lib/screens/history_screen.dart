import 'package:flutter/material.dart';
import '../widgets/purple_page.dart';

/// "Our History": the church history picture, zoomable.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PurplePage(
      title: 'Our History',
      wave: false,
      topGap: 0,
      child: InteractiveViewer(
        minScale: 1,
        maxScale: 5,
        child: Align(
            alignment: Alignment.topCenter,
            child: Image.asset('assets/images/history.jpg', fit: BoxFit.contain, alignment: Alignment.topCenter)),
      ),
    );
  }
}
