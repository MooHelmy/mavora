import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import 'convert_flow.dart';
import 'convert_models.dart';
import 'media_picker_service.dart';
import 'widgets/convert_art.dart';
import 'widgets/convert_nav.dart';

/// "اختيار الوسائط" — pick videos, audio, or browse all files.
class MediaPickerScreen extends StatefulWidget {
  const MediaPickerScreen({
    super.key,
    this.preset = ConvertPreset.any,
    this.service = const RealMediaPickerService(),
    this.showPermissionAlert = false,
  });

  final ConvertPreset preset;
  final MediaPickerService service;

  /// Starts with the "تم رفض إذن الوصول" card visible (handy to preview it).
  final bool showPermissionAlert;

  @override
  State<MediaPickerScreen> createState() => _MediaPickerScreenState();
}

class _MediaPickerScreenState extends State<MediaPickerScreen> {
  PickKind? _busy;
  late bool _denied = widget.showPermissionAlert;

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(textDirection: TextDirection.rtl, child: Text(text)),
        ),
      );
  }

  Future<void> _pick(PickKind kind) async {
    if (_busy != null) return;
    setState(() {
      _busy = kind;
      _denied = false;
    });

    try {
      final file = await widget.service.pick(kind);
      if (!mounted) return;
      setState(() => _busy = null);
      if (file == null) return; // cancelled

      final needsVideo = widget.preset == ConvertPreset.videoToMp3 ||
          widget.preset == ConvertPreset.videoToAudio;
      final needsAudio = widget.preset == ConvertPreset.audioToAudio;

      if (needsVideo && !file.isVideo) {
        _snack('اختر ملف فيديو لهذا النوع من التحويل');
        return;
      }
      if (needsAudio && file.isVideo) {
        _snack('اختر ملف صوت لهذا النوع من التحويل');
        return;
      }
      ConvertFlow.toFormat(context, file, widget.preset);
    } on MediaPermissionDenied {
      if (!mounted) return;
      setState(() {
        _busy = null;
        _denied = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = null);
      _snack('تعذّر اختيار الملف، حاول مرة أخرى');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 4,
      bottomBar: const ConvertNav(),
      children: [
        const PickerHero(height: 132),
        const SizedBox(height: 6),
        Text(
          'اختيار الوسائط',
          textAlign: TextAlign.center,
          style: Hm.ar(29, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 6),
        Text(
          'اختر نوع الملفات التي تريد تحويلها',
          textAlign: TextAlign.center,
          style: Hm.ar(
            15,
            weight: FontWeight.w500,
            color: p.isDark ? const Color(0xFF8FC5FF) : const Color(0xFF1B3A8A),
          ),
        ),
        const SizedBox(height: 14),

        _OptionRow(
          icon: Icons.videocam_rounded,
          title: 'الفيديوهات',
          subtitle: 'اختر مقاطع الفيديو من جهازك',
          busy: _busy == PickKind.video,
          onTap: () => _pick(PickKind.video),
        ),
        const SizedBox(height: 10),
        _OptionRow(
          icon: Icons.music_note_rounded,
          title: 'الصوتيات',
          subtitle: 'اختر ملفات الصوت',
          busy: _busy == PickKind.audio,
          onTap: () => _pick(PickKind.audio),
        ),
        const SizedBox(height: 10),
        _OptionRow(
          icon: Icons.folder_rounded,
          title: 'استعراض الملفات',
          subtitle: 'تصفح جميع ملفات جهازك',
          busy: _busy == PickKind.any,
          onTap: () => _pick(PickKind.any),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Icon(
              Icons.verified_user_rounded,
              color: p.isDark ? const Color(0xFF2BB5C4) : const Color(0xFF1E88C8),
              size: 26,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'يتم معالجة الملفات المحلية وفقًا للإجراء المحدد',
                style: Hm.ar(13, color: p.isDark ? p.textSecondary : p.text),
              ),
            ),
          ],
        ),

        if (_denied) ...[
          const SizedBox(height: 12),
          _PermissionAlert(onOpenSettings: widget.service.openSystemSettings),
        ],
      ],
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.busy,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 20,
      height: 66,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: p.isDark ? const Color(0xFF1A3354) : const Color(0xFFD6E8FB),
            ),
            child: Icon(icon, color: p.isDark ? const Color(0xFF5CB4FF) : const Color(0xFF2F8BFF), size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Hm.ar(17.5, weight: FontWeight.w700, color: p.text, height: 1.25)),
                Text(subtitle, style: Hm.ar(13, color: p.textSecondary, height: 1.3)),
              ],
            ),
          ),
          if (busy)
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: p.accent),
            )
          else
            // chevron_right flips in RTL → points left, like the design
            Icon(Icons.chevron_right_rounded, color: p.accent, size: 30),
        ],
      ),
    );
  }
}

class _PermissionAlert extends StatelessWidget {
  const _PermissionAlert({required this.onOpenSettings});

  final Future<void> Function() onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF13263D) : const Color(0xFFD7EAFE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: p.isDark ? const Color(0xFF4DB8FF) : const Color(0xFF63B6FF),
          width: 1.6,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 44,
            color: p.isDark ? const Color(0xFFE6F2FF) : const Color(0xFF1F63E6),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تم رفض إذن الوصول للملفات المحلية',
                  style: Hm.ar(14.5, weight: FontWeight.w700, color: p.text, height: 1.3),
                ),
                Text(
                  'يرجى منح الإذن من إعدادات النظام للمتابعة',
                  style: Hm.ar(12.5, color: p.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: Material(
                    borderRadius: BorderRadius.circular(10),
                    clipBehavior: Clip.antiAlias,
                    color: p.isDark ? const Color(0xFF58B4FF) : const Color(0xFF1F6FE8),
                    child: InkWell(
                      onTap: onOpenSettings,
                      child: Center(
                        child: Text(
                          'فتح إعدادات النظام',
                          style: Hm.ar(
                            14.5,
                            weight: FontWeight.w700,
                            color: p.isDark ? const Color(0xFF08183A) : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
