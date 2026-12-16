import 'package:flutter/material.dart';

import '../home/home_style.dart';
import 'download_flow.dart';
import 'flow_palette.dart';
import 'media_models.dart';
import 'widgets/flow_controls.dart';
import 'widgets/flow_scaffold.dart';
import 'widgets/media_thumbnail.dart';

/// "جودة الفيديو المتاحة" — last step: pick the quality, then "متابعة"
/// queues the download.
class QualitySelectionScreen extends StatefulWidget {
  const QualitySelectionScreen({super.key, required this.info, required this.kind});

  final MediaInfo info;
  final MediaKind kind;

  @override
  State<QualitySelectionScreen> createState() => _QualitySelectionScreenState();
}

class _QualitySelectionScreenState extends State<QualitySelectionScreen> {
  int _selected = 0;

  List<VideoQuality> get _qualities => widget.info.qualitiesFor(widget.kind);
  VideoQuality get _quality => _qualities[_selected];

  void _continue() {
    DownloadFlow.startDownload(
      context,
      DownloadRequest(info: widget.info, kind: widget.kind, quality: _quality),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final info = widget.info;
    final isAudio = widget.kind == MediaKind.audio;

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 16,
      horizontalPadding: 22,
      children: [
        SizedBox(
          height: 169,
          child: MediaThumbnail(
            imageUrl: info.thumbnailUrl,
            duration: info.duration,
            playSize: 58,
            radius: 20,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          info.title,
          textAlign: TextAlign.center,
          style: Hm.ar(22, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 4),
        Text(
          info.description,
          textAlign: TextAlign.center,
          style: Hm.ar(14, color: p.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 10),
        Divider(height: 1, thickness: 1, color: p.divider),
        const SizedBox(height: 6),

        // estimated size
        FlowCard(
          radius: 16,
          height: 47,
          fill: p.softFill,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(Icons.storage_rounded, color: p.accent, size: 26),
              const SizedBox(width: 10),
              Text(
                'الحجم التقديري',
                style: Hm.ar(14.5, weight: FontWeight.w500, color: p.text),
              ),
              const Spacer(),
              Text(
                _quality.sizeText,
                style: Hm.latin(25, weight: FontWeight.w700, color: p.accent, height: 1.1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Divider(height: 1, thickness: 1, color: p.divider),
        const SizedBox(height: 13),

        FlowSectionTitle(
          icon: Icons.settings_rounded,
          text: isAudio ? 'جودة الصوت المتاحة' : 'جودة الفيديو المتاحة',
        ),
        const SizedBox(height: 11),

        for (var i = 0; i < _qualities.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          _QualityRow(
            quality: _qualities[i],
            selected: i == _selected,
            onTap: () => setState(() => _selected = i),
          ),
        ],
        const SizedBox(height: 17),

        FlowPrimaryButton(
          label: 'متابعة',
          icon: Icons.file_download_outlined,
          height: 51,
          onPressed: _continue,
        ),
        const SizedBox(height: 13),
        const FlowInfoPill(
          text: 'يمكنك تغيير الجودة لاحقاً من قائمة التنزيلات',
          height: 39,
          radius: 16,
        ),
      ],
    );
  }
}

class _QualityRow extends StatelessWidget {
  const _QualityRow({
    required this.quality,
    required this.selected,
    required this.onTap,
  });

  final VideoQuality quality;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 16,
      height: 48,
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Text(
            quality.sizeText,
            style: Hm.latin(17, weight: FontWeight.w400, color: p.text),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
            ),
          ),
          Text(
            quality.label,
            style: Hm.latin(17, weight: FontWeight.w400, color: p.text),
          ),
          const Spacer(),
          FlowRadio(selected: selected),
        ],
      ),
    );
  }
}
