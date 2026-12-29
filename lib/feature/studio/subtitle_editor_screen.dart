import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import 'studio_flow.dart';
import 'studio_models.dart';
import 'studio_store.dart';
import 'widgets/studio_scenery.dart';
import 'widgets/studio_widgets.dart';
import 'widgets/studio_controls.dart';

/// "محرر الترجمة" — preview the video (real file via `video_player` when
/// available, or scenery fallback), edit / add / delete subtitle lines,
/// undo, fullscreen preview, then "حفظ التغييرات" → export.
class SubtitleEditorScreen extends StatefulWidget {
  const SubtitleEditorScreen({super.key, required this.project});

  final StudioProject project;

  @override
  State<SubtitleEditorScreen> createState() => _SubtitleEditorScreenState();
}

class _SubtitleEditorScreenState extends State<SubtitleEditorScreen> {
  /// Working copy: only written back to the project on "حفظ التغييرات".
  late List<SubtitleSegment> _segments =
      widget.project.segments.map((s) => s.copy()).toList();

  final List<List<SubtitleSegment>> _undo = [];
  final TextEditingController _editor = TextEditingController();
  final FocusNode _focus = FocusNode();
  final GlobalKey _editingKey = GlobalKey();
  int? _editing;

  // real video player (when mediaPath exists) + timer fallback
  VideoPlayerController? _video;
  bool _videoReady = false;
  Timer? _timer;
  int _position = 0;
  bool _playing = false;
  bool _muted = false;

  int get _duration {
    final videoDur = _videoReady ? (_video?.value.duration.inSeconds ?? 0) : 0;
    final last = _segments.isEmpty ? 0 : _segments.map((s) => s.end).reduce(math.max);
    return math.max(math.max(widget.project.durationSeconds, last), videoDur);
  }

  SubtitleSegment? get _activeSegment {
    for (final s in _segments) {
      if (_position >= s.start && _position < s.end) return s;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _initVideoIfPresent();
  }

  Future<void> _initVideoIfPresent() async {
    final path = widget.project.mediaPath;
    if (path == null || path.isEmpty || !File(path).existsSync()) return;
    try {
      final ctrl = VideoPlayerController.file(File(path));
      _video = ctrl;
      await ctrl.initialize();
      if (!mounted) return;
      ctrl.addListener(_onVideoTick);
      setState(() => _videoReady = true);
    } catch (_) {
      _video = null;
      _videoReady = false;
    }
  }

  void _onVideoTick() {
    final c = _video;
    if (!mounted || c == null || !c.value.isInitialized) return;
    final sec = c.value.position.inSeconds;
    final isPlaying = c.value.isPlaying;
    if (sec != _position || isPlaying != _playing) {
      setState(() {
        _position = sec;
        _playing = isPlaying;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _video?.removeListener(_onVideoTick);
    _video?.dispose();
    _editor.dispose();
    _focus.dispose();
    super.dispose();
  }

  // ── helpers ───────────────────────────────────────────────────────────────

  void _toast(String text, {String? actionLabel, VoidCallback? onAction}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(textDirection: TextDirection.rtl, child: Text(text)),
          action: actionLabel == null
              ? null
              : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
        ),
      );
  }

  List<SubtitleSegment> _snapshot() => _segments.map((s) => s.copy()).toList();

  void _pushUndo() {
    _undo.add(_snapshot());
    if (_undo.length > 50) _undo.removeAt(0);
  }

  void _undoLast() {
    if (_undo.isEmpty) return;
    setState(() {
      _segments = _undo.removeLast();
      _editing = null;
    });
  }

  // ── player ────────────────────────────────────────────────────────────────

  void _togglePlay() {
    final v = _video;
    if (_videoReady && v != null) {
      if (v.value.isPlaying) {
        v.pause();
      } else {
        if (v.value.position >= v.value.duration) {
          v.seekTo(Duration.zero);
        }
        v.play();
      }
      return;
    }

    if (_playing) {
      _timer?.cancel();
      setState(() => _playing = false);
      return;
    }
    if (_position >= _duration) _position = 0;
    setState(() => _playing = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_position >= _duration) {
          _playing = false;
          _timer?.cancel();
        } else {
          _position++;
        }
      });
    });
  }

  void _seek(double value) {
    final sec = math.min(math.max(value.round(), 0), _duration);
    if (_videoReady && _video != null) {
      _video!.seekTo(Duration(seconds: sec));
    }
    setState(() => _position = sec);
  }

  void _toggleMute() {
    final next = !_muted;
    if (_videoReady && _video != null) {
      _video!.setVolume(next ? 0 : 1);
    }
    setState(() => _muted = next);
  }

  Future<void> _openFullscreen() async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (_) => _FullscreenPreviewDialog(
        video: _videoReady ? _video : null,
        position: _position,
        duration: _duration,
        playing: _playing,
        muted: _muted,
        subtitleFor: (sec) {
          for (final s in _segments) {
            if (sec >= s.start && sec < s.end) return s.translated;
          }
          return null;
        },
        onTogglePlay: _togglePlay,
        onSeek: _seek,
        onMute: _toggleMute,
      ),
    );
  }

  // ── editing ───────────────────────────────────────────────────────────────

  /// Leaves edit mode without saving. A brand-new, still empty line is dropped.
  void _discardEdit() {
    final i = _editing;
    if (i == null) return;
    if (_segments[i].translated.isEmpty) {
      _segments.removeAt(i);
      if (_undo.isNotEmpty) _undo.removeLast();
    }
    _editing = null;
  }

  void _focusEditor() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _editingKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 250),
          alignment: 0.3,
        );
      }
      _focus.requestFocus();
    });
  }

  void _startEdit(int i) {
    setState(() {
      _discardEdit();
      _editing = i;
      _editor.text = _segments[i].translated;
    });
    _focusEditor();
  }

  void _cancelEdit() => setState(_discardEdit);

  void _commitEdit() {
    final i = _editing;
    if (i == null) return;

    final text = _editor.text.trim();
    if (text.isEmpty) {
      _toast('اكتب نص الترجمة أولاً');
      return;
    }
    setState(() {
      final old = _segments[i].translated;
      // a new line already pushed its snapshot when it was added
      if (old.isNotEmpty && old != text) _pushUndo();
      _segments[i].translated = text;
      _editing = null;
    });
    FocusScope.of(context).unfocus();
  }

  void _delete(int i) {
    setState(() {
      _discardEdit();
      _pushUndo();
      _segments.removeAt(i);
    });
    _toast('تم حذف المقطع', actionLabel: 'تراجع', onAction: _undoLast);
  }

  void _add() {
    setState(() {
      _discardEdit();
      _pushUndo();
      final start = _segments.isEmpty ? 0 : _segments.map((s) => s.end).reduce(math.max);
      _segments.add(SubtitleSegment(start: start, end: start + 4, translated: '', original: ''));
      _editing = _segments.length - 1;
      _editor.text = '';
    });
    _focusEditor();
  }

  Future<void> _editTimes(int i) async {
    final segment = _segments[i];
    final result = await showDialog<(int, int)>(
      context: context,
      builder: (_) => _TimeDialog(start: segment.start, end: segment.end),
    );
    if (result == null || !mounted) return;
    setState(() {
      _pushUndo();
      segment.start = result.$1;
      segment.end = result.$2;
    });
  }

  void _save() {
    if (_editing != null) {
      _commitEdit();
      if (_editing != null) return; // the text was empty
    }
    if (_segments.isEmpty) {
      _toast('أضف مقطعاً واحداً على الأقل');
      return;
    }

    final project = widget.project;
    final sorted = _snapshot()..sort((a, b) => a.start.compareTo(b.start));
    project.segments
      ..clear()
      ..addAll(sorted);
    studioStore.saveProject(project);

    StudioFlow.toExport(context, project);
  }

  // ── UI ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final project = widget.project;

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 4,
      bottomBar: const StudioNav(),
      children: [
        Text(
          'محرر الترجمة',
          textAlign: TextAlign.center,
          style: Hm.ar(25, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 10),
        _VideoCard(
          video: _videoReady ? _video : null,
          position: _position,
          duration: _duration,
          playing: _playing,
          muted: _muted,
          subtitle: _activeSegment?.translated,
          onToggle: _togglePlay,
          onSeek: _seek,
          onMute: _toggleMute,
          onFullscreen: _openFullscreen,
        ),
        const SizedBox(height: 10),

        for (var i = 0; i < _segments.length; i++) ...[
          _SegmentCard(
            key: _editing == i ? _editingKey : null,
            segment: _segments[i],
            source: project.source,
            target: project.target,
            editing: _editing == i,
            controller: _editor,
            focusNode: _focus,
            onEdit: () => _startEdit(i),
            onDelete: () => _delete(i),
            onTimes: () => _editTimes(i),
            onCommit: _commitEdit,
            onCancel: _cancelEdit,
          ),
          const SizedBox(height: 8),
        ],

        _AddButton(onTap: _add),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              flex: 2,
              child: StudioButton(
                label: 'حفظ التغييرات',
                icon: Icons.save_outlined,
                height: 50,
                onPressed: _save,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _UndoButton(enabled: _undo.isNotEmpty, onTap: _undoLast),
            ),
          ],
        ),
      ],
    );
  }
}

// ── video preview ───────────────────────────────────────────────────────────

class _VideoCard extends StatelessWidget {
  const _VideoCard({
    this.video,
    required this.position,
    required this.duration,
    required this.playing,
    required this.muted,
    required this.subtitle,
    required this.onToggle,
    required this.onSeek,
    required this.onMute,
    required this.onFullscreen,
  });

  final VideoPlayerController? video;
  final int position;
  final int duration;
  final bool playing;
  final bool muted;

  /// The line that is on screen at [position] (if any).
  final String? subtitle;
  final VoidCallback onToggle;
  final ValueChanged<double> onSeek;
  final VoidCallback onMute;
  final VoidCallback onFullscreen;

  @override
  Widget build(BuildContext context) {
    final max = math.max(duration, 1);
    final value = math.min(position, max).toDouble();

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 2.08,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (video != null && video!.value.isInitialized)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: video!.value.size.width,
                  height: video!.value.size.height,
                  child: VideoPlayer(video!),
                ),
              )
            else
              const StudioScenery(),

            // tap the picture to play / pause
            Positioned.fill(
              child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onToggle),
            ),

            // current subtitle
            if (subtitle != null && subtitle!.isNotEmpty)
              Positioned(
                left: 16,
                right: 16,
                bottom: 46,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      style: Hm.latin(13.5, weight: FontWeight.w500, height: 1.3),
                    ),
                  ),
                ),
              ),

            // fullscreen (top right)
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onFullscreen,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.fullscreen_rounded, color: Colors.white, size: 22),
                ),
              ),
            ),

            // big play button
            Center(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: playing ? 0 : 1,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.38),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 2),
                    ),
                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
                  ),
                ),
              ),
            ),

            // controls
            Positioned(
              left: 10,
              right: 10,
              bottom: 6,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onToggle,
                      child: Icon(
                        playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${formatClock(position)} / ${formatClock(duration)}',
                      style: Hm.latin(12, weight: FontWeight.w500, height: 1),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          activeTrackColor: const Color(0xFF4DA6FF),
                          inactiveTrackColor: Colors.white.withValues(alpha: 0.38),
                          thumbColor: Colors.white,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                          overlayShape: SliderComponentShape.noOverlay,
                          trackShape: const RoundedRectSliderTrackShape(),
                        ),
                        child: Slider(
                          value: value,
                          min: 0,
                          max: max.toDouble(),
                          onChanged: onSeek,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onMute,
                      child: Icon(
                        muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onFullscreen,
                      child: const Icon(Icons.fullscreen_rounded, color: Colors.white, size: 22),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── one subtitle line ───────────────────────────────────────────────────────

class _SegmentCard extends StatelessWidget {
  const _SegmentCard({
    super.key,
    required this.segment,
    required this.source,
    required this.target,
    required this.editing,
    required this.controller,
    required this.focusNode,
    required this.onEdit,
    required this.onDelete,
    required this.onTimes,
    required this.onCommit,
    required this.onCancel,
  });

  final SubtitleSegment segment;
  final StudioLanguage source;
  final StudioLanguage target;
  final bool editing;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTimes;
  final VoidCallback onCommit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    TextStyle styleFor(StudioLanguage lang, {required bool primary}) {
      final weight = primary ? FontWeight.w500 : FontWeight.w400;
      final color = primary ? p.text : p.textSecondary;
      final size = primary ? 15.0 : 13.5;
      return lang.code == 'ar'
          ? Hm.ar(size, weight: weight, color: color, height: 1.4)
          : Hm.latin(size, weight: weight, color: color, height: 1.35);
    }

    Widget line(String text, StudioLanguage lang, {required bool primary}) => Text(
          text,
          textAlign: TextAlign.left,
          textDirection: lang.code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          style: styleFor(lang, primary: primary),
        );

    OutlineInputBorder border(Color color, [double width = 1.2]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide(color: color, width: width),
        );

    final timeBox = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTimes,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: p.isDark ? const Color(0xFF202C42) : const Color(0xFFEAF1FB),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatStamp(segment.start),
              style: Hm.latin(12, weight: FontWeight.w500, color: p.text, height: 1.35),
            ),
            Text(
              formatStamp(segment.end),
              style: Hm.latin(12, weight: FontWeight.w500, color: p.text, height: 1.35),
            ),
          ],
        ),
      ),
    );

    final Widget body;
    final Widget actions;

    if (editing) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: true,
            minLines: 1,
            maxLines: 3,
            cursorColor: p.accent,
            textDirection: target.code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            style: target.code == 'ar'
                ? Hm.ar(14.5, color: p.text)
                : Hm.latin(14.5, weight: FontWeight.w500, color: p.text),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: p.isDark ? const Color(0xFF0F1A2E) : Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              border: border(p.cardBorder),
              enabledBorder: border(p.isDark ? const Color(0xFF3FA6E6) : p.cardBorder),
              focusedBorder: border(p.accent, 1.5),
            ),
          ),
          if (segment.original.isNotEmpty) ...[
            const SizedBox(height: 4),
            line(segment.original, source, primary: false),
          ],
        ],
      );

      actions = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCommit,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.isDark ? const Color(0xFF4DB8FF) : p.accent,
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 19),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCancel,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: p.isDark ? const Color(0xFF7C8AA8) : p.accent, width: 1.5),
              ),
              child: Icon(Icons.close_rounded, color: p.isDark ? p.icon : p.accent, size: 18),
            ),
          ),
        ],
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          line(segment.translated, target, primary: true),
          if (segment.original.isNotEmpty) line(segment.original, source, primary: false),
        ],
      );

      actions = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onEdit,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(Icons.edit_outlined, color: p.icon, size: 24),
            ),
          ),
          const SizedBox(width: 2),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDelete,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(Icons.delete_outline_rounded, color: p.icon, size: 24),
            ),
          ),
        ],
      );
    }

    return FlowCard(
      radius: 16,
      selected: editing,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            if (editing)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(width: 5, color: p.isDark ? const Color(0xFF4DB8FF) : p.accent),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(editing ? 14 : 10, 10, 10, 10),
              // left-to-right in the design: time · text · actions
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    timeBox,
                    const SizedBox(width: 10),
                    Container(width: 1, height: 42, color: p.divider),
                    const SizedBox(width: 12),
                    Expanded(child: body),
                    const SizedBox(width: 8),
                    actions,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── bottom controls ─────────────────────────────────────────────────────────

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: p.isDark ? const Color(0xFF16304F) : const Color(0xFFD6E8FB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: p.isDark ? const Color(0xFF2A4A75) : const Color(0xFFBBD8F5),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('إضافة مقطع جديد', style: Hm.ar(16, weight: FontWeight.w600, color: p.text)),
            const SizedBox(width: 10),
            Icon(Icons.add_rounded, color: p.icon, size: 26),
          ],
        ),
      ),
    );
  }
}

class _UndoButton extends StatelessWidget {
  const _UndoButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: p.isDark ? const Color(0xFF16304F) : const Color(0xFFD6E8FB),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: p.isDark ? const Color(0xFF2A4A75) : const Color(0xFFBBD8F5),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('تراجع', style: Hm.ar(16.5, weight: FontWeight.w600, color: p.text)),
              const SizedBox(width: 8),
              Icon(Icons.undo_rounded, color: p.icon, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── timing dialog ───────────────────────────────────────────────────────────

class _TimeDialog extends StatefulWidget {
  const _TimeDialog({required this.start, required this.end});

  final int start;
  final int end;

  @override
  State<_TimeDialog> createState() => _TimeDialogState();
}

class _TimeDialogState extends State<_TimeDialog> {
  late int _start = widget.start;
  late int _end = widget.end;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final valid = _end > _start;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('توقيت المقطع', style: Hm.ar(18, weight: FontWeight.w700, color: p.text)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TimeStepper(
              label: 'البداية',
              seconds: _start,
              onChanged: (v) => setState(() => _start = v),
            ),
            const SizedBox(height: 12),
            _TimeStepper(
              label: 'النهاية',
              seconds: _end,
              onChanged: (v) => setState(() => _end = v),
            ),
            if (!valid)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'يجب أن تكون النهاية بعد البداية',
                  style: Hm.ar(12.5, color: const Color(0xFFE5303F)),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('إلغاء', style: Hm.ar(15, weight: FontWeight.w600, color: p.textSecondary)),
          ),
          TextButton(
            onPressed: valid ? () => Navigator.of(context).pop((_start, _end)) : null,
            child: Text(
              'حفظ',
              style: Hm.ar(
                15,
                weight: FontWeight.w700,
                color: valid ? p.accent : p.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeStepper extends StatelessWidget {
  const _TimeStepper({required this.label, required this.seconds, required this.onChanged});

  final String label;
  final int seconds;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    Widget button(IconData icon, VoidCallback onTap) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.circleFill,
              border: Border.all(color: p.circleBorder, width: 1.2),
            ),
            child: Icon(icon, color: p.icon, size: 20),
          ),
        );

    return Row(
      children: [
        Expanded(child: Text(label, style: Hm.ar(15, weight: FontWeight.w600, color: p.text))),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              button(Icons.remove_rounded, () => onChanged(math.max(0, seconds - 1))),
              SizedBox(
                width: 82,
                child: Text(
                  formatStamp(seconds),
                  textAlign: TextAlign.center,
                  style: Hm.latin(15, weight: FontWeight.w600, color: p.text),
                ),
              ),
              button(Icons.add_rounded, () => onChanged(seconds + 1)),
            ],
          ),
        ),
      ],
    );
  }
}

class _FullscreenPreviewDialog extends StatefulWidget {
  const _FullscreenPreviewDialog({
    required this.video,
    required this.position,
    required this.duration,
    required this.playing,
    required this.muted,
    required this.subtitleFor,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onMute,
  });

  final VideoPlayerController? video;
  final int position;
  final int duration;
  final bool playing;
  final bool muted;
  final String? Function(int seconds) subtitleFor;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onSeek;
  final VoidCallback onMute;

  @override
  State<_FullscreenPreviewDialog> createState() => _FullscreenPreviewDialogState();
}

class _FullscreenPreviewDialogState extends State<_FullscreenPreviewDialog> {
  late int _pos = widget.position;
  late bool _playing = widget.playing;
  late bool _muted = widget.muted;
  Timer? _sync;

  @override
  void initState() {
    super.initState();
    _sync = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (!mounted) return;
      final v = widget.video;
      if (v != null && v.value.isInitialized) {
        setState(() {
          _pos = v.value.position.inSeconds;
          _playing = v.value.isPlaying;
        });
      } else if (_playing) {
        setState(() {
          if (_pos < widget.duration) {
            _pos++;
          } else {
            _playing = false;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _sync?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sub = widget.subtitleFor(_pos);
    final max = math.max(widget.duration, 1);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (widget.video != null && widget.video!.value.isInitialized)
              Center(
                child: AspectRatio(
                  aspectRatio: widget.video!.value.aspectRatio > 0
                      ? widget.video!.value.aspectRatio
                      : 16 / 9,
                  child: VideoPlayer(widget.video!),
                ),
              )
            else
              const StudioScenery(),
            if (sub != null && sub.isNotEmpty)
              Positioned(
                left: 24,
                right: 24,
                bottom: 72,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      sub,
                      textAlign: TextAlign.center,
                      style: Hm.latin(16, weight: FontWeight.w600, height: 1.35),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 12,
              left: 12,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.fullscreen_exit_rounded, color: Colors.white, size: 30),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 12,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        widget.onTogglePlay();
                        setState(() => _playing = !_playing);
                      },
                      icon: Icon(
                        _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    Text(
                      '${formatClock(_pos)} / ${formatClock(widget.duration)}',
                      style: Hm.latin(13, weight: FontWeight.w500),
                    ),
                    Expanded(
                      child: Slider(
                        value: _pos.clamp(0, max).toDouble(),
                        max: max.toDouble(),
                        activeColor: const Color(0xFF4DA6FF),
                        onChanged: (v) {
                          widget.onSeek(v);
                          setState(() => _pos = v.round());
                        },
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        widget.onMute();
                        setState(() => _muted = !_muted);
                      },
                      icon: Icon(
                        _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
