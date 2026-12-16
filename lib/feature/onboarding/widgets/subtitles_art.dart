import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../onboarding_style.dart';
import 'art_common.dart';

/// Page 3 — "استوديو الترجمة بالذكاء الاصطناعي"
class SubtitlesArt extends StatelessWidget {
  const SubtitlesArt({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox.fromSize(
        size: kArtSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              left: 30,
              top: 280,
              child: ArtGlow(width: 340, height: 64, color: Ob.purple, opacity: 0.5),
            ),

            // sparkle strokes (top-right)
            const Positioned(
              left: 262,
              top: 4,
              child: SparkBurst(angles: [-82, -46, -10], lengths: [18, 24, 18], size: 80),
            ),

            // video screen
            Positioned(
              left: 4,
              top: 92,
              child: Transform.rotate(
                angle: 0.03,
                child: const VideoCard(width: 276, height: 186, child: _Clip()),
              ),
            ),

            // languages panel
            const Positioned(left: 270, top: 112, child: _LangPanel()),

            // AI badge
            Positioned(
              left: 134,
              top: 16,
              child: Transform.rotate(angle: -0.06, child: const _AiBadge()),
            ),

            // sparkles
            const Positioned(left: 78, top: 22, child: _Star(size: 36)),
            const Positioned(left: 54, top: 62, child: _Star(size: 26)),
            Positioned(
              left: 268,
              top: 70,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Ob.sky,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Ob.sky.withValues(alpha: 0.8), blurRadius: 8)],
                ),
              ),
            ),

            // audio waveform
            const Positioned(left: 58, top: 273, child: _Waveform()),
          ],
        ),
      ),
    );
  }
}

class _Clip extends StatelessWidget {
  const _Clip();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const MountainScene(
          sky: [Color(0xFF3B3A86), Color(0xFF9A5FA0), Color(0xFFE59C94)],
          person: true,
        ),
        const Align(alignment: Alignment(0.22, -0.3), child: PlayDisc(size: 56)),
        Positioned(
          left: 34,
          right: 36,
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xE610192E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'مرحباً، كيف حالك؟',
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
                Text(
                  'Hello, how are you?',
                  style: Ob.latin(14.5, weight: FontWeight.w400, color: Colors.white.withValues(alpha: 0.92)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AiBadge extends StatelessWidget {
  const _AiBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9A93FF), Color(0xFF5560F0)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 2.5),
        boxShadow: [
          BoxShadow(color: Ob.purple.withValues(alpha: 0.65), blurRadius: 34, spreadRadius: 2),
        ],
      ),
      child: Text('AI', style: Ob.latin(50, weight: FontWeight.w800)),
    );
  }
}

class _LangPanel extends StatelessWidget {
  const _LangPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      height: 147,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2646), Color(0xFF0E1630)],
        ),
        border: Border.all(color: Ob.sky.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _LangRow(
            tile: Text(
              'ع',
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.1,
              ),
            ),
          ),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
          _LangRow(tile: Text('EN', style: Ob.latin(21, weight: FontWeight.w800))),
        ],
      ),
    );
  }
}

class _LangRow extends StatelessWidget {
  const _LangRow({required this.tile});

  final Widget tile;

  Widget _bar(double w) => Container(
        width: w,
        height: 8,
        decoration: BoxDecoration(
          color: const Color(0xFF3B4A6B),
          borderRadius: BorderRadius.circular(4),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF111C3A),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Ob.sky.withValues(alpha: 0.8), width: 2),
            boxShadow: [BoxShadow(color: Ob.sky.withValues(alpha: 0.4), blurRadius: 10)],
          ),
          child: tile,
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_bar(44), const SizedBox(height: 8), _bar(32)],
        ),
      ],
    );
  }
}

/// Four-point sparkle.
class _Star extends StatelessWidget {
  const _Star({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _StarPainter());
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final c = w / 2;
    final path = Path()
      ..moveTo(c, 0)
      ..quadraticBezierTo(c, c, w, c)
      ..quadraticBezierTo(c, c, c, w)
      ..quadraticBezierTo(c, c, 0, c)
      ..quadraticBezierTo(c, c, c, 0)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = Ob.purple.withValues(alpha: 0.7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(path, Paint()..color = Ob.purple);
  }

  @override
  bool shouldRepaint(_StarPainter old) => false;
}

class _Waveform extends StatelessWidget {
  const _Waveform();

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size(284, 64), painter: _WavePainter());
}

class _WavePainter extends CustomPainter {
  const _WavePainter();

  static const _heights = <double>[
    6, 10, 16, 12, 22, 16, 30, 22, 38, 28,
    46, 34, 56, 40, 52, 36, 44, 30, 36, 24,
    28, 18, 22, 14, 16, 10, 12, 8, 6,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const barW = 5.0;
    final gap = (size.width - _heights.length * barW) / (_heights.length - 1);
    final cy = size.height / 2;
    final rect = Offset.zero & size;

    final gradient = const LinearGradient(
      colors: [Color(0xFF8B6CFF), Color(0xFF5B9CFF), Color(0xFF8B6CFF)],
    ).createShader(rect);

    final glow = Paint()
      ..shader = gradient
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    final bar = Paint()..shader = gradient;

    for (var i = 0; i < _heights.length; i++) {
      final x = i * (barW + gap);
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x + barW / 2, cy), width: barW, height: _heights[i]),
        const Radius.circular(3),
      );
      canvas.drawRRect(r, glow);
      canvas.drawRRect(r, bar);
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => false;
}
