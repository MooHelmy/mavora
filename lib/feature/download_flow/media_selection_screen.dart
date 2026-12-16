import 'package:flutter/material.dart';

import '../home/home_style.dart';
import 'download_flow.dart';
import 'flow_palette.dart';
import 'media_models.dart';
import 'widgets/flow_controls.dart';
import 'widgets/flow_scaffold.dart';
import 'widgets/media_thumbnail.dart';

/// "اختيار الوسائط" — guided path, step 1: choose video / audio / backup.
class MediaSelectionScreen extends StatefulWidget {
  const MediaSelectionScreen({super.key, required this.info});

  final MediaInfo info;

  @override
  State<MediaSelectionScreen> createState() => _MediaSelectionScreenState();
}

class _MediaSelectionScreenState extends State<MediaSelectionScreen> {
  int _selected = 0;

  void _continue() {
    DownloadFlow.toQualitySelection(
      context,
      widget.info,
      widget.info.options[_selected].kind,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final info = widget.info;

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 32,
      children: [
        _SourceCard(info: info),
        const SizedBox(height: 28),
        Text(
          'اختيار الوسائط',
          textAlign: TextAlign.center,
          style: Hm.ar(29, weight: FontWeight.w700, color: p.text, height: 1.25),
        ),
        const SizedBox(height: 10),
        Text(
          'اختر نوع الوسائط الذي تريد تحميله من المصدر',
          textAlign: TextAlign.center,
          style: Hm.ar(
            15,
            color: p.isDark ? const Color(0xFFD5DCEB) : p.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 21),

        for (var i = 0; i < info.options.length; i++) ...[
          if (i > 0) const SizedBox(height: 13),
          _MediaRow(
            option: info.options[i],
            selected: i == _selected,
            tall: i == 0,
            onTap: () => setState(() => _selected = i),
          ),
        ],
        const SizedBox(height: 48),

        FlowPrimaryButton(
          label: 'متابعة',
          icon: Icons.chevron_right_rounded,
          iconAtStart: true,
          height: 54,
          onPressed: _continue,
        ),
      ],
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.info});

  final MediaInfo info;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 22,
      height: 136,
      padding: const EdgeInsets.all(6),
      fill: p.isDark ? p.card : const Color(0xFFEEF4FF),
      child: Row(
        children: [
          // text (right side in RTL)
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SourceChip(name: info.source),
                  const SizedBox(height: 10),
                  Text(
                    info.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Hm.ar(19, weight: FontWeight.w700, color: p.text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    info.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Hm.ar(12.5, color: p.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          // thumbnail (left side)
          SizedBox(
            width: 195,
            child: MediaThumbnail(
              imageUrl: info.thumbnailUrl,
              duration: info.duration,
              playSize: 46,
              radius: 18,
              durationAlignment: Alignment.bottomLeft,
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF1E2A44) : const Color(0xFFDDEBFF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF2F8BFF),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 8),
          Text(name, style: Hm.latin(13.5, weight: FontWeight.w500, color: p.text, height: 1.1)),
        ],
      ),
    );
  }
}

class _MediaRow extends StatelessWidget {
  const _MediaRow({
    required this.option,
    required this.selected,
    required this.tall,
    required this.onTap,
  });

  final MediaOption option;
  final bool selected;
  final bool tall;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final isAudio = option.kind == MediaKind.audio;
    final typeColor = isAudio ? const Color(0xFF8E5BFF) : const Color(0xFF2F9BFF);

    return FlowCard(
      radius: 22,
      height: tall ? 91 : 84,
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          FlowRadio(selected: selected, size: 26),
          const SizedBox(width: 14),

          // type: icon + label
          SizedBox(
            width: 52,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isAudio ? Icons.music_note_rounded : Icons.videocam_rounded,
                  color: typeColor,
                  size: 32,
                ),
                const SizedBox(height: 4),
                Text(
                  isAudio ? 'صوت' : 'فيديو',
                  style: Hm.ar(15, weight: FontWeight.w700, color: p.text, height: 1.1),
                ),
              ],
            ),
          ),

          // title + details
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  option.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Hm.ar(16.5, weight: FontWeight.w700, color: p.text),
                ),
                const SizedBox(height: 6),
                Text(
                  option.details,
                  textDirection: TextDirection.rtl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Hm.ar(13, color: p.textSecondary),
                ),
              ],
            ),
          ),

          _KindTile(kind: option.kind, selected: selected),
        ],
      ),
    );
  }
}

/// The 60 x 60 tile on the left of every media row.
class _KindTile extends StatelessWidget {
  const _KindTile({required this.kind, required this.selected});

  final MediaKind kind;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    late final List<Color> colors;
    late final IconData icon;
    late final Color iconColor;

    switch (kind) {
      case MediaKind.video:
        colors = const [Color(0xFF63BAFF), Color(0xFF2A7DE8)];
        icon = Icons.landscape_rounded;
        iconColor = Colors.white;
      case MediaKind.audio:
        colors = p.isDark
            ? const [Color(0xFF4A38A8), Color(0xFF2B1F78)]
            : const [Color(0xFFEFE8FF), Color(0xFFDCD0FF)];
        icon = Icons.music_note_rounded;
        iconColor = p.isDark ? const Color(0xFFC9B8FF) : const Color(0xFF7B52F0);
      case MediaKind.backup:
        colors = p.isDark
            ? const [Color(0xFF1F4382), Color(0xFF15305F)]
            : const [Color(0xFFE6F1FF), Color(0xFFD3E6FF)];
        icon = Icons.videocam_rounded;
        iconColor = const Color(0xFF2F8BFF);
    }

    return Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Icon(icon, color: iconColor, size: 34),
    );
  }
}
