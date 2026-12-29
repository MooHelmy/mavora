import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/app_storage.dart';
import '../../core/ffmpeg_service.dart';
import '../../core/service_config.dart';
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import '../notifications/notifications_screen.dart';
import 'studio_flow.dart';
import 'studio_models.dart';
import 'studio_store.dart';
import 'widgets/studio_art.dart';
import 'widgets/studio_controls.dart';
import 'widgets/studio_widgets.dart';

/// "تصدير الترجمة" — last step: file name, SRT / VTT / burned-in, text style.
///
/// SRT and VTT are written to a temp file and handed to the system share
/// sheet. Burning the subtitles into the video is *simulated* — it needs an
/// FFmpeg package (e.g. `ffmpeg_kit_flutter`); see [_export].
class SubtitleExportScreen extends StatefulWidget {
  const SubtitleExportScreen({super.key, required this.project});

  final StudioProject project;

  @override
  State<SubtitleExportScreen> createState() => _SubtitleExportScreenState();
}

class _SubtitleExportScreenState extends State<SubtitleExportScreen> {
  static const _fonts = ['افتراضي', 'Cairo', 'Tajawal', 'Inter'];
  static const _sizes = ['صغير', 'متوسط', 'كبير'];
  static const _colors = ['أبيض', 'أصفر', 'أزرق سماوي', 'أخضر'];

  late final TextEditingController _name = TextEditingController(
    text: '${widget.project.baseName}_subtitles',
  );

  ExportMethod _method = ExportMethod.srt;
  bool _formatOpen = true;
  String? _font;
  String? _size;
  String? _color;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _snack(ScaffoldMessengerState messenger, String text) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(text),
          ),
        ),
      );
  }

  Future<void> _export() async {
    if (_busy) return;

    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final project = widget.project;
    final typed = _name.text.trim();
    final name = typed.isEmpty ? '${project.baseName}_subtitles' : typed;

    setState(() => _busy = true);

    try {
      final exportsDir = await AppStorage.exportsDir();
      final safeName = AppStorage.sanitizeFileName(name);

      if (_method == ExportMethod.burn) {
        final mediaPath = project.mediaPath;
        final srtFile = File('${exportsDir.path}${Platform.pathSeparator}$safeName.srt');
        await srtFile.writeAsString(project.buildSubtitleFile(ExportMethod.srt));

        var burned = false;
        final outVideo = File('${exportsDir.path}${Platform.pathSeparator}${safeName}_subtitled.mp4');

        // 1. Try on-device FFmpeg subtitle burn-in first.
        if (FfmpegService.isSupported && mediaPath != null && File(mediaPath).existsSync()) {
          burned = await FfmpegService.burnSubtitles(
            videoPath: mediaPath,
            srtPath: srtFile.path,
            outputPath: outVideo.path,
            fontName: _font,
            sizeLabel: _size,
            colorLabel: _color,
          );
          if (burned && outVideo.existsSync()) {
            project.exportedPath = outVideo.path;
            await SharePlus.instance.share(
              ShareParams(
                files: [XFile(outVideo.path, mimeType: 'video/mp4')],
                subject: '${safeName}_subtitled.mp4',
                sharePositionOrigin: origin,
              ),
            );
          }
        }

        // 2. Fallback to custom FFmpeg backend if configured.
        if (!burned && serviceConfig.hasMediaBackend && mediaPath != null && File(mediaPath).existsSync()) {
          final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
          try {
            final uri = Uri.parse('${serviceConfig.mediaBackendUrl}/burn-subtitles');
            final req = await client.postUrl(uri);
            final boundary = '----mavora${DateTime.now().microsecondsSinceEpoch}';
            req.headers.set('content-type', 'multipart/form-data; boundary=$boundary');

            void part(String name, String value) {
              req.add(utf8.encode(
                '--$boundary\r\n'
                'Content-Disposition: form-data; name="$name"\r\n\r\n'
                '$value\r\n',
              ));
            }

            part('srt', project.buildSubtitleFile(ExportMethod.srt));
            part('font', _font ?? 'default');
            part('size', _size ?? 'medium');
            part('color', _color ?? 'white');

            req.add(utf8.encode(
              '--$boundary\r\n'
              'Content-Disposition: form-data; name="video"; filename="input.mp4"\r\n'
              'Content-Type: video/mp4\r\n\r\n',
            ));
            await req.addStream(File(mediaPath).openRead());
            req.add(utf8.encode('\r\n--$boundary--\r\n'));

            final res = await req.close().timeout(const Duration(minutes: 10));
            if (res.statusCode >= 200 && res.statusCode < 300) {
              final bytes = <int>[];
              await for (final c in res) {
                bytes.addAll(c);
              }
              await outVideo.writeAsBytes(bytes);
              burned = true;
              project.exportedPath = outVideo.path;
              await SharePlus.instance.share(
                ShareParams(
                  files: [XFile(outVideo.path, mimeType: 'video/mp4')],
                  subject: '${safeName}_subtitled.mp4',
                  sharePositionOrigin: origin,
                ),
              );
            }
          } finally {
            client.close(force: true);
          }
        }

        // 3. Fallback to sharing companion SRT file when no video file/FFmpeg is available.
        if (!burned) {
          project.exportedPath = srtFile.path;
          await SharePlus.instance.share(
            ShareParams(
              files: [XFile(srtFile.path, mimeType: 'application/x-subrip')],
              subject: '$name.srt',
              sharePositionOrigin: origin,
            ),
          );
        }
      } else {
        final srt = _method == ExportMethod.srt;
        final ext = srt ? 'srt' : 'vtt';
        final content = project.buildSubtitleFile(_method);

        final file = File('${exportsDir.path}${Platform.pathSeparator}$safeName.$ext');
        await file.writeAsString(content);
        project.exportedPath = file.path;

        // Also offer system save dialog on supported platforms or share directly.
        try {
          await FilePicker.saveFile(
            dialogTitle: 'حفظ ملف الترجمة',
            fileName: '$safeName.$ext',
            bytes: utf8.encode(content),
          );
        } catch (_) {}

        final result = await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile(
                file.path,
                mimeType: srt ? 'application/x-subrip' : 'text/vtt',
              ),
            ],
            subject: '$name.$ext',
            sharePositionOrigin: origin,
          ),
        );

        if (!mounted) return;
        if (result.status == ShareResultStatus.dismissed && project.exportedPath == null) {
          setState(() => _busy = false);
          return;
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(messenger, 'تعذّر تصدير الملف، حاول مرة أخرى');
      return;
    }

    if (!mounted) return;
    project.exportedAs = _method;
    studioStore.saveProject(project);
    notificationsStore.add(
      AppNotification(
        id: 'notif-exp-${DateTime.now().millisecondsSinceEpoch}',
        title: 'تم تصدير الترجمة',
        body: 'تم تصدير ملف "$name" بنجاح.',
        time: DateTime.now(),
        icon: Icons.subtitles_rounded,
        color: const Color(0xFF1FB58C),
      ),
    );

    // Export → back to the studio home (the project shows there as exported).
    StudioFlow.backToHome(context);
    _snack(messenger, 'تم تصدير الترجمة بنجاح');
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 4,
      bottomBar: const StudioNav(),
      children: [
        Text(
          'تصدير الترجمة',
          textAlign: TextAlign.center,
          style: Hm.ar(27, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 12),
        _SummaryCard(project: widget.project),
        const SizedBox(height: 14),

        const StudioLabel('اسم الملف الناتج'),
        const SizedBox(height: 8),
        _NameField(controller: _name),
        const SizedBox(height: 14),

        const StudioLabel('اختر طريقة التصدير'),
        const SizedBox(height: 8),
        _MethodTile(
          badge: const SubtitleFormatBadge(label: 'SRT'),
          title: 'ملف SRT',
          subtitle: 'تصدير ملف ترجمة منفصل بصيغة SRT',
          selected: _method == ExportMethod.srt,
          onTap: () => setState(() => _method = ExportMethod.srt),
        ),
        const SizedBox(height: 8),
        _MethodTile(
          badge: const SubtitleFormatBadge(label: 'VTT', second: true),
          title: 'ملف VTT',
          subtitle: 'تصدير ملف ترجمة منفصل بصيغة VTT',
          selected: _method == ExportMethod.vtt,
          onTap: () => setState(() => _method = ExportMethod.vtt),
        ),
        const SizedBox(height: 8),
        _MethodTile(
          badge: const FilmStripIcon(width: 54),
          title: 'حرق الترجمة داخل الفيديو',
          subtitle: 'إضافة الترجمة إلى الفيديو نفسه',
          selected: _method == ExportMethod.burn,
          onTap: () => setState(() => _method = ExportMethod.burn),
        ),
        const SizedBox(height: 10),

        _FormatOptions(
          open: _formatOpen,
          onToggle: () => setState(() => _formatOpen = !_formatOpen),
          chips: [
            _DropChip(
              icon: Icons.title_rounded,
              label: 'الخط',
              value: _font,
              items: _fonts,
              onSelected: (v) => setState(() => _font = v),
            ),
            _DropChip(
              icon: Icons.text_fields_rounded,
              label: 'الحجم',
              value: _size,
              items: _sizes,
              onSelected: (v) => setState(() => _size = v),
            ),
            _DropChip(
              icon: Icons.palette_outlined,
              label: 'اللون',
              value: _color,
              items: _colors,
              onSelected: (v) => setState(() => _color = v),
            ),
          ],
        ),
        const SizedBox(height: 12),

        StudioButton(
          label: 'تصدير',
          icon: Icons.file_download_outlined,
          iconAtStart: true,
          loading: _busy,
          onPressed: _export,
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline_rounded, color: p.accent, size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'سيتم معالجة الطلب بسرعة للحصول على ملف الترجمة',
                style: Hm.ar(12.5, color: p.text, height: 1.4),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── languages summary ───────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.project});

  final StudioProject project;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    Widget language(String label, String name) => Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Hm.ar(
              13,
              weight: FontWeight.w500,
              color: p.textSecondary,
              height: 1.3,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name,
              maxLines: 1,
              style: Hm.ar(
                20,
                weight: FontWeight.w700,
                color: p.text,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p.isDark
              ? const [Color(0xFF1B2E4D), Color(0xFF16253F)]
              : const [Color(0xFFE6F1FF), Color(0xFFD9E9FD)],
        ),
        border: Border.all(color: p.cardBorder, width: 1.2),
      ),
      // laid out left-to-right in the design: clapperboard · target ← source
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            const BlueClapper(width: 62),
            const SizedBox(width: 10),
            Expanded(
              child: Row(
                children: [
                  language('لغة الترجمة', project.target.arabic),
                  Icon(Icons.arrow_back_rounded, color: p.accent, size: 28),
                  language('اللغة الأصلية', project.source.arabic),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── output file name ────────────────────────────────────────────────────────

class _NameField extends StatelessWidget {
  const _NameField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    OutlineInputBorder border(Color color, [double width = 1.2]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return SizedBox(
      height: 50,
      // pencil on the left and the text starting after it, like the design
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          controller: controller,
          cursorColor: p.accent,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'[\\/:*?"<>|]')),
          ],
          style: Hm.latin(16, weight: FontWeight.w500, color: p.text),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: p.isDark
                ? const Color(0xFF182338)
                : const Color(0xFFF3F7FD),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Icon(Icons.edit_outlined, color: p.icon, size: 22),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            border: border(p.cardBorder),
            enabledBorder: border(p.cardBorder),
            focusedBorder: border(p.accent, 1.6),
          ),
        ),
      ),
    );
  }
}

// ── export method ───────────────────────────────────────────────────────────

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final Widget badge;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 16,
      height: 72,
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      // badge on the left, radio on the right (as in the design)
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            SizedBox(width: 56, child: Center(child: badge)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    textDirection: TextDirection.rtl,
                    style: Hm.ar(
                      16.5,
                      weight: FontWeight.w700,
                      color: p.text,
                      height: 1.25,
                    ),
                  ),
                  Text(
                    subtitle,
                    textDirection: TextDirection.rtl,
                    style: Hm.ar(13, color: p.textSecondary, height: 1.35),
                  ),
                ],
              ),
            ),
            FlowRadio(selected: selected),
          ],
        ),
      ),
    );
  }
}

// ── "خيارات تنسيق النص" ─────────────────────────────────────────────────────

class _FormatOptions extends StatelessWidget {
  const _FormatOptions({
    required this.open,
    required this.onToggle,
    required this.chips,
  });

  final bool open;
  final VoidCallback onToggle;

  /// Font · size · colour (first = right).
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Container(
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF111B2E) : const Color(0xFFE9F2FE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: SizedBox(
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    'خيارات تنسيق النص',
                    style: Hm.ar(15.5, weight: FontWeight.w700, color: p.text),
                  ),
                  Positioned(
                    right: 12,
                    child: Icon(
                      open
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: p.icon,
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    child: Row(
                      children: [
                        for (var i = 0; i < chips.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(child: chips[i]),
                        ],
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// A small drop-down: icon on the right, label (or the chosen value), ⌄ on the left.
class _DropChip extends StatelessWidget {
  const _DropChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.items,
    required this.onSelected,
  });

  final IconData icon;
  final String label;
  final String? value;
  final List<String> items;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final fill = p.isDark ? const Color(0xFF1A2438) : Colors.white;

    return PopupMenuButton<String>(
      onSelected: onSelected,
      position: PopupMenuPosition.under,
      color: fill,
      itemBuilder: (_) => [
        for (final item in items)
          PopupMenuItem<String>(
            value: item,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(item, style: Hm.ar(14, color: p.text)),
            ),
          ),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.cardBorder, width: 1.2),
        ),
        child: Row(
          children: [
            Icon(icon, color: p.icon, size: 20),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                value ?? label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Hm.ar(13.5, weight: FontWeight.w500, color: p.text),
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded, color: p.icon, size: 20),
          ],
        ),
      ),
    );
  }
}
