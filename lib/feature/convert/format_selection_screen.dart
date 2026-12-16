import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import 'convert_flow.dart';
import 'convert_models.dart';
import 'widgets/convert_art.dart';
import 'widgets/convert_nav.dart';

/// "صيغة الإخراج" — choose what to convert the file to.
class FormatSelectionScreen extends StatefulWidget {
  const FormatSelectionScreen({
    super.key,
    required this.file,
    this.preset = ConvertPreset.any,
  });

  final PickedMedia file;
  final ConvertPreset preset;

  @override
  State<FormatSelectionScreen> createState() => _FormatSelectionScreenState();
}

class _FormatSelectionScreenState extends State<FormatSelectionScreen> {
  late OutputFormat _format = _defaultFormat();

  OutputFormat _defaultFormat() {
    final file = widget.file;
    if (!file.isVideo) {
      return file.name.toLowerCase().endsWith('.mp3') ? OutputFormat.wav : OutputFormat.mp3;
    }
    return switch (widget.preset) {
      ConvertPreset.videoToMp3 || ConvertPreset.videoToAudio => OutputFormat.mp3,
      _ => OutputFormat.mp4,
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final file = widget.file;

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 2,
      bottomBar: const ConvertNav(),
      children: [
        Text(
          'صيغة الإخراج',
          textAlign: TextAlign.center,
          style: Hm.ar(26, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 10),

        // selected file
        Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: p.isDark
                  ? const [Color(0xFF1D3454), Color(0xFF172A46)]
                  : const [Color(0xFFDCEBFD), Color(0xFFCFE3FB)],
            ),
            border: Border.all(
              color: p.isDark ? const Color(0xFF3B6AA8) : const Color(0xFFB9D6F8),
              width: 1.2,
            ),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                FileBadge(
                  width: 40,
                  colors: const [Color(0xFF6C7BFF), Color(0xFF4B4FE0)],
                  icon: file.isVideo ? Icons.play_arrow_rounded : Icons.music_note_rounded,
                  shadow: false,
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('الملف المحدد', style: Hm.ar(19, weight: FontWeight.w700, color: p.text, height: 1.3)),
                      Text(
                        '${file.name} • ${file.sizeText}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Hm.latin(12, weight: FontWeight.w400, color: p.textSecondary, height: 1.3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        if (file.isVideo) ...[
          FlowSectionTitle(icon: Icons.videocam_rounded, text: 'صيغ الفيديو', size: 17),
          const SizedBox(height: 8),
          _FormatGrid(
            formats: const [
              OutputFormat.mkv,
              OutputFormat.mp4,
              OutputFormat.webm,
              OutputFormat.mov,
            ],
            selected: _format,
            onSelect: (f) => setState(() => _format = f),
          ),
          const SizedBox(height: 12),
        ],

        FlowSectionTitle(icon: Icons.music_note_rounded, text: 'صيغ الصوت', size: 17),
        const SizedBox(height: 8),
        _FormatGrid(
          formats: const [
            OutputFormat.wav,
            OutputFormat.mp3,
            OutputFormat.flac,
            OutputFormat.m4a,
          ],
          selected: _format,
          onSelect: (f) => setState(() => _format = f),
        ),
        const SizedBox(height: 8),
        _FormatCard(
          format: OutputFormat.aac,
          selected: _format == OutputFormat.aac,
          centered: true,
          onTap: () => setState(() => _format = OutputFormat.aac),
        ),
        const SizedBox(height: 10),

        const FlowInfoPill(
          text: 'تظهر الصيغ المتوافقة مع الملف والمنصة فقط',
          height: 36,
          radius: 14,
        ),
        const SizedBox(height: 10),

        FlowPrimaryButton(
          label: 'متابعة',
          icon: Icons.arrow_forward_rounded,
          iconAtStart: true,
          height: 48,
          onPressed: () => ConvertFlow.toSettings(context, file, _format),
        ),
      ],
    );
  }
}

/// Two formats per row, laid out left-to-right like the design.
class _FormatGrid extends StatelessWidget {
  const _FormatGrid({
    required this.formats,
    required this.selected,
    required this.onSelect,
  });

  final List<OutputFormat> formats;
  final OutputFormat selected;
  final ValueChanged<OutputFormat> onSelect;

  @override
  Widget build(BuildContext context) {
    final rows = <List<OutputFormat>>[];
    for (var i = 0; i < formats.length; i += 2) {
      rows.add(formats.sublist(i, i + 2 > formats.length ? formats.length : i + 2));
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) const SizedBox(height: 8),
            Row(
              children: [
                for (var c = 0; c < rows[r].length; c++) ...[
                  if (c > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _FormatCard(
                      format: rows[r][c],
                      selected: selected == rows[r][c],
                      onTap: () => onSelect(rows[r][c]),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FormatCard extends StatelessWidget {
  const _FormatCard({
    required this.format,
    required this.selected,
    required this.onTap,
    this.centered = false,
  });

  final OutputFormat format;
  final bool selected;
  final VoidCallback onTap;
  final bool centered;

  IconData get _icon => switch (format) {
        OutputFormat.mkv || OutputFormat.mov => Icons.theaters_outlined,
        OutputFormat.mp4 => Icons.play_circle_outline_rounded,
        OutputFormat.webm => Icons.smart_display_outlined,
        OutputFormat.wav => Icons.graphic_eq_rounded,
        _ => Icons.music_note_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    final texts = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(format.label, style: Hm.latin(18, weight: FontWeight.w700, color: p.text, height: 1.2)),
        Text(
          format.description,
          textDirection: TextDirection.rtl,
          style: Hm.ar(12, color: p.textSecondary, height: 1.3),
        ),
      ],
    );

    final trailing = selected
        ? Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 19),
          )
        : Icon(_icon, size: 30, color: p.accent.withValues(alpha: p.isDark ? 0.55 : 0.5));

    return FlowCard(
      radius: 16,
      height: centered ? 52 : 62,
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: centered
          ? Stack(
              alignment: Alignment.center,
              children: [
                texts,
                Align(alignment: Alignment.centerRight, child: trailing),
              ],
            )
          : Row(
              children: [
                Expanded(child: texts),
                trailing,
              ],
            ),
    );
  }
}
