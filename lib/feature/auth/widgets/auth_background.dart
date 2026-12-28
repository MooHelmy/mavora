import 'package:flutter/material.dart';

import '../../../core/auth_style.dart';

/// Background of the auth design: two blue waves in the top-left corner
/// and two in the bottom-right corner, on a very dark navy (dark theme) or a
/// soft white-blue (light theme).
///
/// Measured on the 852 x 1846 design frame:
///  top-left back layer : x = 57% on the top edge  -> y = 20% on the left edge
///  top-left front layer: x = 40% on the top edge  -> y = 12.7% on the left edge
///  bottom-right back   : y = 86.5% on the right edge -> x = 67% on the bottom edge
///  bottom-right front  : y = 94.5% on the right edge -> x = 76% on the bottom edge
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key});

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    return ColoredBox(
      color: Au.bg,
      child: SizedBox.expand(child: CustomPaint(painter: _Painter(Au.dark))),
    );
  }
}

class _Painter extends CustomPainter {
  const _Painter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final topBack = dark
        ? const [Color(0xFF0F3F94), Color(0xFF071A3E)]
        : const [Color(0xFFBBD7FA), Color(0xFFDCEAFC)];
    final topFront = dark
        ? const [Color(0xFF2272F2), Color(0xFF0F4AB5)]
        : const [Color(0xFF8FBFF7), Color(0xFFC4DCFA)];
    final bottomBack = dark
        ? const [Color(0xFF1558D0), Color(0xFF0A2A66)]
        : const [Color(0xFFA9CCF8), Color(0xFFD3E4FB)];
    final bottomFront = dark
        ? const [Color(0xFF1F6DEB), Color(0xFF1248B0)]
        : const [Color(0xFF86B7F3), Color(0xFFB5D2F8)];

    // ── Top-left: back layer ──
    final backTop = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.57, 0)
      ..cubicTo(w * 0.55, h * 0.05, w * 0.45, h * 0.085, w * 0.33, h * 0.105)
      ..cubicTo(w * 0.15, h * 0.135, w * 0.03, h * 0.16, 0, h * 0.20)
      ..close();
    canvas.drawPath(
      backTop,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: topBack,
        ).createShader(Rect.fromLTWH(0, 0, w * 0.57, h * 0.20)),
    );

    // ── Top-left: front layer ──
    final frontTop = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.40, 0)
      ..cubicTo(w * 0.38, h * 0.045, w * 0.30, h * 0.085, w * 0.18, h * 0.10)
      ..cubicTo(w * 0.09, h * 0.112, w * 0.02, h * 0.118, 0, h * 0.127)
      ..close();
    canvas.drawPath(
      frontTop,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: topFront,
        ).createShader(Rect.fromLTWH(0, 0, w * 0.40, h * 0.127)),
    );

    // ── Bottom-right: back layer ──
    final backBottom = Path()
      ..moveTo(w, h * 0.865)
      ..cubicTo(w * 0.90, h * 0.89, w * 0.76, h * 0.935, w * 0.67, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      backBottom,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: bottomBack,
        ).createShader(Rect.fromLTWH(w * 0.67, h * 0.865, w * 0.33, h * 0.135)),
    );

    // ── Bottom-right: front layer ──
    final frontBottom = Path()
      ..moveTo(w, h * 0.945)
      ..cubicTo(w * 0.92, h * 0.955, w * 0.82, h * 0.975, w * 0.76, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      frontBottom,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: bottomFront,
        ).createShader(Rect.fromLTWH(w * 0.76, h * 0.945, w * 0.24, h * 0.055)),
    );
  }

  @override
  bool shouldRepaint(_Painter old) => old.dark != dark;
}
