import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../downloads/download_details_screen.dart';
import '../downloads/downloads_store.dart';
import '../library/library_screen.dart';
import 'home_style.dart';
import 'recent_activity.dart';

/// Opens what a "النشاط الأخير" row stands for: the download's details when it
/// is a real download, otherwise the matching tab of "مكتبتي".
void openActivity(BuildContext context, RecentActivity activity) {
  final id = activity.downloadId;
  if (id != null && downloadsStore.byId(id) != null) {
    DownloadDetailsScreen.open(context, id);
    return;
  }

  switch (activity.kind) {
    case ActivityKind.subtitles:
      LibraryScreen.open(context, tab: LibraryTab.subtitles);
    case ActivityKind.convertedVideo:
      LibraryScreen.open(context, tab: LibraryTab.conversions);
    case ActivityKind.downloadedVideo || ActivityKind.downloadedAudio:
      LibraryScreen.open(context, tab: LibraryTab.downloads);
  }
}

/// The ⋮ menu of a "النشاط الأخير" row: open, and delete for real downloads.
Future<void> showActivityMenu(BuildContext context, RecentActivity activity) async {
  final id = activity.downloadId;
  final deletable = id != null && downloadsStore.byId(id) != null;

  final choice = await showModalBottomSheet<_Choice>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = FlowPalette.of(ctx);
      final red = p.isDark ? const Color(0xFFFF7A84) : const Color(0xFFE5303F);

      Widget option(IconData icon, String label, Color color, _Choice value) => InkWell(
            onTap: () => Navigator.of(ctx).pop(value),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
              child: Row(
                children: [
                  Icon(icon, color: color, size: 26),
                  const SizedBox(width: 14),
                  Text(label, style: Hm.ar(16.5, weight: FontWeight.w600, color: color)),
                ],
              ),
            ),
          );

      return Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: EdgeInsets.fromLTRB(
            18,
            12,
            18,
            MediaQuery.of(ctx).padding.bottom + 16,
          ),
          decoration: BoxDecoration(
            color: p.isDark ? const Color(0xFF0E1A30) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border.all(color: p.cardBorder, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.radioIdle.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                activity.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Hm.ar(17, weight: FontWeight.w700, color: p.text),
              ),
              const SizedBox(height: 6),
              option(Icons.open_in_new_rounded, 'فتح', p.accent, _Choice.open),
              if (deletable) option(Icons.delete_outline_rounded, 'حذف', red, _Choice.delete),
            ],
          ),
        ),
      );
    },
  );

  if (choice == null || !context.mounted) return;

  switch (choice) {
    case _Choice.open:
      openActivity(context, activity);
    case _Choice.delete:
      final removed = downloadsStore.remove(id!);
      if (removed == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: const Directionality(
              textDirection: TextDirection.rtl,
              child: Text('تم حذف العنصر'),
            ),
            action: SnackBarAction(
              label: 'تراجع',
              onPressed: () => downloadsStore.restore(removed.$1, removed.$2),
            ),
          ),
        );
  }
}

enum _Choice { open, delete }
