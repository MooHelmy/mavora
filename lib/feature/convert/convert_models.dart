/// Which shortcut card (or the main button) opened the converter.
enum ConvertPreset { any, videoToMp3, videoToAudio, audioToAudio }

/// What the file picker should offer.
enum PickKind { video, audio, any }

/// A file chosen by the user.
class PickedMedia {
  const PickedMedia({
    required this.name,
    required this.sizeMb,
    required this.isVideo,
    this.path,
  });

  final String name;
  final double sizeMb;
  final bool isVideo;
  final String? path;

  String get baseName {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  String get sizeText => '${sizeMb.toStringAsFixed(1)} MB';
}

/// Output formats shown on the "صيغة الإخراج" screen.
enum OutputFormat {
  mkv('MKV', 'يدعم مسارات متعددة', true),
  mp4('MP4', 'متوافق مع معظم الأجهزة', true),
  webm('WebM', 'مناسب للويب', true),
  mov('MOV', 'جودة فيديو عالية', true),
  wav('WAV', 'صوت غير مضغوط', false),
  mp3('MP3', 'حجم صغير وانتشار واسع', false),
  flac('FLAC', 'صوت عالي الجودة', false),
  m4a('M4A', 'مناسب للأجهزة المحمولة', false),
  aac('AAC', 'ضغط صوتي فعال', false);

  const OutputFormat(this.label, this.description, this.isVideo);

  final String label;
  final String description;
  final bool isVideo;

  /// File extension (the enum name, lower-case).
  String get ext => name;
}

enum ConvertQuality {
  high('عالية', '(أفضل جودة)', 0.9),
  medium('متوسطة', null, 0.6),
  low('منخفضة', null, 0.4),
  economy('اقتصادية', null, 0.25);

  const ConvertQuality(this.label, this.note, this.sizeFactor);

  final String label;
  final String? note;
  final double sizeFactor;
}

enum ConvertResolution {
  p1080('1080p'),
  p720('720p'),
  p480('480p');

  const ConvertResolution(this.label);

  final String label;
}

/// Everything chosen on the settings screen.
class ConversionSettings {
  ConversionSettings({
    required this.format,
    required this.fileName,
    this.quality = ConvertQuality.high,
    this.resolution = ConvertResolution.p1080,
    this.frameRate = defaultOption,
    this.codec = defaultOption,
    this.audioQuality = defaultOption,
  });

  static const defaultOption = 'الافتراضي';

  OutputFormat format;
  String fileName;
  ConvertQuality quality;
  ConvertResolution resolution;
  String frameRate;
  String codec;
  String audioQuality;
}

enum ConversionStatus { running, completed, cancelled }

/// One conversion in the converter store.
class ConversionJob {
  ConversionJob({
    required this.id,
    required this.source,
    required this.format,
    required this.outputName,
    required this.sizeMb,
    required this.createdAt,
    this.progress = 0,
    this.status = ConversionStatus.running,
    this.saved = false,
  });

  final String id;
  final PickedMedia source;
  final OutputFormat format;
  final String outputName;

  /// Estimated (and, once finished, final) size of the output.
  final double sizeMb;
  final DateTime createdAt;

  double progress;
  ConversionStatus status;
  bool saved;

  String get sizeText => '${sizeMb.toStringAsFixed(1)} MB';

  /// 0 = التجهيز, 1 = التحويل, 2 = الإنهاء
  int get stage {
    if (status == ConversionStatus.completed) return 3;
    if (progress < 0.12) return 0;
    if (progress < 0.92) return 1;
    return 2;
  }
}

/// Rough output size, just to show a believable number.
double estimateOutputMb(PickedMedia source, OutputFormat format, ConvertQuality quality) {
  final double factor;
  if (source.isVideo && !format.isVideo) {
    factor = 0.12;
  } else if (!source.isVideo && !format.isVideo) {
    factor = format == OutputFormat.wav || format == OutputFormat.flac ? 1.6 : 0.8;
  } else {
    factor = quality.sizeFactor;
  }
  final mb = source.sizeMb * factor;
  return mb < 0.1 ? 0.1 : mb;
}
