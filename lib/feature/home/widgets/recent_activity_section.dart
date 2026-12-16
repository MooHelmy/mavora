import 'package:flutter/material.dart';

import '../../download_flow/flow_palette.dart';
import '../../onboarding/widgets/art_common.dart' show MountainScene;
import '../home_style.dart';
import '../recent_activity.dart';

/// "النشاط الأخير" header + the list of recent files.
class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({
    super.key,
    required this.items,
    this.onViewAll,
    this.onItemTap,
    this.onItemMenu,
  });

  final List<RecentActivity> items;
  final VoidCallback? onViewAll;
  final ValueChanged<RecentActivity>? onItemTap;
  final ValueChanged<RecentActivity>? onItemMenu;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Column(
      children: [
        SizedBox(
          height: 26,
          child: Row(
            children: [
              Icon(Icons.history_rounded, color: p.icon, size: 26),
              const SizedBox(width: 8),
              Text('النشاط الأخير', style: Hm.ar(19, weight: FontWeight.w700, color: p.text)),
              const Spacer(),
              InkWell(
                onTap: onViewAll,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    children: [
                      Text('عرض الكل', style: Hm.ar(15, color: p.textSecondary)),
                      const SizedBox(width: 4),
                      // chevron_right flips with RTL → points left, like the design
                      Icon(Icons.chevron_right_rounded, color: p.textSecondary, size: 22),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 11),
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _ActivityTile(
            item: items[i],
            onTap: onItemTap == null ? null : () => onItemTap!(items[i]),
            onMenu: onItemMenu == null ? null : () => onItemMenu!(items[i]),
          ),
        ],
      ],
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.item, this.onTap, this.onMenu});

  final RecentActivity item;
  final VoidCallback? onTap;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Material(
      color: p.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.cardBorder, width: 1.2),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 50,
          child: Row(
            children: [
              // thumbnail (right side in RTL)
              Padding(
                padding: const EdgeInsets.all(2),
                child: _Thumb(kind: item.kind),
              ),
              const SizedBox(width: 10),
              _Badge(kind: item.kind),
              const SizedBox(width: 10),

              // title + status
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Hm.ar(15, weight: FontWeight.w600, color: p.text, height: 1.25),
                    ),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Hm.ar(12.5, color: p.textSecondary, height: 1.25),
                    ),
                  ],
                ),
              ),

              // time
              Icon(Icons.access_time_rounded, color: p.textSecondary, size: 17),
              const SizedBox(width: 5),
              Text(item.timeAgo, style: Hm.ar(13.5, color: p.textSecondary)),
              const SizedBox(width: 6),

              // menu (left side in RTL)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onMenu,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  child: Icon(Icons.more_vert_rounded, color: p.icon, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.kind});

  final ActivityKind kind;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(9);

    Widget content;
    switch (kind) {
      case ActivityKind.convertedVideo:
        content = const MountainScene(
          sky: [Color(0xFF4F86CC), Color(0xFF97C1EA), Color(0xFFF2D6B4)],
          snowCaps: true,
        );
      case ActivityKind.subtitles:
        content = Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E1D4F), Color(0xFF14153A)],
            ),
          ),
          child: const Icon(Icons.description_rounded, color: Hm.purple, size: 30),
        );
      case ActivityKind.downloadedAudio:
        content = Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3B2D8F), Color(0xFF1E1650)],
            ),
          ),
          child: const Icon(Icons.music_note_rounded, color: Color(0xFFC9B8FF), size: 30),
        );
      case ActivityKind.downloadedVideo:
        content = Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2B6FE0), Color(0xFF0F2F7A)],
            ),
          ),
          child: const Icon(Icons.movie_creation_rounded, color: Color(0xFFE6EEFF), size: 28),
        );
    }

    return SizedBox(
      width: 54,
      height: 46,
      child: ClipRRect(borderRadius: radius, child: content),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.kind});

  final ActivityKind kind;

  @override
  Widget build(BuildContext context) {
    late final Color color;
    late final IconData icon;
    switch (kind) {
      case ActivityKind.convertedVideo:
        color = Hm.success;
        icon = Icons.check_rounded;
      case ActivityKind.subtitles:
        color = Hm.purple;
        icon = Icons.download_rounded;
      case ActivityKind.downloadedAudio:
        color = Hm.purple;
        icon = Icons.download_rounded;
      case ActivityKind.downloadedVideo:
        color = Hm.blue;
        icon = Icons.download_rounded;
    }

    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8)],
      ),
      child: Icon(icon, color: Colors.white, size: 14),
    );
  }
}
