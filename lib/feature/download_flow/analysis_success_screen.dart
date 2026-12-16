import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../home/home_style.dart';
import 'download_flow.dart';
import 'flow_palette.dart';
import 'media_models.dart';
import 'widgets/flow_controls.dart';
import 'widgets/flow_scaffold.dart';
import 'widgets/media_thumbnail.dart';

/// "تم تحليل الرابط بنجاح!" — quick path: pick a quality and download.
class AnalysisSuccessScreen extends StatefulWidget {
  const AnalysisSuccessScreen({super.key, required this.info});

  final MediaInfo info;

  @override
  State<AnalysisSuccessScreen> createState() => _AnalysisSuccessScreenState();
}

class _AnalysisSuccessScreenState extends State<AnalysisSuccessScreen> {
  int _selected = 0;

  VideoQuality get _quality => widget.info.videoQualities[_selected];

  void _download() {
    DownloadFlow.startDownload(
      context,
      DownloadRequest(info: widget.info, kind: MediaKind.video, quality: _quality),
    );
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: widget.info.url));
    if (!mounted) return;
    _toast('تم نسخ الرابط');
  }

  Future<void> _share() async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: widget.info.url,
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(message),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final info = widget.info;

    return FlowScaffold(
      trailing: FlowTrailing.home,
      logoLift: 12,
      headerGap: 8,
      children: [
        const _SuccessBadge(),
        const SizedBox(height: 8),
        Text(
          'تم تحليل الرابط بنجاح!',
          textAlign: TextAlign.center,
          style: Hm.ar(24, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 5),
        Text(
          'يمكنك الآن اختيار الجودة المناسبة وتحميل الفيديو',
          textAlign: TextAlign.center,
          style: Hm.ar(
            14.5,
            color: p.isDark ? const Color(0xFFD5DCEB) : p.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 18),

        // video card (thumbnail on the left, English title like the design)
        FlowCard(
          radius: 20,
          height: 120,
          padding: const EdgeInsets.all(6),
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              SizedBox(
                width: 189,
                child: MediaThumbnail(
                  imageUrl: info.thumbnailUrl,
                  duration: info.duration,
                  playSize: 42,
                  radius: 16,
                  durationAlignment: Alignment.bottomRight,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.englishTitle ?? info.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Hm.latin(19, weight: FontWeight.w600, color: p.text),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_quality.label.split(' ').first} • ${_quality.sizeText}',
                      style: Hm.latin(14.5, weight: FontWeight.w400, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        const FlowSectionTitle(
          icon: Icons.layers_rounded,
          text: 'خيارات التحميل المتاحة',
          size: 16.5,
        ),
        const SizedBox(height: 8),

        for (var i = 0; i < info.videoQualities.length; i++) ...[
          if (i > 0) const SizedBox(height: 5),
          _QualityRow(
            quality: info.videoQualities[i],
            selected: i == _selected,
            onTap: () => setState(() => _selected = i),
          ),
        ],
        const SizedBox(height: 20),

        FlowPrimaryButton(
          label: 'تحميل الفيديو',
          icon: Icons.file_download_outlined,
          height: 50,
          onPressed: _download,
        ),
        const SizedBox(height: 17),

        Row(
          children: [
            Expanded(
              child: _OutlineAction(
                label: 'نسخ الرابط',
                icon: Icons.link_rounded,
                iconAtStart: true,
                onTap: _copyLink,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _OutlineAction(
                label: 'مشاركة',
                icon: Icons.share_outlined,
                iconAtStart: false,
                onTap: _share,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return SizedBox(
      height: 104,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 134,
            height: 134,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: p.accent.withValues(alpha: p.isDark ? 0.28 : 0.18), width: 1.5),
            ),
          ),
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.accent.withValues(alpha: p.isDark ? 0.12 : 0.10),
              border: Border.all(color: p.accent.withValues(alpha: 0.35), width: 1.2),
            ),
          ),
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF4DB0FF), Color(0xFF1C6EE6)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2F8BFF).withValues(alpha: 0.55),
                  blurRadius: 26,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 62),
          ),
          // sparkles around the badge
          Transform.translate(offset: const Offset(-110, -30), child: const FlowSparkle(size: 20)),
          Transform.translate(offset: const Offset(95, -31), child: const FlowSparkle(size: 18)),
          Transform.translate(offset: const Offset(-84, 28), child: const FlowSparkle(size: 12)),
          Transform.translate(offset: const Offset(85, 28), child: const FlowSparkle(size: 12)),
        ],
      ),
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
      height: 47,
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Text(
            quality.label,
            style: Hm.latin(18.5, weight: FontWeight.w500, color: p.text),
          ),
          const Spacer(),
          Text(
            quality.sizeText,
            style: Hm.latin(14, weight: FontWeight.w400, color: p.textSecondary),
          ),
          if (quality.tag != null) ...[
            const SizedBox(width: 10),
            FlowTag(quality.tag!),
          ],
          const SizedBox(width: 14),
          FlowRadio(selected: selected),
        ],
      ),
    );
  }
}

class _OutlineAction extends StatelessWidget {
  const _OutlineAction({
    required this.label,
    required this.icon,
    required this.iconAtStart,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool iconAtStart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final iconW = Icon(icon, color: p.icon, size: 24);
    final text = Text(label, style: Hm.ar(15.5, weight: FontWeight.w500, color: p.text));

    return FlowCard(
      radius: 18,
      height: 46,
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: iconAtStart
            ? [iconW, const SizedBox(width: 10), text]
            : [text, const SizedBox(width: 10), iconW],
      ),
    );
  }
}
