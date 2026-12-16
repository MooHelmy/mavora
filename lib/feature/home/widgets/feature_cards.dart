import 'package:flutter/material.dart';

import '../home_style.dart';

/// The three big cards: تحميل الوسائط / تحويل الفيديو والصوت / إنشاء الترجمة.
/// In RTL the first one is on the right.
class FeatureCards extends StatelessWidget {
  const FeatureCards({
    super.key,
    this.onDownload,
    this.onConvert,
    this.onSubtitles,
  });

  final VoidCallback? onDownload;
  final VoidCallback? onConvert;
  final VoidCallback? onSubtitles;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 157,
      child: Row(
        children: [
          Expanded(
            child: _FeatureCard(
              title: 'تحميل الوسائط',
              onTap: onDownload,
              cardColors: const [Color(0xFF16356A), Color(0xFF0D1D40)],
              border: const Color(0xFF28508F),
              wave: const Color(0xFF2A6BD6),
              tileColors: const [Color(0xFF3A9BFF), Color(0xFF1457E6)],
              icon: const Icon(Icons.save_alt_rounded, color: Colors.white, size: 30),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _FeatureCard(
              title: 'تحويل الفيديو والصوت',
              onTap: onConvert,
              cardColors: const [Color(0xFF145564), Color(0xFF0B2B3B)],
              border: const Color(0xFF1F7078),
              wave: const Color(0xFF1FB3A6),
              tileColors: const [Color(0xFF27D2BE), Color(0xFF0E9C94)],
              icon: const Icon(Icons.sync_rounded, color: Colors.white, size: 32),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _FeatureCard(
              title: 'إنشاء الترجمة بالذكاء الاصطناعي',
              onTap: onSubtitles,
              cardColors: const [Color(0xFF3F2D82), Color(0xFF1B1741)],
              border: const Color(0xFF53409F),
              wave: const Color(0xFF8A57F0),
              tileColors: const [Color(0xFF9A57FF), Color(0xFF5B2FD6)],
              icon: const _AiIcon(),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.title,
    required this.onTap,
    required this.cardColors,
    required this.border,
    required this.wave,
    required this.tileColors,
    required this.icon,
  });

  final String title;
  final VoidCallback? onTap;
  final List<Color> cardColors;
  final Color border;
  final Color wave;
  final List<Color> tileColors;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: cardColors,
          ),
          border: Border.all(color: border, width: 1.2),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: _WavePainter(wave)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 17, 8, 15),
                  child: Column(
                    children: [
                      // icon tile
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: tileColors,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: tileColors.last.withValues(alpha: 0.45),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: icon,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 42,
                        child: Center(
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: Hm.ar(15, weight: FontWeight.w700, height: 1.3),
                          ),
                        ),
                      ),
                      const Spacer(),
                      // round chevron (points right, as in the design)
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white,
                          size: 15,
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "AI" with a small sparkle (the purple card icon).
class _AiIcon extends StatelessWidget {
  const _AiIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('AI', style: Hm.latin(25, weight: FontWeight.w800, height: 1)),
          ),
          const Positioned(
            left: 7,
            top: 6,
            child: CustomPaint(size: Size.square(13), painter: _SparklePainter()),
          ),
        ],
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter();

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
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_SparklePainter old) => false;
}

/// Soft wave in the bottom-right corner of each card.
class _WavePainter extends CustomPainter {
  _WavePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final back = Path()
      ..moveTo(w, h * 0.70)
      ..cubicTo(w * 0.78, h * 0.72, w * 0.62, h * 0.88, w * 0.45, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(back, Paint()..color = color.withValues(alpha: 0.18));

    final front = Path()
      ..moveTo(w, h * 0.82)
      ..cubicTo(w * 0.85, h * 0.84, w * 0.75, h * 0.93, w * 0.65, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(front, Paint()..color = color.withValues(alpha: 0.22));
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color;
}
