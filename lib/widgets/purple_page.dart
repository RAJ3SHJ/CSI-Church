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
          const Positioned.fill(child: PurpleBackdrop()),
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

/// Soft glowing lavender backdrop with a faint cross, top right (About Us look).
class PurpleBackdrop extends StatelessWidget {
  const PurpleBackdrop({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox.expand(child: CustomPaint(painter: _BackdropPainter()));
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    canvas.drawRect(
        r,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD9BEF5), Color(0xFFEFE4FB), Color(0xFFE3D0F7)],
          ).createShader(r));
    // glow behind the cross
    final c = Offset(s.width * 0.86, s.height * 0.07);
    canvas.drawRect(
        r,
        Paint()
          ..shader = RadialGradient(
            colors: const [Color(0xFFFFFFFF), Color(0x66FFFFFF), Color(0x00FFFFFF)],
            stops: const [0.0, 0.3, 1.0],
          ).createShader(Rect.fromCircle(center: c, radius: s.width * 0.75)));
    // faint cross
    final cp = Paint()..color = const Color(0xFFC9A3EE).withOpacity(0.55);
    final w = s.width * 0.05;
    final h = s.width * 0.22;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: w, height: h), const Radius.circular(3)), cp);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: c.translate(0, -h * 0.12), width: h * 0.62, height: w), const Radius.circular(3)),
        cp);
    // soft swirl
    final sw = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..color = Colors.white.withOpacity(0.35);
    final path = Path()
      ..moveTo(0, s.height * 0.12)
      ..quadraticBezierTo(s.width * 0.3, s.height * 0.02, s.width * 0.55, 0);
    canvas.drawPath(path, sw);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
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

/// Same as Scaffold, but paints the front-page lavender backdrop behind it.
class BackdropScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final bool? resizeToAvoidBottomInset;
  final bool extendBodyBehindAppBar;
  final Widget? drawer;
  final Color? backgroundColor; // ignored: the backdrop is the background
  const BackdropScaffold({
    super.key,
    this.appBar,
    this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.resizeToAvoidBottomInset,
    this.extendBodyBehindAppBar = false,
    this.drawer,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: PurpleBackdrop()),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: appBar,
          body: body,
          bottomNavigationBar: bottomNavigationBar,
          floatingActionButton: floatingActionButton,
          floatingActionButtonLocation: floatingActionButtonLocation,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
          extendBodyBehindAppBar: extendBodyBehindAppBar,
          drawer: drawer,
        ),
      ],
    );
  }
}

/// Deep-purple gradient used for cards/tiles/headers (front-page look).
const BoxDecoration kBrandHeaderDecoration = BoxDecoration(
  gradient: LinearGradient(colors: [
    Color(0xFF4A0288), Color(0xFF430373), Color(0xFF410672), Color(0xFF400674), Color(0xFF3B076C),
  ]),
);

BoxDecoration deepCard({double radius = 16}) => BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: AppTheme.brandGradient,
      ),
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(color: const Color(0xFF3F1D63).withValues(alpha: 0.28), blurRadius: 10, offset: const Offset(0, 4)),
      ],
    );

const Color kGold = Color(0xFFFFC107);
