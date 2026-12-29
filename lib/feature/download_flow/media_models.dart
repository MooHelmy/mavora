/// What the user is downloading.
enum MediaKind { video, audio, backup }

/// Which painted placeholder to use when there is no real thumbnail.
enum ThumbStyle { coast, lake }

class VideoQuality {
  const VideoQuality({
    required this.label,
    required this.sizeMb,
    this.tag,
    this.streamUrl,
  });

  /// e.g. "1080p Full HD"
  final String label;
  final double sizeMb;

  /// "HD" / "SD" badge (only the analysis-success screen shows it).
  final String? tag;

  /// Optional direct stream URL for this specific quality.
  final String? streamUrl;

  String get sizeText => '${sizeMb.toStringAsFixed(1)} MB';
}

/// One row of the "اختيار الوسائط" screen.
class MediaOption {
  const MediaOption({
    required this.kind,
    required this.title,
    required this.details,
  });

  final MediaKind kind;
  final String title;

  /// e.g. "جودة عالية • 12:45"
  final String details;
}

/// Result of analysing a link.
class MediaInfo {
  const MediaInfo({
    required this.url,
    required this.title,
    required this.description,
    required this.source,
    required this.duration,
    required this.videoQualities,
    required this.audioQualities,
    required this.options,
    this.englishTitle,
    this.thumbnailUrl,
    this.streamUrl,
    this.audioStreamUrl,
    this.isExampleDemo = false,
  });

  final String url;
  final String title;

  /// Shown on the "تم تحليل الرابط بنجاح" card when the video has a Latin title.
  final String? englishTitle;
  final String description;
  final String source; // YouTube, ...
  final String duration; // 12:45
  final String? thumbnailUrl;
  final List<VideoQuality> videoQualities;
  final List<VideoQuality> audioQualities;
  final List<MediaOption> options;

  /// Resolved direct media URL (if available from direct link, HTML meta, or backend).
  final String? streamUrl;
  final String? audioStreamUrl;
  final bool isExampleDemo;

  List<VideoQuality> qualitiesFor(MediaKind kind) =>
      kind == MediaKind.audio ? audioQualities : videoQualities;
}

/// What gets queued when the user finishes the flow.
class DownloadRequest {
  const DownloadRequest({
    required this.info,
    required this.kind,
    required this.quality,
  });

  final MediaInfo info;
  final MediaKind kind;
  final VideoQuality quality;

  String? get resolvedStreamUrl {
    if (quality.streamUrl != null && quality.streamUrl!.isNotEmpty) {
      return quality.streamUrl;
    }
    if (kind == MediaKind.audio && info.audioStreamUrl != null) {
      return info.audioStreamUrl;
    }
    return info.streamUrl;
  }
}
