import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import '../player/media_player_screen.dart';
import 'download_item.dart';
import 'downloads_store.dart';
import 'widgets/download_thumb.dart';

/// "تفاصيل التنزيل" — one download: info, progress and pause / cancel / delete.
class DownloadDetailsScreen extends StatelessWidget {
  const DownloadDetailsScreen({super.key, required this.id});

  final String id;

  static Future<void> open(BuildContext context, String id) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => DownloadDetailsScreen(id: id)),
      );

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.home,
      headerGap: 13,
      children: [
        Text(
          'تفاصيل التنزيل',
          textAlign: TextAlign.center,
          style: Hm.ar(23, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 14),
        ListenableBuilder(
          listenable: downloadsStore,
          builder: (context, _) {
            final item = downloadsStore.byId(id);
            if (item == null) return const SizedBox.shrink();
            return _Body(item: item);
          },
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.item});

  final DownloadItem item;

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف التنزيل؟'),
          content: const Text('سيتم حذف هذا العنصر من قائمة التنزيلات.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف', style: TextStyle(color: Color(0xFFE5303F))),
            ),
          ],
        ),
      ),
    );
    if (ok == true && context.mounted) _remove(context, 'تم حذف التنزيل');
  }

  /// Removes the item, goes back and offers "undo".
  void _remove(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    final removed = downloadsStore.remove(item.id);
    Navigator.of(context).pop();
    if (removed == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(textDirection: TextDirection.rtl, child: Text(message)),
          action: SnackBarAction(
            label: 'تراجع',
            onPressed: () => downloadsStore.restore(removed.$1, removed.$2),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final s = item.status;
    final running = s == DownloadStatus.downloading;
    final isDone = s == DownloadStatus.completed;
    final isFailed = s == DownloadStatus.failed;

    void openPlayer() {
      MediaPlayerScreen.open(
        context,
        title: item.title,
        localPath: item.localPath,
        networkUrl: item.streamUrl,
        isAudio: item.isAudio,
      );
    }

    Future<void> shareFile() async {
      final box = context.findRenderObject() as RenderBox?;
      final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
      final path = item.localPath;
      if (path != null && File(path).existsSync()) {
        await SharePlus.instance.share(
          ShareParams(files: [XFile(path)], text: item.title, sharePositionOrigin: origin),
        );
        return;
      }
      await SharePlus.instance.share(
        ShareParams(
          text: item.sourceUrl ?? '${item.title} (${item.chipLabel})',
          sharePositionOrigin: origin,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // big preview
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SizedBox(
            height: 174,
            child: DownloadThumb(
              item: item,
              radius: 20,
              showPlay: true,
              playSize: 66,
              onPlay: openPlayer,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          item.title,
          textAlign: TextAlign.center,
          style: Hm.ar(22, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 11),
        Center(child: _TypeChip(item: item)),
        const SizedBox(height: 14),

        _InfoCard(item: item),
        const SizedBox(height: 13),
        _ProgressCard(item: item),
        if (isFailed && item.errorMessage != null) ...[
          const SizedBox(height: 10),
          FlowCard(
            radius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              item.errorMessage!,
              style: Hm.ar(13, color: const Color(0xFFE5303F), height: 1.5),
            ),
          ),
        ],
        const SizedBox(height: 15),

        // actions
        if (isDone) ...[
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: 'تشغيل الملف',
                  icon: Icons.play_arrow_rounded,
                  tone: _Tone.primary,
                  onTap: openPlayer,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: _ActionButton(
                  label: 'مشاركة',
                  icon: Icons.share_outlined,
                  tone: _Tone.primary,
                  onTap: shareFile,
                ),
              ),
            ],
          ),
        ],
        if (!isDone && !isFailed)
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: running ? 'إيقاف مؤقت' : 'استئناف',
                  icon: running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  tone: _Tone.primary,
                  onTap: () =>
                      running ? downloadsStore.pause(item.id) : downloadsStore.resume(item.id),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: _ActionButton(
                  label: 'إلغاء التنزيل',
                  icon: Icons.close_rounded,
                  tone: _Tone.danger,
                  onTap: () => _remove(context, 'تم إلغاء التنزيل'),
                ),
              ),
            ],
          ),
        if (isFailed) ...[
          _ActionButton(
            label: 'إعادة المحاولة',
            icon: Icons.refresh_rounded,
            tone: _Tone.primary,
            onTap: () => downloadsStore.retry(item.id),
          ),
        ],
        const SizedBox(height: 20),
        _ActionButton(
          label: 'حذف التنزيل',
          icon: Icons.delete_outline_rounded,
          tone: _Tone.delete,
          iconAfterText: true,
          onTap: () => _delete(context),
        ),
      ],
    );
  }
}

// ── pieces ──────────────────────────────────────────────────────────────────

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.item});

  final DownloadItem item;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Container(
      height: 35,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF16253F) : const Color(0xFFE6F1FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: p.isDark ? const Color(0xFF2E4468) : const Color(0xFFD3E4FA),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('جودة ${item.chipLabel}', style: Hm.ar(15, weight: FontWeight.w500, color: p.text)),
          Container(
            width: 1,
            height: 16,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: p.textSecondary.withValues(alpha: 0.7),
          ),
          Icon(
            item.isAudio ? Icons.music_note_rounded : Icons.videocam_rounded,
            color: item.isAudio ? const Color(0xFF8E5BFF) : const Color(0xFF2F9BFF),
            size: 24,
          ),
          const SizedBox(width: 6),
          Text(
            item.isAudio ? 'صوت' : 'فيديو',
            style: Hm.ar(15, weight: FontWeight.w600, color: p.text),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.item});

  final DownloadItem item;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final done = item.status == DownloadStatus.completed;

    final iconColor = p.isDark ? const Color(0xFF66B4FF) : const Color(0xFF1B3A8A);

    Widget row(IconData icon, String label, Widget value, {double height = 40}) => SizedBox(
          height: height,
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 26),
              const SizedBox(width: 10),
              Text(label, style: Hm.ar(15, weight: FontWeight.w700, color: p.text)),
              const Spacer(),
              value,
            ],
          ),
        );

    Widget dash(String text) => Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Text(text, style: Hm.ar(16, weight: FontWeight.w700, color: p.text)),
        );

    return FlowCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          row(Icons.storage_rounded, 'حجم الملف', dash(done ? item.sizeText : '—')),
          Divider(height: 1, color: p.divider),
          row(
            Icons.calendar_month_outlined,
            'تاريخ الإنشاء',
            dash(done ? dateAr(item.completedAt ?? item.createdAt) : '—'),
          ),
          Divider(height: 1, color: p.divider),
          row(
            Icons.autorenew_rounded,
            'الحالة',
            _StatusChip(status: item.status, text: item.statusText),
            height: 50,
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, required this.text});

  final DownloadStatus status;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    final Color dot = switch (status) {
      DownloadStatus.completed => const Color(0xFF2DB872),
      DownloadStatus.failed => const Color(0xFFE5303F),
      DownloadStatus.queued || DownloadStatus.paused => const Color(0xFF8C98B3),
      DownloadStatus.downloading => p.accent,
    };

    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF17304F) : const Color(0xFFE3F0FF),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: p.isDark ? const Color(0xFF3A6FB3) : const Color(0xFFB5D6FA),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 9, height: 9, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text(
            text,
            style: Hm.ar(
              14.5,
              weight: FontWeight.w600,
              color: p.isDark ? const Color(0xFF9AD3FF) : const Color(0xFF1B3A8A),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.item});

  final DownloadItem item;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    final label = switch (item.status) {
      DownloadStatus.downloading => 'جاري التنزيل...',
      DownloadStatus.paused => 'متوقف مؤقتًا',
      DownloadStatus.queued => 'في الانتظار',
      DownloadStatus.completed => 'اكتمل التنزيل',
      DownloadStatus.failed => 'فشل التنزيل',
    };

    final List<Color> fill = switch (item.status) {
      DownloadStatus.completed => const [Color(0xFF2DB872), Color(0xFF52D68E)],
      DownloadStatus.failed => const [Color(0xFFE5303F), Color(0xFFFF6B75)],
      DownloadStatus.paused || DownloadStatus.queued => const [Color(0xFF7D8AA8), Color(0xFF9AA7C4)],
      DownloadStatus.downloading => p.isDark
          ? const [Color(0xFF4DB8FF), Color(0xFF7CCBFF)]
          : const [Color(0xFF1E88FF), Color(0xFF3AA0FF)],
    };

    return FlowCard(
      radius: 20,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Icon(Icons.file_download_outlined, color: p.accent, size: 28),
          const SizedBox(width: 10),
          Text(label, style: Hm.ar(14.5, weight: FontWeight.w600, color: p.text)),
          const SizedBox(width: 18),
          Expanded(
            child: Container(
              height: 15,
              decoration: BoxDecoration(
                color: p.isDark ? const Color(0xFF26334B) : const Color(0xFFDCE8F8),
                borderRadius: BorderRadius.circular(8),
              ),
              // the bar fills from the left, like the design
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: item.progress.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: LinearGradient(colors: fill),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Tone { primary, danger, delete }

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.tone,
    required this.onTap,
    this.iconAfterText = false,
  });

  final String label;
  final IconData icon;
  final _Tone tone;
  final VoidCallback onTap;

  /// `true` puts the icon on the left of the text (the delete button).
  final bool iconAfterText;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final dark = p.isDark;

    final Color fill;
    final Color border;
    final Color color;
    switch (tone) {
      case _Tone.primary:
        fill = dark ? const Color(0xFF14253F) : const Color(0xFFE6F1FF);
        border = dark ? const Color(0xFF4DB8FF) : const Color(0xFFA9D2FA);
        color = dark ? const Color(0xFF8FD0FF) : const Color(0xFF1E5FBF);
      case _Tone.danger:
        fill = dark ? const Color(0xFF2E1520) : const Color(0xFFFDECEF);
        border = dark ? const Color(0xFFE0434F) : const Color(0xFFF4A3AE);
        color = dark ? const Color(0xFFFF5A66) : const Color(0xFFE5303F);
      case _Tone.delete:
        fill = dark ? const Color(0xFF3B1F2B) : const Color(0xFFFCE8EC);
        border = dark ? const Color(0xFFB5303E) : const Color(0xFFF6B4BE);
        color = dark ? const Color(0xFFFF5A66) : const Color(0xFFE5303F);
    }

    final iconW = Icon(icon, color: color, size: 26);
    final text = Text(label, style: Hm.ar(16, weight: FontWeight.w600, color: color));

    return SizedBox(
      height: 52,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border, width: 1.4),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: iconAfterText
                  ? [text, const SizedBox(width: 10), iconW]
                  : [iconW, const SizedBox(width: 10), text],
            ),
          ),
        ),
      ),
    );
  }
}
