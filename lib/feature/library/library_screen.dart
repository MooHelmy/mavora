import 'package:flutter/material.dart';

import '../convert/conversions_store.dart';
import '../convert/convert_flow.dart';
import '../convert/convert_models.dart';
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../downloads/download_details_screen.dart';
import '../downloads/download_item.dart';
import '../downloads/downloads_store.dart';
import '../home/home_style.dart';
import '../shell/app_bottom_nav.dart';
import '../studio/studio_flow.dart';
import '../studio/studio_store.dart';

enum LibraryTab { all, downloads, conversions, subtitles }

class _Entry {
  const _Entry({
    required this.tab,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.icon,
    required this.color,
    required this.onOpen,
  });

  final LibraryTab tab;
  final String title;
  final String subtitle;
  final DateTime date;
  final IconData icon;
  final Color color;
  final void Function(BuildContext context) onOpen;
}

/// "مكتبتي": every finished file in one place — downloads, conversions and
/// subtitle projects — with a tab per kind and a search box.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.initialTab = LibraryTab.all});

  final LibraryTab initialTab;

  static Future<void> open(BuildContext context, {LibraryTab tab = LibraryTab.all}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => LibraryScreen(initialTab: tab)),
      );

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late LibraryTab _tab = widget.initialTab;
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<_Entry> _entries() {
    final list = <_Entry>[
      for (final d in downloadsStore.items)
        if (d.status == DownloadStatus.completed)
          _Entry(
            tab: LibraryTab.downloads,
            title: d.title,
            subtitle: '${d.chipLabel} • ${d.sizeText}',
            date: d.completedAt ?? d.createdAt,
            icon: d.isAudio ? Icons.headphones_rounded : Icons.videocam_rounded,
            color: d.isAudio ? const Color(0xFF7C5CFF) : const Color(0xFF3B8DF8),
            onOpen: (c) => DownloadDetailsScreen.open(c, d.id),
          ),
      for (final j in conversionsStore.jobs)
        if (j.status == ConversionStatus.completed)
          _Entry(
            tab: LibraryTab.conversions,
            title: j.outputName,
            subtitle: '${j.format.label} • ${j.sizeText}',
            date: j.createdAt,
            icon: Icons.loop_rounded,
            color: const Color(0xFF1FB6D5),
            onOpen: (c) => ConvertFlow.openResult(c, j.id),
          ),
      for (final s in studioStore.projects)
        _Entry(
          tab: LibraryTab.subtitles,
          title: s.name,
          subtitle: '${s.source.arabic} ← ${s.target.arabic}',
          date: s.createdAt,
          icon: Icons.subtitles_rounded,
          color: const Color(0xFF8A57F0),
          onOpen: (c) => StudioFlow.openProject(c, s),
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    final q = _query.trim().toLowerCase();
    return [
      for (final e in list)
        if ((_tab == LibraryTab.all || e.tab == _tab) &&
            (q.isEmpty || e.title.toLowerCase().contains(q)))
          e,
    ];
  }

  static const _labels = {
    LibraryTab.all: 'الكل',
    LibraryTab.downloads: 'التنزيلات',
    LibraryTab.conversions: 'التحويلات',
    LibraryTab.subtitles: 'الترجمات',
  };

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.settings,
      showBack: false,
      headerGap: 26,
      horizontalPadding: 14,
      bottomBar: const AppBottomNav(currentIndex: 4),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('مكتبتي', style: Hm.ar(27, weight: FontWeight.w700, color: p.text, height: 1.25)),
            const SizedBox(width: 14),
            Icon(Icons.folder_open_rounded, color: p.accent, size: 36),
          ],
        ),
        const SizedBox(height: 18),

        // search
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: p.isDark ? const Color(0xFF141E31) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: p.cardBorder, width: 1.2),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: p.icon, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: (v) => setState(() => _query = v),
                  cursorColor: p.accent,
                  style: Hm.ar(15, color: p.text),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'ابحث في مكتبتك...',
                    hintStyle: Hm.ar(15, color: p.textSecondary),
                  ),
                ),
              ),
              if (_query.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() {
                    _search.clear();
                    _query = '';
                  }),
                  child: Icon(Icons.close_rounded, color: p.icon, size: 22),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // tabs
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: p.isDark ? const Color(0xFF141E31) : const Color(0xFFE4EEFB),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: p.cardBorder, width: 1.2),
          ),
          child: Row(
            children: [
              for (final t in LibraryTab.values)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _tab = t),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.all(2.5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: t == _tab
                            ? const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFF7CC8FF), Color(0xFF43A2FF)],
                              )
                            : null,
                      ),
                      child: Text(
                        _labels[t]!,
                        maxLines: 1,
                        style: Hm.ar(
                          15,
                          weight: t == _tab ? FontWeight.w700 : FontWeight.w500,
                          color: t == _tab ? const Color(0xFF08183A) : p.text,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        ListenableBuilder(
          listenable: Listenable.merge([downloadsStore, conversionsStore, studioStore]),
          builder: (context, _) {
            final items = _entries();
            if (items.isEmpty) return _Empty(searching: _query.trim().isNotEmpty);

            return Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _Tile(entry: items[i]),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        const FlowInfoPill(
          text: 'تجد هنا كل ملفاتك المكتملة في مكان واحد',
          height: 45,
          radius: 23,
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.entry});

  final _Entry entry;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 20,
      height: 72,
      onTap: () => entry.onOpen(context),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: entry.color.withValues(alpha: p.isDark ? 0.22 : 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(entry.icon, color: entry.color, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Hm.ar(15.5, weight: FontWeight.w700, color: p.text, height: 1.3),
                ),
                Text(
                  '${entry.subtitle} • ${timeAgoAr(entry.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Hm.ar(12.5, color: p.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: p.icon, size: 28),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.searching});

  final bool searching;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: [
          Icon(searching ? Icons.search_off_rounded : Icons.folder_off_outlined,
              size: 54, color: p.radioIdle),
          const SizedBox(height: 12),
          Text(
            searching ? 'لا توجد نتائج مطابقة' : 'مكتبتك فارغة حتى الآن',
            style: Hm.ar(15.5, weight: FontWeight.w600, color: p.text),
          ),
          if (!searching)
            Text('ستظهر هنا ملفاتك بعد اكتمالها',
                style: Hm.ar(13.5, color: p.textSecondary)),
        ],
      ),
    );
  }
}
