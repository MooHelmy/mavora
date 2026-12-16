import '../download_flow/media_models.dart';

enum DownloadStatus { downloading, queued, paused, completed, failed }

/// One download in the manager. [progress] and [status] change while it runs.
class DownloadItem {
  DownloadItem({
    required this.id,
    required this.title,
    required this.kind,
    required this.qualityLabel,
    required this.sizeMb,
    required this.createdAt,
    this.progress = 0,
    this.status = DownloadStatus.queued,
    this.thumbnailUrl,
    this.thumb = ThumbStyle.coast,
    this.isDemo = false,
  });

  final String id;
  final String title;
  final MediaKind kind;

  /// "1080p" / "720p" / "MP3 320 kbps"
  final String qualityLabel;
  final double sizeMb;
  final DateTime createdAt;
  final String? thumbnailUrl;
  final ThumbStyle thumb;

  /// Seed data shown in the design; kept out of the Home "recent" list.
  final bool isDemo;

  double progress;
  DownloadStatus status;
  DateTime? completedAt;

  bool get isAudio => kind == MediaKind.audio;

  /// Short chip text: "1080p" or "MP3".
  String get chipLabel => qualityLabel.split(' ').first;

  String get sizeText => '${sizeMb.toStringAsFixed(1)} MB';

  String get fileName => '${title.replaceAll(' ', '_')}.${isAudio ? 'mp3' : 'mp4'}';

  bool get isActiveTab =>
      status == DownloadStatus.downloading ||
      status == DownloadStatus.queued ||
      status == DownloadStatus.paused;

  bool get isWaiting => status == DownloadStatus.queued || status == DownloadStatus.paused;

  String get statusText => switch (status) {
        DownloadStatus.downloading => 'جاري التنزيل',
        DownloadStatus.queued => 'في الانتظار',
        DownloadStatus.paused => 'متوقف مؤقتًا',
        DownloadStatus.completed => 'اكتمل التنزيل',
        DownloadStatus.failed => 'فشل التنزيل',
      };
}

/// "الآن" / "قبل 5 دقائق" / "قبل ساعة" ...
String timeAgoAr(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);

  if (diff.inMinutes < 1) return 'الآن';
  if (diff.inMinutes < 60) {
    final m = diff.inMinutes;
    if (m == 1) return 'قبل دقيقة';
    if (m == 2) return 'قبل دقيقتين';
    return 'قبل $m ${m <= 10 ? 'دقائق' : 'دقيقة'}';
  }
  if (diff.inHours < 24) {
    final h = diff.inHours;
    if (h == 1) return 'قبل ساعة';
    if (h == 2) return 'قبل ساعتين';
    return 'قبل $h ${h <= 10 ? 'ساعات' : 'ساعة'}';
  }
  final d = diff.inDays;
  if (d == 1) return 'قبل يوم';
  if (d == 2) return 'قبل يومين';
  return 'قبل $d ${d <= 10 ? 'أيام' : 'يومًا'}';
}

/// "11 / 12 / 2026"
String dateAr(DateTime t) => '${t.day} / ${t.month} / ${t.year}';
