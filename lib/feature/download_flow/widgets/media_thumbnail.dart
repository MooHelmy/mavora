import 'package:flutter/material.dart';

import '../../home/home_style.dart';
import '../../onboarding/widgets/art_common.dart' show PlayDisc;
import '../media_models.dart' show ThumbStyle;

/// Video preview: the real thumbnail when [imageUrl] is given (and loads),
/// otherwise a painted coastal-sunset placeholder like the one in the design.
class MediaThumbnail extends StatelessWidget {
  const MediaThumbnail({
    super.key,
    this.imageUrl,
    this.duration,
    this.playSize = 44,
    this.radius = 18,
    this.durationAlignment = Alignment.bottomRight,
    this.style = ThumbStyle.coast,
    this.showPlay = true,
    this.onPlay,
  });

  final String? imageUrl;
  final String? duration;
  final double playSize;
  final double radius;
  final Alignment durationAlignment;
  final ThumbStyle style;
  final bool showPlay;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    // The photo from the design (drop it in assets/logo/); falls back to a
    // painting when the file is missing.
    final isLake = style == ThumbStyle.lake;
    final placeholder = Image.asset(
      isLake ? 'assets/logo/lake_thumb.jpg' : 'assets/logo/nature_thumb.jpg',
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => SizedBox.expand(
        child: CustomPaint(
          painter: isLake ? const _LakePainter() : const _CoastPainter(),
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl == null)
            placeholder
          else
            Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
              loadingBuilder: (_, child, progress) => progress == null ? child : placeholder,
            ),
          if (showPlay)
            Center(
              child: onPlay == null
                  ? PlayDisc(size: playSize)
                  : GestureDetector(
                      onTap: onPlay,
                      child: PlayDisc(size: playSize),
                    ),
            ),
          if (duration != null)
            Align(
              alignment: durationAlignment,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    duration!,
                    style: Hm.latin(12.5, weight: FontWeight.w600, height: 1.1),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Mountains reflected in a lake (second photo in the Downloads design).
class _LakePainter extends CustomPainter {
  const _LakePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final shore = h * 0.62;

    // sky
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5C9BE6), Color(0xFFBDD8F5)],
        ).createShader(rect),
    );

    // snowy mountains
    final peaks = Path()
      ..moveTo(0, h * 0.58)
      ..lineTo(w * 0.16, h * 0.36)
      ..lineTo(w * 0.28, h * 0.50)
      ..lineTo(w * 0.46, h * 0.20)
      ..lineTo(w * 0.64, h * 0.50)
      ..lineTo(w * 0.78, h * 0.34)
      ..lineTo(w, h * 0.56)
      ..lineTo(w, shore)
      ..lineTo(0, shore)
      ..close();
    canvas.drawPath(peaks, Paint()..color = const Color(0xFF7B8CA8));

    final snow = Path()
      ..moveTo(w * 0.46, h * 0.20)
      ..lineTo(w * 0.38, h * 0.36)
      ..lineTo(w * 0.43, h * 0.33)
      ..lineTo(w * 0.47, h * 0.40)
      ..lineTo(w * 0.52, h * 0.33)
      ..lineTo(w * 0.56, h * 0.37)
      ..close();
    canvas.drawPath(snow, Paint()..color = Colors.white.withValues(alpha: 0.9));

    // forest band
    final forest = Path()
      ..moveTo(0, h * 0.60)
      ..quadraticBezierTo(w * 0.3, h * 0.54, w * 0.55, h * 0.60)
      ..quadraticBezierTo(w * 0.8, h * 0.54, w, h * 0.60)
      ..lineTo(w, shore + 2)
      ..lineTo(0, shore + 2)
      ..close();
    canvas.drawPath(forest, Paint()..color = const Color(0xFF2E6B4A));

    // lake
    final lakeRect = Rect.fromLTRB(0, shore, w, h);
    canvas.drawRect(
      lakeRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2C8FB0), Color(0xFF0F5F86)],
        ).createShader(lakeRect),
    );

    // foreground trees
    final tree = Paint()..color = const Color(0xFF1C4D33);
    canvas.drawCircle(Offset(w * 0.04, h * 0.95), w * 0.14, tree);
    canvas.drawCircle(Offset(w * 0.96, h * 0.93), w * 0.15, tree);
  }

  @override
  bool shouldRepaint(_LakePainter old) => false;
}

/// Sunset sky, sea, and a hillside town (stand-in for the photo in the design).
class _CoastPainter extends CustomPainter {
  const _CoastPainter();

  static const _houses = <(double, double, double)>[
    (0.58, 0.60, 0.05), (0.64, 0.55, 0.055), (0.70, 0.50, 0.06),
    (0.76, 0.46, 0.055), (0.83, 0.42, 0.05), (0.90, 0.40, 0.05),
    (0.62, 0.68, 0.05), (0.69, 0.63, 0.055), (0.77, 0.58, 0.055),
    (0.85, 0.54, 0.05), (0.93, 0.50, 0.05), (0.74, 0.72, 0.05),
    (0.83, 0.67, 0.05), (0.92, 0.62, 0.05),
  ];

  static const _walls = [Color(0xFFF1D9C2), Color(0xFFE8B896), Color(0xFFF6E7D6)];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final horizon = h * 0.58;

    // sky
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6B8FD6), Color(0xFFD7A6C8), Color(0xFFFAC9A0)],
          stops: [0, 0.45, 0.62],
        ).createShader(rect),
    );

    // sun glow
    canvas.drawCircle(
      Offset(w * 0.18, h * 0.46),
      w * 0.26,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white.withValues(alpha: 0.85), Colors.white.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: Offset(w * 0.18, h * 0.46), radius: w * 0.26)),
    );

    // far mountains
    final far = Path()
      ..moveTo(w * 0.30, horizon)
      ..lineTo(w * 0.58, h * 0.40)
      ..lineTo(w * 0.85, h * 0.28)
      ..lineTo(w, h * 0.30)
      ..lineTo(w, horizon)
      ..close();
    canvas.drawPath(far, Paint()..color = const Color(0xFF6C8AB5).withValues(alpha: 0.75));

    // sea
    final seaRect = Rect.fromLTRB(0, horizon, w, h);
    canvas.drawRect(
      seaRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4E8FD0), Color(0xFF0F4E9A), Color(0xFF0B3A78)],
        ).createShader(seaRect),
    );

    // hillside
    final hill = Path()
      ..moveTo(w * 0.42, h)
      ..lineTo(w * 0.58, h * 0.62)
      ..lineTo(w * 0.80, h * 0.40)
      ..lineTo(w, h * 0.33)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      hill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A8A44), Color(0xFF1C5A2B)],
        ).createShader(rect),
    );

    // houses
    for (var i = 0; i < _houses.length; i++) {
      final (x, y, s) = _houses[i];
      final bw = s * w;
      final bh = bw * 1.1;
      final body = Rect.fromLTWH(x * w, y * h, bw, bh);
      canvas.drawRect(body, Paint()..color = _walls[i % _walls.length]);
      canvas.drawRect(
        Rect.fromLTWH(body.left - 1, body.top - bh * 0.22, bw + 2, bh * 0.26),
        Paint()..color = const Color(0xFFC0492F),
      );
    }

    // little island building (left)
    final island = Rect.fromLTWH(w * 0.10, h * 0.70, w * 0.13, h * 0.11);
    canvas.drawRect(island, Paint()..color = const Color(0xFFD9B59A));
    canvas.drawRect(
      Rect.fromLTWH(island.left - 2, island.top - h * 0.03, island.width + 4, h * 0.04),
      Paint()..color = const Color(0xFF6B3B2A),
    );
  }

  @override
  bool shouldRepaint(_CoastPainter old) => false;
}
