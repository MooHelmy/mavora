import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import '../player/media_player_screen.dart';
import 'conversions_store.dart';
import 'convert_flow.dart';
import 'convert_models.dart';
import 'widgets/convert_art.dart';
import 'widgets/convert_nav.dart';

/// "تم التحويل بنجاح" — play / save / share the result or convert another file.
class ConversionSuccessScreen extends StatelessWidget {
  const ConversionSuccessScreen({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 4,
      bottomBar: const ConvertNav(),
      children: [
        const ConvertSuccessHero(height: 140),
        const SizedBox(height: 6),
        Text(
          'تم التحويل بنجاح',
          textAlign: TextAlign.center,
          style: Hm.ar(28, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 8),
        Text(
          'تم تحويل الملف بنجاح ويمكنك الآن تشغيله\nأو حفظه في مكتبتك.',
          textAlign: TextAlign.center,
          style: Hm.ar(
            15,
            color: p.isDark ? const Color(0xFFD5DCEB) : p.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        ListenableBuilder(
          listenable: conversionsStore,
          builder: (context, _) {
            final job = conversionsStore.byId(jobId);
            if (job == null) return const SizedBox.shrink();
            return _Content(job: job);
          },
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.job});

  final ConversionJob job;

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(textDirection: TextDirection.rtl, child: Text(message)),
        ),
      );
  }

  String? get _playablePath {
    final out = job.outputPath;
    if (out != null && File(out).existsSync()) return out;
    final src = job.source.path;
    if (src != null && File(src).existsSync()) return src;
    return null;
  }

  Future<void> _share(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final path = _playablePath;
    if (path != null) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path)],
          subject: job.outputName,
          sharePositionOrigin: origin,
        ),
      );
      return;
    }
    await SharePlus.instance.share(
      ShareParams(
        text: '${job.outputName} (${job.sizeText})',
        sharePositionOrigin: origin,
      ),
    );
  }

  Future<void> _saveToDevice(BuildContext context) async {
    final path = _playablePath;
    if (path != null) {
      try {
        final file = File(path);
        final length = await file.length();
        if (FilePicker.supportsSaveFileFromStream) {
          await FilePicker.saveFileFromStream(
            dialogTitle: 'حفظ الملف المحوّل',
            fileName: job.outputName,
            data: file.openRead().map(Uint8List.fromList),
          );
        } else if (length < 50 * 1024 * 1024) {
          final bytes = await file.readAsBytes();
          await FilePicker.saveFile(
            dialogTitle: 'حفظ الملف المحوّل',
            fileName: job.outputName,
            bytes: bytes,
          );
        }
      } catch (_) {}
    }
    conversionsStore.markSaved(job.id);
    if (context.mounted) _toast(context, 'تم حفظ الملف في مكتبتك');
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final isVideo = job.format.isVideo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // result file
        FlowCard(
          radius: 22,
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                FileBadge(
                  width: 44,
                  colors: isVideo ? FileBadge.blue : FileBadge.purple,
                  icon: isVideo ? Icons.play_arrow_rounded : Icons.music_note_rounded,
                  shadow: false,
                ),
                const SizedBox(width: 16),
                Container(width: 1, height: 46, color: p.divider),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.outputName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Hm.latin(18, weight: FontWeight.w600, color: p.text, height: 1.25),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${job.format.label} • ${job.sizeText}',
                        style: Hm.latin(14, weight: FontWeight.w400, color: p.textSecondary, height: 1.2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        FlowPrimaryButton(
          label: 'تشغيل / فتح',
          icon: Icons.play_arrow_rounded,
          height: 54,
          onPressed: () => MediaPlayerScreen.open(
            context,
            title: job.outputName,
            localPath: _playablePath,
            isAudio: !isVideo,
          ),
        ),
        const SizedBox(height: 10),

        _OutlineButton(
          label: job.saved ? 'تم الحفظ في مكتبتك' : 'حفظ في مكتبتي',
          icon: job.saved ? Icons.check_circle_outline_rounded : Icons.file_download_outlined,
          onTap: job.saved ? null : () => _saveToDevice(context),
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _OutlineButton(
                label: 'تحويل ملف آخر',
                icon: Icons.sync_rounded,
                iconColor: p.accent,
                onTap: () => ConvertFlow.backToHome(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _OutlineButton(
                label: 'مشاركة',
                icon: Icons.share_outlined,
                onTap: () => _share(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 24,
      height: 48,
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor ?? p.icon, size: 26),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Hm.ar(15.5, weight: FontWeight.w500, color: p.text),
            ),
          ),
        ],
      ),
    );
  }
}
