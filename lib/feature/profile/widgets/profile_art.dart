import 'package:flutter/material.dart';

/// Background of the profile page: soft gradient + the tall bottom waves.
class ProfileBackground extends StatelessWidget {
  const ProfileBackground({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.expand(
        child: CustomPaint(
          painter: _WavesPainter(Theme.of(context).brightness == Brightness.dark),
        ),
      );
}

class _WavesPainter extends CustomPainter {
  const _WavesPainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF112132), Color(0xFF0E1B2C)]
              : const [Color(0xFFF8FAFE), Color(0xFFF2F5FE)],
        ).createShader(Offset.zero & size),
    );

    void wave(Path path, Color color) => canvas.drawPath(
          path
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          Paint()..color = color,
        );

    wave(
      Path()
        ..moveTo(0, h * 0.870)
        ..cubicTo(w * 0.20, h * 0.845, w * 0.38, h * 0.930, w * 0.60, h * 0.940)
        ..cubicTo(w * 0.75, h * 0.948, w * 0.90, h * 0.950, w, h * 0.970),
      dark ? const Color(0xFF142A49) : const Color(0xFFDCE9FE),
    );
    wave(
      Path()
        ..moveTo(0, h * 0.970)
        ..cubicTo(w * 0.30, h * 0.962, w * 0.50, h * 0.945, w * 0.65, h * 0.915)
        ..cubicTo(w * 0.80, h * 0.885, w * 0.90, h * 0.875, w, h * 0.885),
      dark ? const Color(0xCC163057) : const Color(0xCCD8E7FE),
    );
    wave(
      Path()
        ..moveTo(0, h * 0.985)
        ..quadraticBezierTo(w * 0.50, h * 0.955, w, h * 0.945),
      dark ? const Color(0x991C3870) : const Color(0x99DDE9FD),
    );
  }

  @override
  bool shouldRepaint(_WavesPainter old) => old.dark != dark;
}

/// Blue "AI" processor chip (subscription menu icon style).
class ProfileAiIcon extends StatelessWidget {
  const ProfileAiIcon({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _ChipPainter(Theme.of(context).brightness == Brightness.dark),
      );
}

class _ChipPainter extends CustomPainter {
  const _ChipPainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final pin = Paint()
      ..color = dark ? const Color(0xFF3D86DA) : const Color(0xFF5AA5FA)
      ..strokeWidth = s * 0.07
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 4; i++) {
      final t = s * (0.27 + i * 0.153);
      canvas.drawLine(Offset(t, s * 0.03), Offset(t, s * 0.14), pin);
      canvas.drawLine(Offset(t, s * 0.86), Offset(t, s * 0.97), pin);
      canvas.drawLine(Offset(s * 0.03, t), Offset(s * 0.14, t), pin);
      canvas.drawLine(Offset(s * 0.86, t), Offset(s * 0.97, t), pin);
    }

    RRect box(double inset) => RRect.fromRectAndRadius(
          Rect.fromLTRB(s * inset, s * inset, s * (1 - inset), s * (1 - inset)),
          Radius.circular(s * 0.10),
        );

    canvas.drawRRect(
      box(0.14),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.06
        ..color = pin.color,
    );
    canvas.drawRRect(
      box(0.23),
      Paint()..color = dark ? const Color(0xFF1F4C86) : const Color(0xFF3E8FF5),
    );

    final text = TextPainter(
      text: TextSpan(
        text: 'AI',
        style: TextStyle(
          color: dark ? const Color(0xFF8CCBFF) : Colors.white,
          fontSize: s * 0.34,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, Offset((s - text.width) / 2, (s - text.height) / 2));
    text.dispose();
  }

  @override
  bool shouldRepaint(_ChipPainter old) => old.dark != dark;
}
