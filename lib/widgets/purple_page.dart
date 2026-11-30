import '../theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Shared page look (same as Our Leadership): lavender background, faded church
/// picture top right, large left-aligned purple title with a back arrow, and a
/// purple wave along the bottom.
class PurplePage extends StatelessWidget {
  final String title;
  final Widget child;
  final bool wave;
  final double topGap;
  const PurplePage(
      {super.key, required this.title, required this.child, this.wave = true, this.topGap = 12});

  static const Color bg = Color(0xFFEDE4FB);
  static const Color purple = AppTheme.navy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: SizedBox(
              width: 230,
              height: 150,
              child: Stack(children: [
                Opacity(
                  opacity: 0.55,
                  child: Image.asset('assets/images/church.jpg',
                      width: 230, height: 150, fit: BoxFit.cover, alignment: Alignment.topCenter),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [bg, bg.withOpacity(0)]),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [bg.withOpacity(0), bg]),
                    ),
                  ),
                ),
              ]),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 10, 16, 12),
                      child: Row(children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: purple, size: 28),
                        ),
                        Expanded(
                          child: Text(title,
                              style: const TextStyle(
                                  fontSize: 26, fontWeight: FontWeight.w800, color: purple)),
                        ),
                      ]),
                    ),
                    SizedBox(height: topGap),
                    Expanded(child: child),
                    if (wave) const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          if (wave) const Positioned(left: 0, right: 0, bottom: 0, child: IgnorePointer(child: PurpleWave())),
        ],
      ),
    );
  }
}

/// Purple wave with a gold edge along the bottom of the page.
class PurpleWave extends StatelessWidget {
  const PurpleWave();
  @override
  Widget build(BuildContext context) => const SizedBox(
      height: 70, width: double.infinity, child: CustomPaint(painter: PurpleWavePainter()));
}

class PurpleWavePainter extends CustomPainter {
  const PurpleWavePainter();
  @override
  void paint(Canvas canvas, Size s) {
    Path wave(double off) => Path()
      ..moveTo(0, s.height * (0.35 + off))
      ..quadraticBezierTo(s.width * 0.25, s.height * (0.05 + off), s.width * 0.55, s.height * (0.45 + off))
      ..quadraticBezierTo(s.width * 0.8, s.height * (0.75 + off), s.width, s.height * (0.3 + off))
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(wave(0), Paint()..color = const Color(0xFFD9A93B));
    canvas.drawPath(
        wave(0.07),
        Paint()
          ..shader = LinearGradient(colors: [AppTheme.navy, AppTheme.brandLight, AppTheme.navy])
              .createShader(Offset.zero & s));
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
