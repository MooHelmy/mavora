import 'package:flutter/material.dart';

import '../onboarding_style.dart';
import 'art_common.dart';
import 'brand_icons.dart';

/// Page 1 — "حمّل الوسائط بسهولة"
class DownloadArt extends StatelessWidget {
  const DownloadArt({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox.fromSize(
        size: kArtSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(left: 40, top: 272, child: ArtGlow(width: 320, height: 58, opacity: 0.7)),

            // sparkle strokes (top-left)
            const Positioned(
              left: 18,
              top: 28,
              child: SparkBurst(angles: [-172, -132, -96], lengths: [18, 24, 18], size: 64),
            ),

            // video screen
            Positioned(
              left: 26,
              top: 92,
              child: Transform.rotate(
                angle: 0.1,
                child: const VideoCard(width: 284, height: 200, child: _Player()),
              ),
            ),

            // floating app icons
            Positioned(
              left: 86,
              top: 28,
              child: Transform.rotate(angle: -0.08, child: const YoutubeTile(size: 68)),
            ),
            Positioned(
              left: 198,
              top: 20,
              child: Transform.rotate(angle: 0.05, child: const TikTokTile(size: 70)),
            ),
            Positioned(
              left: 306,
              top: 54,
              child: Transform.rotate(angle: 0.14, child: const InstagramTile(size: 72)),
            ),

            // download badge
            const Positioned(left: 262, top: 206, child: _DownloadBadge()),
          ],
        ),
      ),
    );
  }
}

class _Player extends StatelessWidget {
  const _Player();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [
        MountainScene(
          sky: [Color(0xFF3A3F8C), Color(0xFF7A62A8), Color(0xFFD08FB0)],
          snowCaps: true,
        ),
        Center(child: PlayDisc(size: 74)),
        Positioned(left: 20, right: 46, bottom: 22, child: _ProgressBar(value: 0.42)),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 16,
      child: LayoutBuilder(
        builder: (context, c) {
          final x = c.maxWidth * value;
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                width: x,
                height: 4,
                decoration: BoxDecoration(
                  color: Ob.sky,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Positioned(
                left: x - 7,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Ob.sky.withValues(alpha: 0.7), blurRadius: 8),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DownloadBadge extends StatelessWidget {
  const _DownloadBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 116,
      height: 116,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF63C6FF), Color(0xFF1F63F0)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 3),
        boxShadow: [
          BoxShadow(color: Ob.skyDeep.withValues(alpha: 0.6), blurRadius: 28, spreadRadius: 2),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(Icons.save_alt_rounded, color: Colors.white, size: 60),
    );
  }
}
