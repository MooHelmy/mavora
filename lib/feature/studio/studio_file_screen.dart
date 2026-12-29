import 'package:flutter/material.dart';

import '../convert/conversions_store.dart';
import '../convert/convert_models.dart';
import '../convert/media_picker_service.dart';
import '../convert/widgets/convert_art.dart' show FileBadge;
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../downloads/download_item.dart';
import '../downloads/downloads_store.dart';
import '../home/home_style.dart';
import 'studio_flow.dart';
import 'studio_models.dart';
import 'studio_store.dart';
import 'widgets/studio_art.dart';
import 'widgets/studio_controls.dart';
import 'widgets/studio_widgets.dart';

enum _Source { device, library }

/// "اختيار ملف الفيديو أو الصوت" — step 1 of the studio flow.
///
/// The file can come from the device or from a previous project / item in the
/// library. "متابعة" stays disabled until the file is analysed and compatible.
class StudioFileScreen extends StatefulWidget {
  const StudioFileScreen({
    super.key,
    this.service = const RealMediaPickerService(),
  });

  final MediaPickerService service;

  @override
  State<StudioFileScreen> createState() => _StudioFileScreenState();
}

class _StudioFileScreenState extends State<StudioFileScreen> {
  static const _maxMb = 500.0;
  static const _videoExt = ['mp4', 'mov', 'mkv', 'webm'];
  static const _audioExt = ['mp3', 'wav', 'm4a', 'aac', 'flac', 'ogg'];

  PickedMedia? _file;
  bool _analyzing = false;
  bool _picking = false;
  _Source _source = _Source.device;

  String get _ext {
    final name = _file?.name ?? '';
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  /// `null` when the file fits the studio's requirements, else the reason.
  String? get _problem {
    final file = _file;
    if (file == null) return null;
    if (!_videoExt.contains(_ext) && !_audioExt.contains(_ext)) {
      return 'صيغة الملف غير مدعومة';
    }
    if (file.sizeMb > _maxMb) return 'حجم الملف أكبر من الحد المسموح (500 MB)';
    return null;
  }

  bool get _canContinue => _file != null && !_analyzing && _problem == null;

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(textDirection: TextDirection.rtl, child: Text(text)),
        ),
      );
  }

  Future<void> _pickFromDevice() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _source = _Source.device;
    });

    try {
      final file = await widget.service.pick(PickKind.any);
      if (!mounted) return;
      setState(() => _picking = false);
      if (file == null) return; // cancelled
      _setFile(file);
    } on MediaPermissionDenied {
      if (!mounted) return;
      setState(() => _picking = false);
      _toast('تم رفض إذن الوصول للملفات، يرجى منحه من إعدادات النظام');
    } catch (_) {
      if (!mounted) return;
      setState(() => _picking = false);
      _toast('تعذّر اختيار الملف، حاول مرة أخرى');
    }
  }

  Future<void> _pickFromLibrary() async {
    final options = <_LibraryMediaItem>[
      for (final p in studioStore.projects)
        _LibraryMediaItem(
          title: p.name,
          subtitle: '${p.source.arabic} ← ${p.target.arabic}',
          media: PickedMedia(
            name: p.name,
            sizeMb: p.durationSeconds / 6.0,
            isVideo: true,
            path: p.mediaPath,
          ),
        ),
      for (final d in downloadsStore.items)
        if (d.status == DownloadStatus.completed)
          _LibraryMediaItem(
            title: d.fileName,
            subtitle: '${d.chipLabel} • ${d.sizeText}',
            media: PickedMedia(
              name: d.fileName,
              sizeMb: d.sizeMb,
              isVideo: !d.isAudio,
              path: d.localPath,
            ),
          ),
      for (final c in conversionsStore.jobs)
        if (c.status == ConversionStatus.completed)
          _LibraryMediaItem(
            title: c.outputName,
            subtitle: '${c.format.label} • ${c.sizeText}',
            media: PickedMedia(
              name: c.outputName,
              sizeMb: c.sizeMb,
              isVideo: c.format.isVideo,
              path: c.outputPath ?? c.source.path,
            ),
          ),
    ];

    if (options.isEmpty) {
      _toast('لا توجد ملفات سابقة في مكتبتك بعد');
      return;
    }

    setState(() => _source = _Source.library);
    final chosen = await showModalBottomSheet<PickedMedia>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _LibrarySheet(items: options),
    );
    if (!mounted || chosen == null) return;

    _setFile(chosen);
  }

  /// Shows "--:--" / "-- MB" for a moment, like the design, then the real values.
  Future<void> _setFile(PickedMedia file) async {
    setState(() {
      _file = file;
      _analyzing = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted || !identical(_file, file)) return;
    setState(() => _analyzing = false);
  }

  void _continue() {
    final file = _file;
    if (file == null) return;
    StudioFlow.toSourceLanguage(context, StudioDraft(file: file));
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 0,
      bottomBar: const StudioNav(),
      children: [
        const StudioClapperHero(height: 138),
        const SizedBox(height: 2),
        Text(
          'اختيار ملف الفيديو أو الصوت',
          textAlign: TextAlign.center,
          style: Hm.ar(25, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 6),
        Text(
          'اختر مصدر الملف الذي تريد إنشاء ترجمة له',
          textAlign: TextAlign.center,
          style: Hm.ar(
            14.5,
            weight: FontWeight.w500,
            color: p.isDark ? const Color(0xFFDCE6F7) : const Color(0xFF1B3A8A),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 14),

        // source cards (first = right)
        SizedBox(
          height: 112,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _SourceCard(
                  icon: const Icon(Icons.folder_rounded, color: Color(0xFF2F8BFF), size: 42),
                  title: 'من جهازك',
                  subtitle: 'اختر ملف من الجهاز',
                  selected: _source == _Source.device,
                  busy: _picking,
                  onTap: _pickFromDevice,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SourceCard(
                  icon: const Icon(Icons.storage_rounded, color: Color(0xFF7C6CF0), size: 42),
                  title: 'من مكتبة Mavora',
                  subtitle: 'اختر من مشاريعك السابقة',
                  selected: _source == _Source.library,
                  busy: false,
                  onTap: _pickFromLibrary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        _SelectedFileCard(
          file: _file,
          analyzing: _analyzing,
          problem: _problem,
          onRemove: () => setState(() {
            _file = null;
            _analyzing = false;
          }),
        ),
        const SizedBox(height: 10),

        const StudioNote(
          text: 'الملفات المدعومة: MP4, MOV, MKV, WebM\nيجب أن يكون حجم الملف مناسباً لمعالجة الترجمة',
          radius: 16,
        ),
        const SizedBox(height: 14),

        StudioButton(
          label: 'متابعة',
          icon: Icons.arrow_forward_rounded,
          iconAtStart: true,
          onPressed: _canContinue ? _continue : null,
        ),
      ],
    );
  }
}

// ── source cards ────────────────────────────────────────────────────────────

class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.busy,
    required this.onTap,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final bool selected;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 18,
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 44, child: Center(child: icon)),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      maxLines: 1,
                      style: Hm.ar(15.5, weight: FontWeight.w700, color: p.text, height: 1.25),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      style: Hm.ar(12, color: p.textSecondary, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // the chevron points right in the design, so it ignores RTL
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: Center(
              child: busy
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.2, color: p.accent),
                    )
                  : Icon(
                      Icons.chevron_right_rounded,
                      color: p.icon,
                      size: 24,
                      textDirection: TextDirection.ltr,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── "الملف المحدد" ──────────────────────────────────────────────────────────

class _SelectedFileCard extends StatelessWidget {
  const _SelectedFileCard({
    required this.file,
    required this.analyzing,
    required this.problem,
    required this.onRemove,
  });

  final PickedMedia? file;
  final bool analyzing;
  final String? problem;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final file = this.file;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: [
          if (!p.isDark) BoxShadow(color: p.shadow, blurRadius: 14, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('الملف المحدد', style: Hm.ar(15, weight: FontWeight.w700, color: p.text)),
          const SizedBox(height: 8),
          if (file == null)
            Container(
              height: 74,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.isDark ? const Color(0xFF182338) : const Color(0xFFF5F8FD),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.cardBorder),
              ),
              child: Text(
                'لم يتم اختيار ملف بعد',
                style: Hm.ar(13.5, color: p.textSecondary),
              ),
            )
          else
            _FileRow(file: file, analyzing: analyzing, problem: problem, onRemove: onRemove),
        ],
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.file,
    required this.analyzing,
    required this.problem,
    required this.onRemove,
  });

  final PickedMedia file;
  final bool analyzing;
  final String? problem;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final duration = analyzing ? '--:--' : formatClock(StudioDraft(file: file).durationSeconds);
    final size = analyzing ? '-- MB' : file.sizeText;
    final metaStyle = Hm.latin(13, weight: FontWeight.w400, color: p.textSecondary, height: 1.2);

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF182338) : const Color(0xFFF5F8FD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
      ),
      // laid out left-to-right in the design: thumbnail · details · ✕
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Container(
              width: 92,
              height: 66,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.isDark ? const Color(0xFF35507A) : const Color(0xFFC9D4F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                color: p.isDark ? const Color(0xFFB4C4F5) : Colors.white,
                size: 36,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Hm.latin(15.5, weight: FontWeight.w500, color: p.text, height: 1.25),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded, color: p.textSecondary, size: 16),
                      const SizedBox(width: 4),
                      Text(duration, style: metaStyle),
                      const SizedBox(width: 8),
                      Container(width: 1, height: 14, color: p.divider),
                      const SizedBox(width: 8),
                      Icon(Icons.storage_rounded, color: p.textSecondary, size: 16),
                      const SizedBox(width: 4),
                      Flexible(child: Text(size, maxLines: 1, style: metaStyle)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _CompatPill(problem: problem),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.circleFill,
                  border: Border.all(color: p.circleBorder, width: 1.2),
                ),
                child: Icon(Icons.close_rounded, color: p.icon, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Green "متوافق مع متطلبات الاستوديو" (or a red reason).
class _CompatPill extends StatelessWidget {
  const _CompatPill({required this.problem});

  final String? problem;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final ok = problem == null;

    final Color bg;
    final Color ink;
    final Color mark;
    if (ok) {
      bg = p.isDark ? const Color(0xFF164F3B) : const Color(0xFFD9F3E7);
      ink = p.isDark ? const Color(0xFFCFF3E2) : const Color(0xFF17835A);
      mark = const Color(0xFF26C28A);
    } else {
      bg = p.isDark ? const Color(0xFF3A1B25) : const Color(0xFFFDECEF);
      ink = p.isDark ? const Color(0xFFFFB3BB) : const Color(0xFFC62839);
      mark = const Color(0xFFE5303F);
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(color: mark, shape: BoxShape.circle),
              child: Icon(
                ok ? Icons.check_rounded : Icons.close_rounded,
                color: Colors.white,
                size: 13,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                problem ?? 'متوافق مع متطلبات الاستوديو',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Hm.ar(12, weight: FontWeight.w600, color: ink, height: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── library bottom sheet ────────────────────────────────────────────────────

class _LibraryMediaItem {
  const _LibraryMediaItem({
    required this.title,
    required this.subtitle,
    required this.media,
  });

  final String title;
  final String subtitle;
  final PickedMedia media;
}

class _LibrarySheet extends StatelessWidget {
  const _LibrarySheet({required this.items});

  final List<_LibraryMediaItem> items;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final media = MediaQuery.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.6),
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + media.padding.bottom),
        decoration: BoxDecoration(
          color: p.isDark ? const Color(0xFF0E1A30) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border.all(color: p.cardBorder, width: 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: p.radioIdle.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'اختر من مكتبة Mavora',
              style: Hm.ar(18, weight: FontWeight.w700, color: p.text),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final entry = items[i];
                  return FlowCard(
                    radius: 16,
                    height: 62,
                    onTap: () => Navigator.of(context).pop(entry.media),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        children: [
                          FileBadge(
                            width: 30,
                            colors: entry.media.isVideo
                                ? const [Color(0xFF6C7BFF), Color(0xFF4B4FE0)]
                                : FileBadge.purple,
                            icon: entry.media.isVideo
                                ? Icons.play_arrow_rounded
                                : Icons.music_note_rounded,
                            shadow: false,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Hm.latin(15, weight: FontWeight.w600, color: p.text, height: 1.2),
                                ),
                                Text(
                                  entry.subtitle,
                                  textDirection: TextDirection.rtl,
                                  style: Hm.ar(12, color: p.textSecondary, height: 1.3),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
