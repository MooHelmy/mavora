import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import '../studio/studio_models.dart' show formatClock;

/// Full-featured media player screen powered by `video_player` for local files
/// and network stream URLs, with a graceful fallback preview if unavailable.
class MediaPlayerScreen extends StatefulWidget {
  const MediaPlayerScreen({
    super.key,
    required this.title,
    this.localPath,
    this.networkUrl,
    this.isAudio = false,
  });

  final String title;
  final String? localPath;
  final String? networkUrl;
  final bool isAudio;

  static Future<void> open(
    BuildContext context, {
    required String title,
    String? localPath,
    String? networkUrl,
    bool isAudio = false,
  }) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MediaPlayerScreen(
            title: title,
            localPath: localPath,
            networkUrl: networkUrl,
            isAudio: isAudio,
          ),
        ),
      );

  @override
  State<MediaPlayerScreen> createState() => _MediaPlayerScreenState();
}

class _MediaPlayerScreenState extends State<MediaPlayerScreen> {
  VideoPlayerController? _controller;
  bool _loading = true;
  String? _error;
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      final path = widget.localPath;
      final url = widget.networkUrl;
      VideoPlayerController? ctrl;
      if (path != null && path.isNotEmpty && File(path).existsSync()) {
        ctrl = VideoPlayerController.file(File(path));
      } else if (url != null && url.isNotEmpty) {
        final uri = Uri.tryParse(url);
        if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
          ctrl = VideoPlayerController.networkUrl(uri);
        }
      }

      if (ctrl == null) {
        setState(() {
          _loading = false;
          _error = 'لا يوجد ملف وسائط محلي أو رابط بث مباشر للتشغيل';
        });
        return;
      }

      _controller = ctrl;
      ctrl.addListener(_onTick);
      await ctrl.initialize();
      await ctrl.play();
      if (mounted) {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'تعذّر تشغيل هذا الملف على هذا الجهاز';
        });
      }
    }
  }

  void _onTick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _toggleMute() async {
    final c = _controller;
    if (c == null) return;
    _muted = !_muted;
    await c.setVolume(_muted ? 0 : 1);
    if (mounted) setState(() {});
  }

  Future<void> _share() async {
    final path = widget.localPath;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    if (path != null && File(path).existsSync()) {
      await SharePlus.instance.share(
        ShareParams(files: [XFile(path)], text: widget.title, sharePositionOrigin: origin),
      );
      return;
    }
    if (widget.networkUrl != null) {
      await SharePlus.instance.share(
        ShareParams(text: widget.networkUrl!, sharePositionOrigin: origin),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final c = _controller;
    final initialized = c != null && c.value.isInitialized;
    final pos = initialized ? c.value.position.inSeconds : 0;
    final dur = initialized ? c.value.duration.inSeconds : 0;
    final playing = initialized && c.value.isPlaying;

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 14,
      children: [
        Text(
          widget.title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Hm.ar(20, weight: FontWeight.w700, color: p.text, height: 1.35),
        ),
        const SizedBox(height: 18),
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: initialized && !widget.isAudio && c.value.aspectRatio > 0
                ? c.value.aspectRatio
                : 16 / 9,
            child: Container(
              color: p.isDark ? const Color(0xFF0A1426) : const Color(0xFF14285C),
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF4DB8FF)))
                  : _error != null
                      ? _FallbackCard(message: _error!, isAudio: widget.isAudio)
                      : widget.isAudio
                          ? _AudioStage(playing: playing, title: widget.title)
                          : VideoPlayer(c!),
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (initialized) ...[
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              children: [
                Slider(
                  value: pos.clamp(0, dur > 0 ? dur : 1).toDouble(),
                  max: (dur > 0 ? dur : 1).toDouble(),
                  activeColor: p.accent,
                  onChanged: (v) => c.seekTo(Duration(seconds: v.round())),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(formatClock(pos), style: Hm.latin(13, color: p.textSecondary)),
                      Text(formatClock(dur), style: Hm.latin(13, color: p.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CircleControl(
                icon: _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                onTap: _toggleMute,
              ),
              const SizedBox(width: 18),
              _CircleControl(
                icon: Icons.replay_10_rounded,
                onTap: () => c.seekTo(Duration(seconds: (pos - 10).clamp(0, dur))),
              ),
              const SizedBox(width: 18),
              GestureDetector(
                onTap: () => playing ? c.pause() : c.play(),
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF4FB8FF), Color(0xFF1E75F5)],
                    ),
                  ),
                  child: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              _CircleControl(
                icon: Icons.forward_10_rounded,
                onTap: () => c.seekTo(Duration(seconds: (pos + 10).clamp(0, dur))),
              ),
              const SizedBox(width: 18),
              _CircleControl(
                icon: Icons.share_outlined,
                onTap: _share,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _AudioStage extends StatelessWidget {
  const _AudioStage({required this.playing, required this.title});

  final bool playing;
  final String title;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF7C5CFF).withValues(alpha: 0.25),
                border: Border.all(color: const Color(0xFF9E86FF), width: 1.8),
              ),
              child: Icon(
                playing ? Icons.graphic_eq_rounded : Icons.music_note_rounded,
                color: Colors.white,
                size: 42,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Hm.ar(15, weight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
      );
}

class _FallbackCard extends StatelessWidget {
  const _FallbackCard({required this.message, required this.isAudio});

  final String message;
  final bool isAudio;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isAudio ? Icons.music_off_rounded : Icons.videocam_off_outlined,
              color: const Color(0xFF9AB4E0),
              size: 46,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Hm.ar(14, color: Colors.white.withValues(alpha: 0.9), height: 1.5),
            ),
          ],
        ),
      );
}

class _CircleControl extends StatelessWidget {
  const _CircleControl({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: p.circleFill,
          border: Border.all(color: p.circleBorder, width: 1.2),
        ),
        child: Icon(icon, color: p.icon, size: 24),
      ),
    );
  }
}
