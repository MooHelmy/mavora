import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/settings_screen.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import '../shell/app_bottom_nav.dart';
import 'download_details_screen.dart';
import 'download_item.dart';
import 'downloads_store.dart';
import 'widgets/download_thumb.dart';

enum _Tab { active, waiting, completed, failed }

/// "التنزيلات" — all downloads, filtered by tab. Pause / resume / cancel from
/// the cards; tap a card for its details.
class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const DownloadsScreen()),
      );

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  _Tab _tab = _Tab.active;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.settings,
      showBack: false,
      headerGap: 30,
      horizontalPadding: 14,
      onTrailing: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
      ),
      bottomBar: const AppBottomNav(currentIndex: 1),
      children: [
        // title with the download icon on its left
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('التنزيلات', style: Hm.ar(27, weight: FontWeight.w700, color: p.text, height: 1.25)),
            const SizedBox(width: 14),
            Icon(Icons.file_download_outlined, color: p.accent, size: 38),
          ],
        ),
        const SizedBox(height: 22),
        _Tabs(selected: _tab, onChanged: (t) => setState(() => _tab = t)),
        const SizedBox(height: 14),
        _DownloadsList(tab: _tab),
        const SizedBox(height: 16),
        const FlowInfoPill(
          text: 'يمكنك إدارة التنزيلات وإيقافها في أي وقت',
          height: 45,
          radius: 23,
        ),
      ],
    );
  }
}

// ── Tabs ────────────────────────────────────────────────────────────────────

class _Tabs extends StatelessWidget {
  const _Tabs({required this.selected, required this.onChanged});

  final _Tab selected;
  final ValueChanged<_Tab> onChanged;

  static const _labels = {
    _Tab.active: 'نشطة',
    _Tab.waiting: 'في الانتظار',
    _Tab.completed: 'مكتملة',
    _Tab.failed: 'فاشلة',
  };

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final tabs = _Tab.values;

    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF141E31) : const Color(0xFFE4EEFB),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: p.cardBorder, width: 1.2),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(tabs[i]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(2.5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: tabs[i] == selected
                        ? const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF7CC8FF), Color(0xFF43A2FF)],
                          )
                        : null,
                  ),
                  child: Text(
                    _labels[tabs[i]]!,
                    maxLines: 1,
                    style: Hm.ar(
                      15.5,
                      weight: tabs[i] == selected ? FontWeight.w700 : FontWeight.w500,
                      color: tabs[i] == selected ? const Color(0xFF08183A) : p.text,
                    ),
                  ),
                ),
              ),
            ),
            if (i < tabs.length - 1)
              Container(
                width: 1,
                height: 24,
                color: tabs[i] == selected || tabs[i + 1] == selected
                    ? Colors.transparent
                    : p.divider,
              ),
          ],
        ],
      ),
    );
  }
}

// ── List ────────────────────────────────────────────────────────────────────

class _DownloadsList extends StatelessWidget {
  const _DownloadsList({required this.tab});

  final _Tab tab;

  bool _matches(DownloadItem e) => switch (tab) {
        _Tab.active => e.isActiveTab,
        _Tab.waiting => e.isWaiting,
        _Tab.completed => e.status == DownloadStatus.completed,
        _Tab.failed => e.status == DownloadStatus.failed,
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: downloadsStore,
      builder: (context, _) {
        final items = downloadsStore.items.where(_matches).toList();
        if (items.isEmpty) return const _EmptyState();

        return Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 17),
              _DownloadCard(item: items[i]),
            ],
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 54, color: p.radioIdle),
          const SizedBox(height: 12),
          Text('لا توجد تنزيلات هنا', style: Hm.ar(15.5, color: p.textSecondary)),
        ],
      ),
    );
  }
}

class _DownloadCard extends StatelessWidget {
  const _DownloadCard({required this.item});

  final DownloadItem item;

  void _cancel(BuildContext context) {
    final removed = downloadsStore.remove(item.id);
    if (removed == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              item.status == DownloadStatus.completed ? 'تم حذف التنزيل' : 'تم إلغاء التنزيل',
            ),
          ),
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

    // main (top) and secondary (bottom) round buttons
    final Widget top;
    final Widget bottom;
    switch (s) {
      case DownloadStatus.downloading:
        top = _RoundAction(
          icon: Icons.pause_rounded,
          onTap: () => downloadsStore.pause(item.id),
        );
        bottom = _RoundAction(
          icon: Icons.close_rounded,
          danger: true,
          onTap: () => _cancel(context),
        );
      case DownloadStatus.queued || DownloadStatus.paused:
        top = _RoundAction(
          icon: Icons.play_arrow_rounded,
          onTap: () => downloadsStore.resume(item.id),
        );
        bottom = _RoundAction(
          icon: Icons.close_rounded,
          danger: true,
          onTap: () => _cancel(context),
        );
      case DownloadStatus.completed:
        top = _RoundAction(
          icon: Icons.play_arrow_rounded,
          onTap: () => DownloadDetailsScreen.open(context, item.id),
        );
        bottom = _RoundAction(
          icon: Icons.delete_outline_rounded,
          danger: true,
          onTap: () => _cancel(context),
        );
      case DownloadStatus.failed:
        top = _RoundAction(
          icon: Icons.refresh_rounded,
          onTap: () => downloadsStore.retry(item.id),
        );
        bottom = _RoundAction(
          icon: Icons.delete_outline_rounded,
          danger: true,
          onTap: () => _cancel(context),
        );
    }

    return FlowCard(
      radius: 24,
      height: 126,
      padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
      onTap: () => DownloadDetailsScreen.open(context, item.id),
      // The design lays these cards out left-to-right:
      // thumbnail · text · round buttons.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            SizedBox(
              width: 111,
              child: DownloadThumb(item: item, radius: 16),
            ),
            const SizedBox(width: 19),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.left,
                      textDirection: TextDirection.rtl,
                      style: Hm.ar(17.5, weight: FontWeight.w700, color: p.text, height: 1.25),
                    ),
                    _QualityChip(text: item.chipLabel),
                    _ProgressBar(item: item),
                    _StatusLine(item: item),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [top, bottom],
            ),
          ],
        ),
      ),
    );
  }
}

class _QualityChip extends StatelessWidget {
  const _QualityChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF1E2B45) : const Color(0xFFE8F0FB),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(text, style: Hm.latin(14.5, weight: FontWeight.w500, color: p.text, height: 1.2)),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.item});

  final DownloadItem item;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    final Color fill = switch (item.status) {
      DownloadStatus.completed => const Color(0xFF2DB872),
      DownloadStatus.failed => const Color(0xFFE5303F),
      DownloadStatus.paused || DownloadStatus.queued =>
        p.isDark ? const Color(0xFF6C7A99) : const Color(0xFF9AAACB),
      DownloadStatus.downloading => p.isDark ? const Color(0xFF4DB8FF) : const Color(0xFF1E88FF),
    };

    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF2A3752) : const Color(0xFFD3E3F8),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: item.progress.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(4)),
          ),
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.item});

  final DownloadItem item;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    final Widget lead = switch (item.status) {
      DownloadStatus.queued || DownloadStatus.paused => Icon(
          Icons.access_time_rounded,
          size: 18,
          color: p.isDark ? const Color(0xFF9AA7C4) : const Color(0xFF1B2B57),
        ),
      DownloadStatus.completed => const Icon(Icons.check_circle_rounded, size: 17, color: Color(0xFF2DB872)),
      DownloadStatus.failed => const Icon(Icons.error_rounded, size: 17, color: Color(0xFFE5303F)),
      DownloadStatus.downloading => Container(
          width: 9,
          height: 9,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
        ),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        lead,
        const SizedBox(width: 7),
        Text(
          item.statusText,
          textDirection: TextDirection.rtl,
          style: Hm.ar(13.5, color: p.isDark ? p.textSecondary : p.text, height: 1.2),
        ),
      ],
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.onTap, this.danger = false});

  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    final Color fill;
    final Color? border;
    final Color color;
    if (danger) {
      fill = p.isDark ? const Color(0xFF3B1A25) : const Color(0xFFFDE0E5);
      border = p.isDark ? const Color(0xFF7A2A38) : null;
      color = p.isDark ? const Color(0xFFFF4A58) : const Color(0xFFE5303F);
    } else {
      fill = p.isDark ? const Color(0xFF15284A) : const Color(0xFFD9E9FD);
      border = p.isDark ? const Color(0xFF2A4E85) : null;
      color = p.isDark ? const Color(0xFF4DB8FF) : const Color(0xFF1E88FF);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 41,
        height: 41,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: border == null ? null : Border.all(color: border, width: 1.2),
        ),
        child: Icon(icon, color: color, size: 26),
      ),
    );
  }
}
