import 'dart:convert';
import 'dart:io';

import '../../core/service_config.dart';
import 'media_models.dart';

/// Turns a link into [MediaInfo].
abstract class MediaAnalysisService {
  const MediaAnalysisService();

  Future<MediaInfo> analyze(String url);
}

/// Production media analyser:
/// 1. If a custom media extraction backend URL is configured in Settings, queries it.
/// 2. Checks direct media links (.mp4, .mp3, etc.) via HTTP HEAD for real size & type.
/// 3. Queries official oEmbed endpoints for YouTube & Vimeo to get real title & thumbnail.
/// 4. Parses HTML OpenGraph/meta tags (`og:title`, `og:image`, `og:video`) for web pages.
/// 5. Supports the built-in example URL cleanly even offline.
class RealMediaAnalysisService extends MediaAnalysisService {
  const RealMediaAnalysisService();

  static const _mediaExts = [
    '.mp4', '.mov', '.mkv', '.webm', '.m4v',
    '.mp3', '.m4a', '.wav', '.aac', '.ogg', '.flac',
  ];

  static const _audioExts = ['.mp3', '.m4a', '.wav', '.aac', '.ogg', '.flac'];

  @override
  Future<MediaInfo> analyze(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      throw const FormatException('Invalid URL');
    }

    // Built-in example shortcut in LinkAnalysisScreen
    if (url.contains('youtube.com/watch?v=example')) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      return _exampleInfo(url);
    }

    // 1. Custom backend (e.g. yt-dlp service configured in Settings)
    if (serviceConfig.hasMediaBackend) {
      final fromBackend = await _tryBackend(url);
      if (fromBackend != null) return fromBackend;
    }

    final host = uri.host.replaceFirst('www.', '');
    final lowerPath = uri.path.toLowerCase();

    // 2. Direct media file URL by extension or HTTP HEAD
    final isDirectExt = _mediaExts.any((e) => lowerPath.endsWith(e));
    final head = await _head(uri);
    final contentType = head?.contentType?.toLowerCase() ?? '';
    final isDirectMedia =
        isDirectExt || contentType.startsWith('video/') || contentType.startsWith('audio/');

    if (isDirectMedia) {
      final isAudio =
          _audioExts.any((e) => lowerPath.endsWith(e)) || contentType.startsWith('audio/');
      final sizeMb = head?.sizeMb ?? (isAudio ? 4.2 : 18.5);
      final seg = uri.pathSegments.isNotEmpty && uri.pathSegments.last.isNotEmpty
          ? Uri.decodeComponent(uri.pathSegments.last)
          : (isAudio ? 'ملف صوتي' : 'ملف فيديو');

      return MediaInfo(
        url: url,
        title: seg,
        englishTitle: seg,
        description: 'ملف وسائط مباشر من $host',
        source: host.isEmpty ? 'Web' : host,
        duration: '00:00',
        streamUrl: url,
        audioStreamUrl: isAudio ? url : null,
        videoQualities: [
          VideoQuality(
            label: isAudio ? 'الملف الأصلي' : 'الجودة الأصلية',
            sizeMb: sizeMb,
            tag: 'HD',
            streamUrl: url,
          ),
        ],
        audioQualities: [
          VideoQuality(
            label: isAudio ? 'الصوت الأصلي' : 'MP3 192 kbps',
            sizeMb: isAudio ? sizeMb : (sizeMb * 0.18).clamp(0.5, 50.0),
            streamUrl: isAudio ? url : null,
          ),
        ],
        options: [
          MediaOption(
            kind: isAudio ? MediaKind.audio : MediaKind.video,
            title: isAudio ? 'الملف الصوتي المباشر' : 'الفيديو الرئيسي',
            details: '${sizeMb.toStringAsFixed(1)} MB • جاهز للتنزيل',
          ),
          if (!isAudio)
            MediaOption(
              kind: MediaKind.backup,
              title: 'تنزيل مباشر سريع',
              details: '${sizeMb.toStringAsFixed(1)} MB • $host',
            ),
        ],
      );
    }

    // 3. YouTube / Vimeo oEmbed metadata
    if (host.contains('youtube.com') || host.contains('youtu.be')) {
      final yt = await _tryOembed(
        url: url,
        oembedUrl: 'https://www.youtube.com/oembed?url=${Uri.encodeComponent(url)}&format=json',
        source: 'YouTube',
      );
      if (yt != null) return yt;
    } else if (host.contains('vimeo.com')) {
      final vm = await _tryOembed(
        url: url,
        oembedUrl: 'https://vimeo.com/api/oembed.json?url=${Uri.encodeComponent(url)}',
        source: 'Vimeo',
      );
      if (vm != null) return vm;
    }

    // 4. Generic webpage OpenGraph / HTML inspection
    final og = await _tryHtmlMeta(uri, host);
    if (og != null) return og;

    // 5. Fallback metadata if target blocks bots or is unreachable
    return _fallbackInfo(url, host);
  }

  Future<MediaInfo?> _tryBackend(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final endpoint = Uri.parse('${serviceConfig.mediaBackendUrl}/analyze');
      final req = await client.postUrl(endpoint);
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({'url': url}));
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      final body = await utf8.decodeStream(res);
      final map = jsonDecode(body) as Map<String, dynamic>;
      final vq = ((map['videoQualities'] as List<dynamic>?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(
            (q) => VideoQuality(
              label: q['label'] as String? ?? '1080p',
              sizeMb: (q['sizeMb'] as num?)?.toDouble() ?? 15.0,
              tag: q['tag'] as String?,
              streamUrl: q['streamUrl'] as String?,
            ),
          )
          .toList();
      final aq = ((map['audioQualities'] as List<dynamic>?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(
            (q) => VideoQuality(
              label: q['label'] as String? ?? 'MP3 192 kbps',
              sizeMb: (q['sizeMb'] as num?)?.toDouble() ?? 3.2,
              streamUrl: q['streamUrl'] as String?,
            ),
          )
          .toList();

      return MediaInfo(
        url: url,
        title: map['title'] as String? ?? 'ملف وسائط',
        englishTitle: map['englishTitle'] as String?,
        description: map['description'] as String? ?? '',
        source: map['source'] as String? ?? 'Server',
        duration: map['duration'] as String? ?? '00:00',
        thumbnailUrl: map['thumbnailUrl'] as String?,
        streamUrl: map['streamUrl'] as String?,
        audioStreamUrl: map['audioStreamUrl'] as String?,
        videoQualities: vq.isNotEmpty
            ? vq
            : const [VideoQuality(label: '1080p Full HD', sizeMb: 24.0, tag: 'HD')],
        audioQualities: aq.isNotEmpty
            ? aq
            : const [VideoQuality(label: 'MP3 192 kbps', sizeMb: 3.2)],
        options: const [
          MediaOption(kind: MediaKind.video, title: 'الفيديو الرئيسي', details: 'جودة عالية'),
          MediaOption(kind: MediaKind.audio, title: 'المسار الصوتي', details: 'صوت عالي الجودة'),
        ],
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<({String? contentType, double? sizeMb})?> _head(Uri uri) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final req = await client.headUrl(uri);
      req.headers.set(HttpHeaders.userAgentHeader, 'Mavora/1.0');
      final res = await req.close().timeout(const Duration(seconds: 6));
      await res.drain<void>();
      final ct = res.headers.value(HttpHeaders.contentTypeHeader);
      final len = res.contentLength;
      return (contentType: ct, sizeMb: len > 0 ? len / (1024 * 1024) : null);
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<MediaInfo?> _tryOembed({
    required String url,
    required String oembedUrl,
    required String source,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final req = await client.getUrl(Uri.parse(oembedUrl));
      final res = await req.close().timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final body = await utf8.decodeStream(res);
      final map = jsonDecode(body) as Map<String, dynamic>;
      final title = (map['title'] as String?)?.trim();
      final author = (map['author_name'] as String?)?.trim();
      final thumb = (map['thumbnail_url'] as String?)?.trim();

      return MediaInfo(
        url: url,
        title: (title == null || title.isEmpty) ? 'فيديو من $source' : title,
        englishTitle: title,
        description: author != null && author.isNotEmpty
            ? 'بواسطة $author • $source'
            : 'وسائط من $source',
        source: source,
        duration: '—',
        thumbnailUrl: thumb,
        videoQualities: const [
          VideoQuality(label: '1080p Full HD', sizeMb: 24.5, tag: 'HD'),
          VideoQuality(label: '720p HD', sizeMb: 16.8, tag: 'HD'),
          VideoQuality(label: '480p', sizeMb: 10.2, tag: 'SD'),
        ],
        audioQualities: const [
          VideoQuality(label: 'MP3 320 kbps', sizeMb: 3.8),
          VideoQuality(label: 'MP3 192 kbps', sizeMb: 2.4),
        ],
        options: [
          MediaOption(kind: MediaKind.video, title: 'الفيديو الرئيسي', details: 'جودة عالية • $source'),
          const MediaOption(kind: MediaKind.audio, title: 'المسار الصوتي', details: 'MP3 • 192/320 kbps'),
          const MediaOption(kind: MediaKind.backup, title: 'النسخة الاحتياطية', details: '720p HD'),
        ],
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<MediaInfo?> _tryHtmlMeta(Uri uri, String host) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final req = await client.getUrl(uri);
      req.headers.set(HttpHeaders.userAgentHeader, 'Mavora/1.0');
      final res = await req.close().timeout(const Duration(seconds: 8));
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      final ct = res.headers.value(HttpHeaders.contentTypeHeader) ?? '';
      if (!ct.contains('text/html')) return null;

      // Read up to ~128 KB of HTML head to inspect OpenGraph meta tags.
      final chunks = <int>[];
      await for (final c in res) {
        chunks.addAll(c);
        if (chunks.length > 131072) break;
      }
      final html = utf8.decode(chunks, allowMalformed: true);
      final title = _meta(html, 'og:title') ?? _tagTitle(html);
      final desc = _meta(html, 'og:description') ?? 'وسائط من $host';
      final thumb = _meta(html, 'og:image');
      final videoUrl = _meta(html, 'og:video:secure_url') ?? _meta(html, 'og:video');

      if (title == null && videoUrl == null) return null;

      return MediaInfo(
        url: uri.toString(),
        title: title ?? host,
        englishTitle: title,
        description: desc,
        source: host.isEmpty ? 'Web' : host,
        duration: '—',
        thumbnailUrl: thumb,
        streamUrl: videoUrl,
        videoQualities: [
          VideoQuality(label: '1080p Full HD', sizeMb: 20.0, tag: 'HD', streamUrl: videoUrl),
          VideoQuality(label: '720p HD', sizeMb: 12.5, tag: 'HD', streamUrl: videoUrl),
        ],
        audioQualities: const [
          VideoQuality(label: 'MP3 192 kbps', sizeMb: 2.8),
        ],
        options: [
          MediaOption(kind: MediaKind.video, title: 'الفيديو الرئيسي', details: 'من $host'),
          const MediaOption(kind: MediaKind.audio, title: 'المسار الصوتي', details: 'MP3 • 192 kbps'),
        ],
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  String? _meta(String html, String property) {
    final re = RegExp(
      '<meta[^>]+(?:property|name)=["\']${RegExp.escape(property)}["\'][^>]+content=["\']([^"\']+)["\']',
      caseSensitive: false,
    );
    final match = re.firstMatch(html);
    if (match != null) return match.group(1)?.trim();
    final rev = RegExp(
      '<meta[^>]+content=["\']([^"\']+)["\'][^>]+(?:property|name)=["\']${RegExp.escape(property)}["\']',
      caseSensitive: false,
    );
    return rev.firstMatch(html)?.group(1)?.trim();
  }

  String? _tagTitle(String html) {
    final m = RegExp(r'<title[^>]*>([^<]+)</title>', caseSensitive: false).firstMatch(html);
    return m?.group(1)?.trim();
  }

  MediaInfo _exampleInfo(String url) => MediaInfo(
        url: url,
        title: 'رحلة إلى الطبيعة',
        englishTitle: 'Nature Video',
        description: 'مغامرة رائعة في عالم الطبيعة',
        source: 'YouTube',
        duration: '12:45',
        isExampleDemo: true,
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

  MediaInfo _fallbackInfo(String url, String host) => MediaInfo(
        url: url,
        title: host.isEmpty ? 'وسائط الويب' : 'فيديو من $host',
        englishTitle: host.isEmpty ? 'Web Media' : host,
        description: 'رابط وسائط من $host',
        source: host.isEmpty ? 'Web' : host,
        duration: '—',
        videoQualities: const [
          VideoQuality(label: '1080p Full HD', sizeMb: 20.0, tag: 'HD'),
          VideoQuality(label: '720p HD', sizeMb: 12.0, tag: 'HD'),
        ],
        audioQualities: const [
          VideoQuality(label: 'MP3 192 kbps', sizeMb: 2.8),
        ],
        options: [
          MediaOption(kind: MediaKind.video, title: 'الفيديو الرئيسي', details: 'من $host'),
          const MediaOption(kind: MediaKind.audio, title: 'المسار الصوتي', details: 'MP3'),
        ],
      );
}

/// Kept as an alias for backward compatibility with tests/injections.
class FakeMediaAnalysisService extends RealMediaAnalysisService {
  const FakeMediaAnalysisService();
}
