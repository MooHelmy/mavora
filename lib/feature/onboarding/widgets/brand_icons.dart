import 'package:flutter/material.dart';

/// App-icon style tiles (YouTube / TikTok / Instagram) drawn in code.

class _Tile extends StatelessWidget {
  const _Tile({
    required this.size,
    required this.child,
    this.color,
    this.gradient,
    this.borderColor,
  });

  final double size;
  final Widget child;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: borderColor == null ? null : Border.all(color: borderColor!, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class YoutubeTile extends StatelessWidget {
  const YoutubeTile({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return _Tile(
      size: size,
      color: const Color(0xFFF4F6FA),
      child: Container(
        width: size * 0.62,
        height: size * 0.43,
        decoration: BoxDecoration(
          color: const Color(0xFFF03A32),
          borderRadius: BorderRadius.circular(size * 0.13),
        ),
        child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: size * 0.36),
      ),
    );
  }
}

class TikTokTile extends StatelessWidget {
  const TikTokTile({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    final note = size * 0.6;
    return _Tile(
      size: size,
      color: const Color(0xFF0B0B12),
      borderColor: Colors.white.withValues(alpha: 0.18),
      child: SizedBox(
        width: note,
        height: note,
        child: Stack(
          children: [
            for (final (dx, dy, c) in [
              (-2.0, -1.5, const Color(0xFF25F4EE)),
              (2.0, 1.5, const Color(0xFFFE2C55)),
              (0.0, 0.0, Colors.white),
            ])
              Transform.translate(
                offset: Offset(dx, dy),
                child: Icon(Icons.music_note, color: c, size: note),
              ),
          ],
        ),
      ),
    );
  }
}

class InstagramTile extends StatelessWidget {
  const InstagramTile({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    final stroke = size * 0.055;
    return _Tile(
      size: size,
      gradient: const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          Color(0xFFFFD25A),
          Color(0xFFFF8A2B),
          Color(0xFFE0306B),
          Color(0xFF8A3AB9),
          Color(0xFF4F5BD5),
        ],
      ),
      child: SizedBox(
        width: size * 0.5,
        height: size * 0.5,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: stroke),
                borderRadius: BorderRadius.circular(size * 0.15),
              ),
            ),
            Container(
              width: size * 0.24,
              height: size * 0.24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: stroke),
              ),
            ),
            Positioned(
              top: size * 0.07,
              right: size * 0.07,
              child: Container(
                width: size * 0.06,
                height: size * 0.06,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
