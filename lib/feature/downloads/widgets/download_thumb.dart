import 'package:flutter/material.dart';

import '../../download_flow/flow_palette.dart';
import '../../download_flow/widgets/media_thumbnail.dart';
import '../download_item.dart';

/// Thumbnail of a download: the video preview, or a purple music-file tile
/// for audio downloads.
class DownloadThumb extends StatelessWidget {
  const DownloadThumb({
    super.key,
    required this.item,
    this.radius = 16,
    this.showPlay = false,
    this.playSize = 44,
    this.onPlay,
  });

  final DownloadItem item;
  final double radius;
  final bool showPlay;
  final double playSize;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    if (item.isAudio) {
      return onPlay == null
          ? _AudioThumb(radius: radius)
          : GestureDetector(onTap: onPlay, child: _AudioThumb(radius: radius));
    }

    return MediaThumbnail(
      style: item.thumb,
      imageUrl: item.thumbnailUrl,
      radius: radius,
      showPlay: showPlay,
      playSize: playSize,
      onPlay: onPlay,
    );
  }
}

class _AudioThumb extends StatelessWidget {
  const _AudioThumb({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: p.isDark ? const Color(0xFF1B2540) : const Color(0xFFEEF1FB),
        border: Border.all(
          color: p.isDark ? const Color(0xFF2A3656) : const Color(0xFFE0E6F6),
          width: 1.2,
        ),
      ),
      child: LayoutBuilder(
        builder: (_, c) {
          final side = c.biggest.shortestSide * 0.62;
          return Center(
            child: SizedBox(
              width: side,
              height: side * 1.2,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(child: CustomPaint(painter: _FilePainter(p.isDark))),
                  Padding(
                    padding: EdgeInsets.only(top: side * 0.12),
                    child: Icon(
                      Icons.music_note_rounded,
                      size: side * 0.62,
                      color: p.isDark ? const Color(0xFFC9B8FF) : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Document with a folded top-right corner.
class _FilePainter extends CustomPainter {
  const _FilePainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fold = w * 0.3;
    const r = 10.0;

    final body = Path()
      ..moveTo(r, 0)
      ..lineTo(w - fold, 0)
      ..lineTo(w, fold)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF6A56D8), Color(0xFF3E2E9A)]
              : const [Color(0xFFB6A8FF), Color(0xFF8B7BF3)],
        ).createShader(Offset.zero & size),
    );

    final foldPath = Path()
      ..moveTo(w - fold, 0)
      ..lineTo(w - fold, fold)
      ..lineTo(w, fold)
      ..close();
    canvas.drawPath(
      foldPath,
      Paint()..color = dark ? const Color(0xFF8D7BFF) : const Color(0xFFD8D0FF),
    );
  }

  @override
  bool shouldRepaint(_FilePainter old) => old.dark != dark;
}
