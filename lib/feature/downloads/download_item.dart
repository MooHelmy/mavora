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
    this.sourceUrl,
    this.streamUrl,
    this.localPath,
    this.errorMessage,
    this.completedAt,
    this.isExampleDemo = false,
  });

  final String id;
  final String title;
  final MediaKind kind;

  /// "1080p" / "720p" / "MP3 320 kbps"
  final String qualityLabel;
  double sizeMb;
  final DateTime createdAt;
  final String? thumbnailUrl;
  final ThumbStyle thumb;

  /// Seed data shown in the design; kept out of the Home "recent" list.
  final bool isDemo;
  final bool isExampleDemo;

  final String? sourceUrl;
  final String? streamUrl;
  String? localPath;
  String? errorMessage;

  double progress;
  DownloadStatus status;
  DateTime? completedAt;

  bool get isAudio => kind == MediaKind.audio;

  /// Short chip text: "1080p" or "MP3".
  String get chipLabel => qualityLabel.split(' ').first;

  String get sizeText => '${sizeMb.toStringAsFixed(1)} MB';

  String get fileName => '${title.replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '_')}.${isAudio ? 'mp3' : 'mp4'}';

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

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'kind': kind.name,
        'qualityLabel': qualityLabel,
        'sizeMb': sizeMb,
        'createdAt': createdAt.toIso8601String(),
        'thumbnailUrl': thumbnailUrl,
        'thumb': thumb.name,
        'isDemo': isDemo,
        'isExampleDemo': isExampleDemo,
        'sourceUrl': sourceUrl,
        'streamUrl': streamUrl,
        'localPath': localPath,
        'errorMessage': errorMessage,
        'progress': progress,
        'status': status.name,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory DownloadItem.fromJson(Map<String, dynamic> j) => DownloadItem(
        id: j['id'] as String? ?? 'dl-0',
        title: j['title'] as String? ?? 'ملف وسائط',
        kind: MediaKind.values.firstWhere(
          (k) => k.name == j['kind'],
          orElse: () => MediaKind.video,
        ),
        qualityLabel: j['qualityLabel'] as String? ?? '1080p',
        sizeMb: (j['sizeMb'] as num?)?.toDouble() ?? 10.0,
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
        thumbnailUrl: j['thumbnailUrl'] as String?,
        thumb: ThumbStyle.values.firstWhere(
          (t) => t.name == j['thumb'],
          orElse: () => ThumbStyle.coast,
        ),
        isDemo: j['isDemo'] as bool? ?? false,
        isExampleDemo: j['isExampleDemo'] as bool? ?? false,
        sourceUrl: j['sourceUrl'] as String?,
        streamUrl: j['streamUrl'] as String?,
        localPath: j['localPath'] as String?,
        errorMessage: j['errorMessage'] as String?,
        progress: (j['progress'] as num?)?.toDouble() ?? 0,
        status: DownloadStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => DownloadStatus.paused,
        ),
        completedAt: DateTime.tryParse(j['completedAt'] as String? ?? ''),
      );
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
