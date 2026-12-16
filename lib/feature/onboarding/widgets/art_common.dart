import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../onboarding_style.dart';

/// Every illustration is laid out in this design space, then scaled to fit.
const kArtSize = Size(400, 350);

/// Soft elliptical glow under the illustrations.
class ArtGlow extends StatelessWidget {
  const ArtGlow({
    super.key,
    required this.width,
    required this.height,
    this.color = Ob.skyDeep,
    this.opacity = 0.55,
  });

  final double width;
  final double height;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: width,
        height: height,
        child: OverflowBox(
          minHeight: width,
          maxHeight: width,
          child: Transform.scale(
            scaleY: height / width,
            child: Container(
              width: width,
              height: width,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    color.withValues(alpha: opacity),
                    color.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The 3 little "sparkle" strokes. [angles] are in degrees (0 = right, -90 = up)
/// and radiate from the center of the box.
class SparkBurst extends StatelessWidget {
  const SparkBurst({
    super.key,
    required this.angles,
    this.lengths = const [20, 26, 20],
    this.size = 72,
  });

  final List<double> angles;
  final List<double> lengths;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _SparkPainter(angles, lengths),
      );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.angles, this.lengths);

  final List<double> angles;
  final List<double> lengths;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final inner = size.width * 0.2;

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7
      ..color = Ob.sky.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5.5
      ..color = Ob.sky;

    for (var i = 0; i < angles.length; i++) {
      final a = angles[i] * math.pi / 180;
      final d = Offset(math.cos(a), math.sin(a));
      final p1 = c + d * inner;
      final p2 = c + d * (inner + lengths[i % lengths.length]);
      canvas.drawLine(p1, p2, glow);
      canvas.drawLine(p1, p2, line);
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => false;
}

/// Dark round play button placed over the video thumbnails.
class PlayDisc extends StatelessWidget {
  const PlayDisc({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xD90B1222),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 16),
        ],
      ),
      child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: size * 0.6),
    );
  }
}

/// Glowing blue-framed video screen (the big card in the 1st and 3rd designs).
class VideoCard extends StatelessWidget {
  const VideoCard({
    super.key,
    required this.width,
    required this.height,
    required this.child,
  });

  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height + 12,
      child: Stack(
        children: [
          // Thickness of the screen (bottom edge)
          Positioned(
            left: 4,
            right: 4,
            top: 12,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF0A1330),
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
          Positioned.fill(
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4A86FF), Color(0xFF1B2F78)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Ob.skyDeep.withValues(alpha: 0.45),
                    blurRadius: 30,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sunset sky + mountains (+ optional snow caps / person silhouette).
class MountainScene extends StatelessWidget {
  const MountainScene({
    super.key,
    required this.sky,
    this.snowCaps = false,
    this.person = false,
  });

  final List<Color> sky;
  final bool snowCaps;
  final bool person;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
        child: CustomPaint(
          painter: _MountainPainter(sky: sky, snowCaps: snowCaps, person: person),
        ),
      );
}

class _MountainPainter extends CustomPainter {
  _MountainPainter({required this.sky, required this.snowCaps, required this.person});

  final List<Color> sky;
  final bool snowCaps;
  final bool person;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // Sky
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sky,
        ).createShader(rect),
    );

    // Mountains
    final mountains = Path()
      ..moveTo(0, h * 0.72)
      ..lineTo(w * 0.16, h * 0.56)
      ..lineTo(w * 0.30, h * 0.68)
      ..lineTo(w * 0.52, h * 0.30)
      ..lineTo(w * 0.64, h * 0.52)
      ..lineTo(w * 0.74, h * 0.44)
      ..lineTo(w * 0.90, h * 0.64)
      ..lineTo(w, h * 0.56)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      mountains,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A4A86), Color(0xFF141C3E)],
        ).createShader(rect),
    );

    if (snowCaps) {
      final snow = Path()
        ..moveTo(w * 0.52, h * 0.30)
        ..lineTo(w * 0.43, h * 0.46)
        ..lineTo(w * 0.47, h * 0.44)
        ..lineTo(w * 0.50, h * 0.50)
        ..lineTo(w * 0.54, h * 0.45)
        ..lineTo(w * 0.58, h * 0.50)
        ..lineTo(w * 0.62, h * 0.50)
        ..close();
      canvas.drawPath(snow, Paint()..color = Colors.white.withValues(alpha: 0.85));
    }

    // Foreground ridge
    final ridge = Path()
      ..moveTo(0, h * 0.86)
      ..cubicTo(w * 0.30, h * 0.74, w * 0.60, h * 0.92, w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(ridge, Paint()..color = const Color(0xFF0C1330));

    if (person) {
      final dark = Paint()..color = const Color(0xFF0F1630);
      canvas.drawCircle(Offset(w * 0.30, h * 0.36), w * 0.07, dark);
      final body = Path()
        ..moveTo(w * 0.12, h)
        ..cubicTo(w * 0.14, h * 0.70, w * 0.22, h * 0.60, w * 0.30, h * 0.58)
        ..cubicTo(w * 0.40, h * 0.60, w * 0.46, h * 0.72, w * 0.48, h)
        ..close();
      canvas.drawPath(body, dark);
    }
  }

  @override
  bool shouldRepaint(_MountainPainter old) => false;
}
