import '../convert/convert_models.dart' show PickedMedia;

/// A language of the subtitle studio.
class StudioLanguage {
  const StudioLanguage(this.code, this.native, this.arabic, this.english);

  final String code;

  /// Name in its own language ("Français").
  final String native;

  /// Name in Arabic ("الفرنسية").
  final String arabic;

  /// Name in English ("French").
  final String english;
}

const studioLanguages = <StudioLanguage>[
  StudioLanguage('ar', 'العربية', 'العربية', 'Arabic'),
  StudioLanguage('en', 'English', 'الإنجليزية', 'English'),
  StudioLanguage('fr', 'Français', 'الفرنسية', 'French'),
  StudioLanguage('es', 'Español', 'الإسبانية', 'Spanish'),
  StudioLanguage('de', 'Deutsch', 'الألمانية', 'German'),
];

StudioLanguage languageByCode(String code) =>
    studioLanguages.firstWhere((l) => l.code == code, orElse: () => studioLanguages.first);

/// "mm:ss" or "hh:mm:ss"
String formatClock(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

/// "00:00:04"
String formatStamp(int seconds) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(seconds ~/ 3600)}:${two((seconds % 3600) ~/ 60)}:${two(seconds % 60)}';
}

/// What the user picked in the studio before processing starts.
class StudioDraft {
  StudioDraft({required this.file, this.source, this.target});

  final PickedMedia file;

  /// `null` = اكتشاف تلقائي.
  StudioLanguage? source;
  StudioLanguage? target;

  int get durationSeconds => (file.sizeMb * 6).round().clamp(10, 36000);
}

/// One subtitle line.
class SubtitleSegment {
  SubtitleSegment({
    required this.start,
    required this.end,
    required this.translated,
    required this.original,
  });

  int start;
  int end;
  String translated;
  String original;

  SubtitleSegment copy() =>
      SubtitleSegment(start: start, end: end, translated: translated, original: original);

  Map<String, dynamic> toJson() => {
        'start': start,
        'end': end,
        'translated': translated,
        'original': original,
      };

  factory SubtitleSegment.fromJson(Map<String, dynamic> j) => SubtitleSegment(
        start: j['start'] as int? ?? 0,
        end: j['end'] as int? ?? 4,
        translated: j['translated'] as String? ?? '',
        original: j['original'] as String? ?? '',
      );
}

enum ExportMethod { srt, vtt, burn }

/// A subtitle project (after processing, edited, maybe exported).
class StudioProject {
  StudioProject({
    required this.id,
    required this.name,
    required this.source,
    required this.target,
    required this.segments,
    required this.createdAt,
    required this.durationSeconds,
    this.exportedAs,
    this.mediaPath,
    this.exportedPath,
  });

  final String id;
  final String name;
  final StudioLanguage source;
  final StudioLanguage target;
  final List<SubtitleSegment> segments;
  final DateTime createdAt;
  final int durationSeconds;
  ExportMethod? exportedAs;
  final String? mediaPath;
  String? exportedPath;

  String get baseName {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  /// The subtitle file content (SRT or WebVTT).
  String buildSubtitleFile(ExportMethod method) {
    final buffer = StringBuffer();
    if (method == ExportMethod.vtt) buffer.writeln('WEBVTT\n');

    for (var i = 0; i < segments.length; i++) {
      final s = segments[i];
      String stamp(int sec) {
        final t = formatStamp(sec);
        return method == ExportMethod.vtt ? '$t.000' : '$t,000';
      }

      if (method == ExportMethod.srt) buffer.writeln(i + 1);
      buffer.writeln('${stamp(s.start)} --> ${stamp(s.end)}');
      buffer.writeln(s.translated);
      buffer.writeln();
    }
    return buffer.toString();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'sourceCode': source.code,
        'targetCode': target.code,
        'segments': segments.map((s) => s.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'durationSeconds': durationSeconds,
        'exportedAs': exportedAs?.name,
        'mediaPath': mediaPath,
        'exportedPath': exportedPath,
      };

  factory StudioProject.fromJson(Map<String, dynamic> j) => StudioProject(
        id: j['id'] as String? ?? 'sp-0',
        name: j['name'] as String? ?? 'project.mp4',
        source: languageByCode(j['sourceCode'] as String? ?? 'ar'),
        target: languageByCode(j['targetCode'] as String? ?? 'en'),
        segments: ((j['segments'] as List<dynamic>?) ?? [])
            .whereType<Map<String, dynamic>>()
            .map(SubtitleSegment.fromJson)
            .toList(),
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
        durationSeconds: j['durationSeconds'] as int? ?? 16,
        exportedAs: j['exportedAs'] == null
            ? null
            : ExportMethod.values.firstWhere(
                (e) => e.name == j['exportedAs'],
                orElse: () => ExportMethod.srt,
              ),
        mediaPath: j['mediaPath'] as String?,
        exportedPath: j['exportedPath'] as String?,
      );
}
