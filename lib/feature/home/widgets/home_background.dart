import 'package:flutter/material.dart';

import '../../download_flow/flow_palette.dart';

/// Home background. Dark: navy with a blue wave in the top-left corner and a
/// "leaf" on the right edge above the link bar. Light: the same shapes in
/// soft pastel blues on a white-blue gradient.
class HomeBackground extends StatelessWidget {
  const HomeBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = FlowPalette.of(context).isDark;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF050D1E), Color(0xFF08142B)]
              : const [Color(0xFFF8FBFF), Color(0xFFEEF5FE)],
        ),
      ),
      child: SizedBox.expand(child: CustomPaint(painter: _Painter(dark))),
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

    // top-left: back layer
    final back = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.45, 0)
      ..cubicTo(w * 0.40, h * 0.04, w * 0.30, h * 0.075, w * 0.18, h * 0.10)
      ..cubicTo(w * 0.09, h * 0.12, w * 0.02, h * 0.13, 0, h * 0.144)
      ..close();
    canvas.drawPath(
      back,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF143A85), Color(0xFF081A3C)]
              : const [Color(0xFFCFE2FB), Color(0xFFE6F0FD)],
        ).createShader(Rect.fromLTWH(0, 0, w * 0.45, h * 0.144)),
    );

    // top-left: lighter front layer
    final front = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.30, 0)
      ..cubicTo(w * 0.27, h * 0.03, w * 0.20, h * 0.055, w * 0.12, h * 0.07)
      ..cubicTo(w * 0.06, h * 0.08, w * 0.02, h * 0.085, 0, h * 0.095)
      ..close();
    canvas.drawPath(
      front,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  const Color(0xFF1B4BA6).withValues(alpha: 0.85),
                  const Color(0xFF0D2A62).withValues(alpha: 0.6),
                ]
              : [
                  const Color(0xFFB4D0F8).withValues(alpha: 0.9),
                  const Color(0xFFD3E4FB).withValues(alpha: 0.6),
                ],
        ).createShader(Rect.fromLTWH(0, 0, w * 0.30, h * 0.095)),
    );

    // right edge leaf (ends behind the link bar)
    final leaf = Path()
      ..moveTo(w, h * 0.127)
      ..cubicTo(w * 0.94, h * 0.135, w * 0.84, h * 0.17, w * 0.775, h * 0.2475)
      ..lineTo(w * 0.77, h * 0.27)
      ..lineTo(w, h * 0.27)
      ..close();
    canvas.drawPath(
      leaf,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: dark
              ? const [Color(0xFF14336F), Color(0xFF0A1D44)]
              : const [Color(0xFFD3E4FB), Color(0xFFE9F2FE)],
        ).createShader(Rect.fromLTWH(w * 0.77, h * 0.127, w * 0.23, h * 0.14)),
    );
  }

  @override
  bool shouldRepaint(_Painter old) => old.dark != dark;
}
