import 'media_models.dart';

/// Turns a link into [MediaInfo]. Replace [FakeMediaAnalysisService] with your
/// real backend call (yt-dlp server, your API, ...).
abstract class MediaAnalysisService {
  const MediaAnalysisService();

  Future<MediaInfo> analyze(String url);
}

/// Demo implementation: waits a moment and returns the "Nature Video" example
/// from the design for any valid link.
class FakeMediaAnalysisService extends MediaAnalysisService {
  const FakeMediaAnalysisService();

  @override
  Future<MediaInfo> analyze(String url) async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));

    final host = Uri.tryParse(url)?.host.replaceFirst('www.', '') ?? '';
    final source = host.contains('youtu')
        ? 'YouTube'
        : host.isEmpty
            ? 'Web'
            : host;

    return MediaInfo(
      url: url,
      title: 'رحلة إلى الطبيعة',
      englishTitle: 'Nature Video',
      description: 'مغامرة رائعة في عالم الطبيعة',
      source: source,
      duration: '12:45',
      videoQualities: const [
        VideoQuality(label: '1080p Full HD', sizeMb: 24.5, tag: 'HD'),
        VideoQuality(label: '720p HD', sizeMb: 16.8, tag: 'HD'),
        VideoQuality(label: '480p', sizeMb: 10.2, tag: 'SD'),
        VideoQuality(label: '360p', sizeMb: 7.1, tag: 'SD'),
      ],
      audioQualities: const [
        VideoQuality(label: 'MP3 320 kbps', sizeMb: 3.8),
        VideoQuality(label: 'MP3 192 kbps', sizeMb: 2.4),
        VideoQuality(label: 'MP3 128 kbps', sizeMb: 1.6),
      ],
      options: const [
        MediaOption(
          kind: MediaKind.video,
          title: 'الفيديو الرئيسي',
          details: 'جودة عالية • 12:45',
        ),
        MediaOption(
          kind: MediaKind.audio,
          title: 'المسار الصوتي',
          details: '3.8 MB • 12:45',
        ),
        MediaOption(
          kind: MediaKind.backup,
          title: 'النسخة الاحتياطية',
          details: '720p • 12:45',
        ),
      ],
    );
  }
}
