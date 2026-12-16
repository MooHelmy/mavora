import 'package:flutter/material.dart';

/// Painted mountain-lake landscape used as the video preview in the subtitle
/// editor. Replace it with the real video frame (e.g. `VideoPlayer`) when a
/// player package is added.
class StudioScenery extends StatelessWidget {
  const StudioScenery({super.key});

  @override
  Widget build(BuildContext context) =>
      const SizedBox.expand(child: CustomPaint(painter: _SceneryPainter()));
}

class _SceneryPainter extends CustomPainter {
  const _SceneryPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final shore = h * 0.60;

    // sky
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5FA8EE), Color(0xFFBFDDF6), Color(0xFFE6F1FB)],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );

    // clouds
    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.85);
    void puff(double cx, double cy, double s) {
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: s * 2.2, height: s * 0.8), cloud);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx - s * 0.5, cy - s * 0.25), width: s * 1.2, height: s * 0.7),
        cloud,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + s * 0.45, cy - s * 0.2), width: s * 1.0, height: s * 0.6),
        cloud,
      );
    }

    puff(w * 0.22, h * 0.16, w * 0.10);
    puff(w * 0.62, h * 0.10, w * 0.12);
    puff(w * 0.86, h * 0.20, w * 0.08);

    // far mountains
    final far = Path()
      ..moveTo(0, shore)
      ..lineTo(0, h * 0.40)
      ..lineTo(w * 0.14, h * 0.30)
      ..lineTo(w * 0.30, h * 0.42)
      ..lineTo(w * 0.46, h * 0.24)
      ..lineTo(w * 0.62, h * 0.36)
      ..lineTo(w * 0.78, h * 0.18)
      ..lineTo(w * 0.92, h * 0.34)
      ..lineTo(w, h * 0.30)
      ..lineTo(w, shore)
      ..close();
    canvas.drawPath(
      far,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7D9CC0), Color(0xFFA6BFD8)],
        ).createShader(rect),
    );

    // snow caps
    final snow = Paint()..color = Colors.white.withValues(alpha: 0.9);
    void cap(double px, double py, double s) {
      canvas.drawPath(
        Path()
          ..moveTo(px, py)
          ..lineTo(px - s, py + s * 1.1)
          ..lineTo(px - s * 0.35, py + s * 0.8)
          ..lineTo(px, py + s * 1.2)
          ..lineTo(px + s * 0.4, py + s * 0.8)
          ..lineTo(px + s, py + s * 1.1)
          ..close(),
        snow,
      );
    }

    cap(w * 0.46, h * 0.24, w * 0.045);
    cap(w * 0.78, h * 0.18, w * 0.055);

    // forested hills
    final hills = Path()
      ..moveTo(0, shore)
      ..lineTo(0, h * 0.48)
      ..quadraticBezierTo(w * 0.18, h * 0.40, w * 0.34, h * 0.50)
      ..quadraticBezierTo(w * 0.52, h * 0.58, w * 0.68, h * 0.48)
      ..quadraticBezierTo(w * 0.84, h * 0.40, w, h * 0.50)
      ..lineTo(w, shore)
      ..close();
    canvas.drawPath(hills, Paint()..color = const Color(0xFF3F6B55));

    // lake
    final lake = Rect.fromLTWH(0, shore, w, h - shore);
    canvas.drawRect(
      lake,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4F93BD), Color(0xFF2A6490), Color(0xFF1F4E78)],
        ).createShader(lake),
    );

    final ripple = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 6; i++) {
      final y = shore + h * 0.05 + i * h * 0.055;
      final x0 = w * (0.25 + (i % 3) * 0.12);
      canvas.drawLine(Offset(x0, y), Offset(x0 + w * 0.18, y), ripple);
    }

    // banks
    canvas.drawPath(
      Path()
        ..moveTo(0, h)
        ..lineTo(0, h * 0.62)
        ..quadraticBezierTo(w * 0.14, h * 0.60, w * 0.30, h * 0.70)
        ..quadraticBezierTo(w * 0.24, h * 0.88, w * 0.12, h)
        ..close(),
      Paint()..color = const Color(0xFF2F5B3A),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, h)
        ..lineTo(w, h * 0.60)
        ..quadraticBezierTo(w * 0.88, h * 0.60, w * 0.74, h * 0.72)
        ..quadraticBezierTo(w * 0.82, h * 0.88, w * 0.90, h)
        ..close(),
      Paint()..color = const Color(0xFF2F5B3A),
    );

    // trees
    void pine(double x, double baseY, double ph, Color color) {
      final pw = ph * 0.42;
      canvas.drawRect(
        Rect.fromLTWH(x - pw * 0.06, baseY - ph * 0.10, pw * 0.12, ph * 0.12),
        Paint()..color = const Color(0xFF5A3E26),
      );
      final paint = Paint()..color = color;
      for (var i = 0; i < 3; i++) {
        final tip = baseY - ph + i * ph * 0.24;
        final bottom = tip + ph * 0.42;
        final half = pw * (0.45 + i * 0.22);
        canvas.drawPath(
          Path()
            ..moveTo(x, tip)
            ..lineTo(x - half, bottom)
            ..lineTo(x + half, bottom)
            ..close(),
          paint,
        );
      }
    }

    void bush(double cx, double cy, double r, Color color) {
      final paint = Paint()..color = color;
      canvas.drawCircle(Offset(cx, cy), r, paint);
      canvas.drawCircle(Offset(cx - r * 0.7, cy + r * 0.35), r * 0.7, paint);
      canvas.drawCircle(Offset(cx + r * 0.7, cy + r * 0.3), r * 0.65, paint);
    }

    pine(w * 0.05, h * 0.82, h * 0.64, const Color(0xFF1D4A2B));
    pine(w * 0.13, h * 0.74, h * 0.50, const Color(0xFF255C34));
    pine(w * 0.21, h * 0.76, h * 0.38, const Color(0xFF2D6B3C));
    bush(w * 0.29, h * 0.67, h * 0.06, const Color(0xFFE0952B));
    bush(w * 0.34, h * 0.68, h * 0.045, const Color(0xFFD9742A));

    pine(w * 0.94, h * 0.86, h * 0.66, const Color(0xFF1D4A2B));
    pine(w * 0.86, h * 0.78, h * 0.46, const Color(0xFF255C34));
    bush(w * 0.76, h * 0.71, h * 0.055, const Color(0xFFE3A431));

    // soft shade at the bottom so the player controls stay readable
    final shade = Rect.fromLTWH(0, h * 0.62, w, h * 0.38);
    canvas.drawRect(
      shade,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
        ).createShader(shade),
    );
  }

  @override
  bool shouldRepaint(_SceneryPainter old) => false;
}
