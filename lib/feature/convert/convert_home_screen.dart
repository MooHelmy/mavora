import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import '../library/library_screen.dart';
import 'conversions_store.dart';
import 'convert_flow.dart';
import 'convert_models.dart';
import 'widgets/convert_art.dart';
import 'widgets/convert_nav.dart';

/// "تحويل الوسائط" — start a conversion or reopen a recent one.
class ConvertHomeScreen extends StatelessWidget {
  const ConvertHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 6,
      bottomBar: const ConvertNav(),
      children: [
        const ConvertHomeHero(height: 152),
        const SizedBox(height: 4),
        Text(
          'تحويل الوسائط',
          textAlign: TextAlign.center,
          style: Hm.ar(28, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 14),
        FlowPrimaryButton(
          label: 'اختيار ملف',
          icon: Icons.folder_rounded,
          iconAtStart: true,
          height: 54,
          onPressed: () => ConvertFlow.toPicker(context, ConvertPreset.any),
        ),
        const SizedBox(height: 18),

        // shortcut cards (first = right)
        SizedBox(
          height: 160,
          child: Row(
            children: [
              Expanded(
                child: _PresetCard(
                  icon: const FileBadge(
                    width: 34,
                    colors: FileBadge.blue,
                    icon: Icons.play_arrow_rounded,
                    shadow: false,
                  ),
                  title: 'فيديو إلى\nMP3',
                  subtitle: 'تحويل الفيديو\nإلى MP3',
                  onTap: () => ConvertFlow.toPicker(context, ConvertPreset.videoToMp3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PresetCard(
                  icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF2F8BFF), size: 40),
                  title: 'فيديو إلى\nصوت',
                  subtitle: 'استخراج الصوت\nمن الفيديو',
                  onTap: () => ConvertFlow.toPicker(context, ConvertPreset.videoToAudio),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PresetCard(
                  icon: const FileBadge(
                    width: 34,
                    colors: FileBadge.purple,
                    icon: Icons.music_note_rounded,
                    shadow: false,
                  ),
                  title: 'تحويل صيغ\nالصوت',
                  subtitle: 'MP3, WAV, وغيرها',
                  onTap: () => ConvertFlow.toPicker(context, ConvertPreset.audioToAudio),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // recent conversions
        Row(
          children: [
            Icon(Icons.schedule_rounded, color: p.isDark ? p.accent : const Color(0xFF1B3A8A), size: 26),
            const SizedBox(width: 8),
            Text('عمليات التحويل الأخيرة', style: Hm.ar(16.5, weight: FontWeight.w700, color: p.text)),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => LibraryScreen.open(context, tab: LibraryTab.conversions),
              child: Row(
                children: [
                  Text('عرض الكل', style: Hm.ar(14.5, weight: FontWeight.w500, color: p.accent)),
                  const SizedBox(width: 2),
                  // chevron_right flips in RTL → points left like the design
                  Icon(Icons.chevron_right_rounded, color: p.accent, size: 22),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: conversionsStore,
          builder: (context, _) {
            final jobs = conversionsStore.recent.take(3).toList();
            return Column(
              children: [
                for (var i = 0; i < jobs.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _RecentTile(job: jobs[i]),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 20,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 10),
      child: Column(
        children: [
          SizedBox(height: 42, child: Center(child: icon)),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Hm.ar(15, weight: FontWeight.w700, color: p.text, height: 1.3),
          ),
          const Spacer(),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Hm.ar(11.5, color: p.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.job});

  final ConversionJob job;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 18,
      height: 56,
      onTap: () => ConvertFlow.openResult(context, job.id),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      // The design lays this row out left-to-right: icon · text · check.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            FileBadge(
              width: 31,
              colors: job.source.isVideo && !job.format.isVideo ? FileBadge.blue : FileBadge.purple,
              icon: job.source.isVideo && !job.format.isVideo
                  ? Icons.play_arrow_rounded
                  : Icons.music_note_rounded,
              shadow: false,
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.outputName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Hm.latin(16, weight: FontWeight.w600, color: p.text, height: 1.2),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${job.sizeText} • تم التحويل بنجاح',
                    textDirection: TextDirection.rtl,
                    style: Hm.ar(12, color: p.textSecondary, height: 1.2),
                  ),
                ],
              ),
            ),
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(color: Color(0xFF1FB58C), shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}
