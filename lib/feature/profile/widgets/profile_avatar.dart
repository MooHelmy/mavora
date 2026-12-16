import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';

/// Round profile picture. Pass [image] for a specific photo; otherwise the one
/// the user picked (`appAvatarPath`) is shown, and without any photo a
/// friendly illustrated avatar is drawn (like the one in the design).
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.size, this.image});

  final double size;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: appAvatarPath,
      builder: (context, path, _) {
        final photo = image ?? (path == null ? null : FileImage(File(path)));
        return _frame(photo);
      },
    );
  }

  Widget _frame(ImageProvider? image) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFBFDFFF),
        border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2F8BFF).withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
        image: image == null ? null : DecorationImage(image: image, fit: BoxFit.cover),
      ),
      child: image == null
          ? ClipOval(
              // falls back to the drawn avatar while the PNG is not there
              child: Image.asset(
                'assets/images/profile_avatar.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const CustomPaint(painter: _AvatarPainter()),
              ),
            )
          : null,
    );
  }
}

class _AvatarPainter extends CustomPainter {
  const _AvatarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Offset o(double x, double y) => Offset(s * x, s * y);

    // background
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD3E8FF), Color(0xFF9CC9F8)],
        ).createShader(Offset.zero & size),
    );

    // shoulders (white thobe)
    canvas.drawOval(
      Rect.fromCenter(center: o(0.5, 1.02), width: s * 0.92, height: s * 0.52),
      Paint()..color = const Color(0xFFF7F9FC),
    );
    // collar shadow
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.43, s * 0.76)
        ..lineTo(s * 0.5, s * 0.86)
        ..lineTo(s * 0.57, s * 0.76)
        ..close(),
      Paint()..color = const Color(0xFFDDE5F0),
    );

    final skin = Paint()..color = const Color(0xFFEDB88D);
    final skinDark = Paint()..color = const Color(0xFFD9A27C);
    final dark = Paint()..color = const Color(0xFF2A2321);

    // neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: o(0.5, 0.68), width: s * 0.17, height: s * 0.16),
        Radius.circular(s * 0.04),
      ),
      skinDark,
    );

    // ears
    canvas.drawCircle(o(0.315, 0.43), s * 0.035, skinDark);
    canvas.drawCircle(o(0.685, 0.43), s * 0.035, skinDark);

    // face
    canvas.drawOval(
      Rect.fromCenter(center: o(0.5, 0.42), width: s * 0.37, height: s * 0.46),
      skin,
    );

    // beard
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.32, s * 0.44)
        ..cubicTo(s * 0.33, s * 0.58, s * 0.40, s * 0.67, s * 0.5, s * 0.67)
        ..cubicTo(s * 0.60, s * 0.67, s * 0.67, s * 0.58, s * 0.68, s * 0.44)
        ..cubicTo(s * 0.64, s * 0.50, s * 0.60, s * 0.50, s * 0.58, s * 0.50)
        ..quadraticBezierTo(s * 0.5, s * 0.47, s * 0.42, s * 0.50)
        ..cubicTo(s * 0.40, s * 0.50, s * 0.36, s * 0.50, s * 0.32, s * 0.44)
        ..close(),
      dark,
    );

    // smile
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.45, s * 0.555)
        ..quadraticBezierTo(s * 0.5, s * 0.585, s * 0.55, s * 0.555)
        ..quadraticBezierTo(s * 0.5, s * 0.565, s * 0.45, s * 0.555)
        ..close(),
      Paint()..color = Colors.white,
    );

    // hair
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.31, s * 0.42)
        ..cubicTo(s * 0.28, s * 0.14, s * 0.72, s * 0.14, s * 0.69, s * 0.42)
        ..cubicTo(s * 0.68, s * 0.34, s * 0.64, s * 0.31, s * 0.60, s * 0.29)
        ..quadraticBezierTo(s * 0.5, s * 0.25, s * 0.40, s * 0.29)
        ..cubicTo(s * 0.36, s * 0.31, s * 0.32, s * 0.34, s * 0.31, s * 0.42)
        ..close(),
      dark,
    );

    // eyebrows + eyes
    final brow = Paint()
      ..color = const Color(0xFF2A2321)
      ..strokeWidth = s * 0.014
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(o(0.40, 0.375), o(0.465, 0.37), brow);
    canvas.drawLine(o(0.535, 0.37), o(0.60, 0.375), brow);
    canvas.drawCircle(o(0.435, 0.415), s * 0.016, dark);
    canvas.drawCircle(o(0.565, 0.415), s * 0.016, dark);

    // nose
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.5, s * 0.42)
        ..quadraticBezierTo(s * 0.52, s * 0.47, s * 0.49, s * 0.48),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.01
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFC98F68),
    );
  }

  @override
  bool shouldRepaint(_AvatarPainter old) => false;
}
