/// What kind of file an activity row represents (decides thumbnail + badge).
enum ActivityKind { convertedVideo, subtitles, downloadedVideo, downloadedAudio }

class RecentActivity {
  const RecentActivity({
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.kind,
    this.downloadId,
  });

  final String title;
  final String subtitle;
  final String timeAgo;
  final ActivityKind kind;

  /// Id of the matching item in `downloadsStore` (null for demo rows), so a tap
  /// can open its details.
  final String? downloadId;
}

/// Demo data from the design — replace with your real list.
const demoRecentActivity = <RecentActivity>[
  RecentActivity(
    title: 'فيديو_مميز.mp4',
    subtitle: 'تم التحويل بنجاح',
    timeAgo: 'قبل 5 دقائق',
    kind: ActivityKind.convertedVideo,
  ),
  RecentActivity(
    title: 'خطاب_الترجمة.srt',
    subtitle: 'تم إنشاء الترجمة',
    timeAgo: 'قبل 12 دقيقة',
    kind: ActivityKind.subtitles,
  ),
  RecentActivity(
    title: 'فيلم_عائلي.mp4',
    subtitle: 'تم التحميل بنجاح',
    timeAgo: 'قبل ساعة',
    kind: ActivityKind.downloadedVideo,
  ),
];
