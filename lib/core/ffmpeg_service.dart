import 'dart:async';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/foundation.dart';

import '../feature/convert/convert_models.dart';

/// On-device FFmpeg / FFprobe wrapper for media conversion, audio extraction,
/// duration probing, and burning subtitles into video.
abstract final class FfmpegService {
  static bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  /// Probes media duration in milliseconds via FFprobe, or null if unavailable.
  static Future<int?> probeDurationMs(String inputPath) async {
    if (!isSupported) return null;
    try {
      final session = await FFprobeKit.getMediaInformation(inputPath);
      final info = session.getMediaInformation();
      final raw = info?.getDuration();
      if (raw == null) return null;
      final sec = double.tryParse(raw);
      return sec == null ? null : (sec * 1000).round();
    } catch (_) {
      return null;
    }
  }

  /// Converts [inputPath] to [outputPath] according to [settings].
  /// Returns `(success: bool, sessionId: int?)` via completion or cancels cleanly.
  static Future<bool> convert({
    required String inputPath,
    required String outputPath,
    required ConversionSettings settings,
    void Function(double progress)? onProgress,
    void Function(int sessionId)? onSessionStarted,
  }) async {
    if (!isSupported) return false;

    final durationMs = await probeDurationMs(inputPath);
    final args = _buildConvertArgs(inputPath, outputPath, settings);

    final completer = Completer<bool>();
    try {
      final session = await FFmpegKit.executeWithArgumentsAsync(
        args,
        (completedSession) async {
          final rc = await completedSession.getReturnCode();
          if (!completer.isCompleted) {
            completer.complete(ReturnCode.isSuccess(rc));
          }
        },
        null,
        (stats) {
          if (durationMs != null && durationMs > 0 && onProgress != null) {
            final ratio = (stats.getTime() / durationMs).clamp(0.02, 0.98);
            onProgress(ratio);
          }
        },
      );
      final sid = session.getSessionId();
      if (sid != null && onSessionStarted != null) {
        onSessionStarted(sid);
      }
      return await completer.future;
    } catch (_) {
      return false;
    }
  }

  /// Extracts a compact AAC/M4A audio file from [inputPath] for AI Whisper.
  static Future<bool> extractAudioForAi({
    required String inputPath,
    required String outputPath,
  }) async {
    if (!isSupported) return false;
    try {
      final session = await FFmpegKit.executeWithArguments([
        '-y',
        '-i',
        inputPath,
        '-vn',
        '-ac',
        '1',
        '-ar',
        '16000',
        '-b:a',
        '64k',
        outputPath,
      ]);
      final rc = await session.getReturnCode();
      return ReturnCode.isSuccess(rc);
    } catch (_) {
      return false;
    }
  }

  /// Burns [srtPath] subtitles directly into [videoPath] -> [outputPath].
  static Future<bool> burnSubtitles({
    required String videoPath,
    required String srtPath,
    required String outputPath,
    String? fontName,
    String? sizeLabel,
    String? colorLabel,
  }) async {
    if (!isSupported) return false;

    final fontSize = switch (sizeLabel) {
      'صغير' => 16,
      'كبير' => 28,
      _ => 22,
    };
    // ASS colour format is &HBBGGRR
    final assColor = switch (colorLabel) {
      'أصفر' => '&H0000FFFF',
      'أزرق سماوي' => '&H00FFFF00',
      'أخضر' => '&H0000FF00',
      _ => '&H00FFFFFF',
    };
    final escapedSrt = srtPath
        .replaceAll(r'\', '/')
        .replaceAll(':', r'\:')
        .replaceAll("'", r"\'");

    final style = StringBuffer('FontSize=$fontSize,PrimaryColour=$assColor');
    if (fontName != null && fontName != 'افتراضي') {
      style.write(',FontName=$fontName');
    }

    try {
      final session = await FFmpegKit.executeWithArguments([
        '-y',
        '-i',
        videoPath,
        '-vf',
        "subtitles='$escapedSrt':force_style='$style'",
        '-c:a',
        'copy',
        outputPath,
      ]);
      final rc = await session.getReturnCode();
      return ReturnCode.isSuccess(rc);
    } catch (_) {
      return false;
    }
  }

  static Future<void> cancel(int? sessionId) async {
    if (!isSupported || sessionId == null) return;
    try {
      await FFmpegKit.cancel(sessionId);
    } catch (_) {}
  }

  static List<String> _buildConvertArgs(
    String inputPath,
    String outputPath,
    ConversionSettings settings,
  ) {
    final args = <String>['-y', '-i', inputPath];
    final fmt = settings.format;

    if (!fmt.isVideo) {
      args.add('-vn');
      switch (fmt) {
        case OutputFormat.mp3:
          args.addAll(['-c:a', 'libmp3lame']);
        case OutputFormat.wav:
          args.addAll(['-c:a', 'pcm_s16le']);
        case OutputFormat.flac:
          args.addAll(['-c:a', 'flac']);
        case OutputFormat.m4a || OutputFormat.aac:
          args.addAll(['-c:a', 'aac']);
        default:
          break;
      }
      if (fmt != OutputFormat.wav && fmt != OutputFormat.flac) {
        final ab = _audioBitrate(settings);
        if (ab != null) args.addAll(['-b:a', ab]);
      }
      args.add(outputPath);
      return args;
    }

    // Video target
    final vCodec = switch (settings.codec) {
      'H.264' => 'libx264',
      'H.265 (HEVC)' => 'libx265',
      'VP9' => 'libvpx-vp9',
      _ => fmt == OutputFormat.webm ? 'libvpx-vp9' : 'libx264',
    };
    args.addAll(['-c:v', vCodec]);

    final crf = switch (settings.quality) {
      ConvertQuality.high => '18',
      ConvertQuality.medium => '23',
      ConvertQuality.low => '28',
      ConvertQuality.economy => '32',
    };
    args.addAll(['-crf', crf]);

    final scaleH = switch (settings.resolution) {
      ConvertResolution.p1080 => '1080',
      ConvertResolution.p720 => '720',
      ConvertResolution.p480 => '480',
    };
    args.addAll(['-vf', 'scale=-2:$scaleH']);

    final fps = switch (settings.frameRate) {
      '24 fps' => '24',
      '30 fps' => '30',
      '60 fps' => '60',
      _ => null,
    };
    if (fps != null) args.addAll(['-r', fps]);

    args.addAll(['-c:a', fmt == OutputFormat.webm ? 'libopus' : 'aac']);
    final ab = _audioBitrate(settings);
    if (ab != null) args.addAll(['-b:a', ab]);

    if (fmt == OutputFormat.mp4 || fmt == OutputFormat.mov) {
      args.addAll(['-movflags', '+faststart']);
    }

    args.add(outputPath);
    return args;
  }

  static String? _audioBitrate(ConversionSettings settings) {
    switch (settings.audioQuality) {
      case '128 kbps':
        return '128k';
      case '192 kbps':
        return '192k';
      case '320 kbps':
        return '320k';
      default:
        return switch (settings.quality) {
          ConvertQuality.high => '256k',
          ConvertQuality.medium => '192k',
          ConvertQuality.low => '128k',
          ConvertQuality.economy => '96k',
        };
    }
  }
}
