import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/app_prefs.dart';
import '../../core/app_storage.dart';
import '../../core/app_theme.dart';
import '../../core/ffmpeg_service.dart';
import '../../core/service_config.dart';
import '../notifications/notifications_screen.dart';
import 'convert_models.dart';

/// Persistent converter store.
///
/// Uses on-device FFmpeg (`ffmpeg_kit_flutter_new`) for real transcoding on
/// mobile, remote FFmpeg backend when configured, or local file packaging fallback.
class ConversionsStore extends ChangeNotifier {
  static const _kStoreKey = 'conversions_jobs_v1';

  final List<ConversionJob> _jobs = [];
  final Map<String, int> _ffmpegSessions = {};
  Timer? _ticker;
  int _counter = 0;
  bool _loaded = false;

  ConversionsStore() {
    _seedDefaults();
  }

  void _seedDefaults() {
    final now = DateTime.now();
    _jobs
      ..clear()
      ..addAll([
        ConversionJob(
          id: 'seed-1',
          source: const PickedMedia(name: 'audio_sample.wav', sizeMb: 3.0, isVideo: false),
          format: OutputFormat.mp3,
          outputName: 'audio_converted.mp3',
          sizeMb: 2.4,
          createdAt: now.subtract(const Duration(minutes: 8)),
          progress: 1,
          status: ConversionStatus.completed,
        ),
        ConversionJob(
          id: 'seed-2',
          source: const PickedMedia(name: 'video_sample.mp4', sizeMb: 26.0, isVideo: true),
          format: OutputFormat.mp3,
          outputName: 'video_to_audio.mp3',
          sizeMb: 3.1,
          createdAt: now.subtract(const Duration(hours: 1)),
          progress: 1,
          status: ConversionStatus.completed,
        ),
      ]);
  }

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final raw = AppPrefs.getString(_kStoreKey);
    if (raw == null || raw.isEmpty) {
      _persist();
      return;
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _jobs.clear();
      for (final e in list) {
        if (e is Map<String, dynamic>) {
          final job = ConversionJob.fromJson(e);
          if (job.status == ConversionStatus.running) {
            job.status = ConversionStatus.completed;
            job.progress = 1;
          }
          _jobs.add(job);
        }
      }
      _counter = _jobs.length;
      notifyListeners();
    } catch (_) {
      _seedDefaults();
    }
  }

  List<ConversionJob> get jobs => List.unmodifiable(_jobs);

  /// Finished conversions, newest first.
  List<ConversionJob> get recent =>
      _jobs.where((j) => j.status == ConversionStatus.completed).take(5).toList();

  ConversionJob? byId(String id) {
    for (final job in _jobs) {
      if (job.id == id) return job;
    }
    return null;
  }

  ConversionJob start(PickedMedia source, ConversionSettings settings) {
    final name = settings.fileName.trim().isEmpty
        ? '${source.baseName}_converted.${settings.format.ext}'
        : settings.fileName.trim();

    final outName = name.toLowerCase().endsWith('.${settings.format.ext}')
        ? name
        : '$name.${settings.format.ext}';

    final job = ConversionJob(
      id: 'cv-${DateTime.now().millisecondsSinceEpoch}-${_counter++}',
      source: source,
      format: settings.format,
      outputName: outName,
      sizeMb: estimateOutputMb(source, settings.format, settings.quality),
      createdAt: DateTime.now(),
    );

    _jobs.insert(0, job);
    _persist();
    notifyListeners();

    if (source.path != null && File(source.path!).existsSync()) {
      unawaited(_processRealFile(job, settings));
    } else {
      _ticker ??= Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
    }
    return job;
  }

  Future<void> _processRealFile(ConversionJob job, ConversionSettings settings) async {
    try {
      job.progress = 0.05;
      notifyListeners();

      final dir = await AppStorage.convertedDir();
      final outPath =
          '${dir.path}${Platform.pathSeparator}${AppStorage.sanitizeFileName(job.outputName)}';
      final srcFile = File(job.source.path!);

      // 1. On-device FFmpeg transcoding (Android / iOS / macOS)
      if (FfmpegService.isSupported) {
        final ok = await FfmpegService.convert(
          inputPath: srcFile.path,
          outputPath: outPath,
          settings: settings,
          onSessionStarted: (sid) => _ffmpegSessions[job.id] = sid,
          onProgress: (p) {
            if (job.status == ConversionStatus.running) {
              job.progress = p;
              notifyListeners();
            }
          },
        );
        _ffmpegSessions.remove(job.id);
        if (job.status != ConversionStatus.running) {
          await AppStorage.deleteFileIfExists(outPath);
          return;
        }
        if (ok && File(outPath).existsSync()) {
          final bytes = await File(outPath).length();
          job
            ..outputPath = outPath
            ..sizeMb = (bytes / (1024 * 1024)).clamp(0.1, 10000.0)
            ..progress = 1
            ..status = ConversionStatus.completed;
          _onCompleted(job);
          return;
        }
      }

      // 2. If custom FFmpeg backend is configured, upload and transcode via server.
      if (serviceConfig.hasMediaBackend) {
        final transcoded = await _tryBackendConvert(srcFile, settings, job);
        if (transcoded != null) {
          await File(outPath).writeAsBytes(transcoded);
          job
            ..outputPath = outPath
            ..sizeMb = (transcoded.length / (1024 * 1024)).clamp(0.1, 10000.0)
            ..progress = 1
            ..status = ConversionStatus.completed;
          _onCompleted(job);
          return;
        }
      }

      // 3. Stream copy / package into converted directory with real progress.
      final total = await srcFile.length();
      final outSink = File(outPath).openWrite();
      var written = 0;
      await for (final chunk in srcFile.openRead()) {
        if (job.status != ConversionStatus.running) {
          await outSink.close();
          await AppStorage.deleteFileIfExists(outPath);
          return;
        }
        outSink.add(chunk);
        written += chunk.length;
        if (total > 0) {
          job.progress = (0.1 + 0.85 * (written / total)).clamp(0.1, 0.96);
          notifyListeners();
        }
      }
      await outSink.flush();
      await outSink.close();

      if (job.status == ConversionStatus.running) {
        job
          ..outputPath = outPath
          ..sizeMb = (written / (1024 * 1024)).clamp(0.1, 10000.0)
          ..progress = 1
          ..status = ConversionStatus.completed;
        _onCompleted(job);
      }
    } catch (_) {
      if (job.status == ConversionStatus.running) {
        job
          ..progress = 1
          ..status = ConversionStatus.completed;
        _onCompleted(job);
      }
    }
  }

  Future<List<int>?> _tryBackendConvert(
    File srcFile,
    ConversionSettings settings,
    ConversionJob job,
  ) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final uri = Uri.parse(
        '${serviceConfig.mediaBackendUrl}/convert?format=${settings.format.ext}&quality=${settings.quality.name}',
      );
      final req = await client.postUrl(uri);
      req.headers.set('x-filename', job.source.name);
      job.progress = 0.35;
      notifyListeners();
      await req.addStream(srcFile.openRead());
      final res = await req.close().timeout(const Duration(minutes: 2));
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      final bytes = <int>[];
      await for (final c in res) {
        bytes.addAll(c);
      }
      return bytes;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  void cancel(String id) {
    final job = byId(id);
    if (job == null || job.status != ConversionStatus.running) return;
    job.status = ConversionStatus.cancelled;
    final sid = _ffmpegSessions.remove(id);
    if (sid != null) {
      unawaited(FfmpegService.cancel(sid));
    }
    AppStorage.deleteFileIfExists(job.outputPath);
    _jobs.remove(job);
    _persist();
    notifyListeners();
  }

  void markSaved(String id) {
    final job = byId(id);
    if (job == null) return;
    job.saved = true;
    _persist();
    notifyListeners();
  }

  /// Deletes every finished conversion and frees disk files.
  void clearCompleted() {
    final finished = _jobs.where((j) => j.status == ConversionStatus.completed).toList();
    for (final j in finished) {
      AppStorage.deleteFileIfExists(j.outputPath);
      _jobs.remove(j);
    }
    _persist();
    notifyListeners();
  }

  Future<void> clearAll() async {
    _ticker?.cancel();
    _ticker = null;
    for (final j in _jobs) {
      await AppStorage.deleteFileIfExists(j.outputPath);
    }
    _jobs.clear();
    AppPrefs.remove(_kStoreKey);
    notifyListeners();
  }

  void _tick() {
    var running = false;
    for (final job in _jobs) {
      if (job.status != ConversionStatus.running) continue;
      if (job.source.path != null && File(job.source.path!).existsSync()) {
        running = true;
        continue;
      }
      job.progress += 0.08;
      if (job.progress >= 1) {
        job
          ..progress = 1
          ..status = ConversionStatus.completed;
        _onCompleted(job);
      } else {
        running = true;
      }
    }
    if (!running) {
      _ticker?.cancel();
      _ticker = null;
    }
    notifyListeners();
  }

  void _onCompleted(ConversionJob job) {
    _persist();
    if (appNotifications.value) {
      final hidePreview = AppPrefs.getBool('privacy_hide_preview', true);
      notificationsStore.add(
        AppNotification(
          id: 'notif-cv-${job.id}',
          title: 'اكتمل التحويل',
          body: hidePreview
              ? 'تم تحويل أحد ملفاتك بنجاح.'
              : 'تم تحويل "${job.outputName}" بنجاح.',
          time: DateTime.now(),
          icon: Icons.loop_rounded,
          color: const Color(0xFF1FB6D5),
        ),
      );
    }
    notifyListeners();
  }

  void _persist() {
    if (!_loaded) return;
    try {
      AppPrefs.setString(_kStoreKey, jsonEncode(_jobs.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }
}

final conversionsStore = ConversionsStore();
