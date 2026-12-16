import 'dart:async';

import 'package:flutter/foundation.dart';

import 'convert_models.dart';

/// In-memory converter with a *simulated* progress ticker.
///
/// To make it real (e.g. with ffmpeg_kit_flutter): keep [start], [cancel] and
/// [markSaved], and update `job.progress` / `job.status` from the real
/// conversion instead of [_tick], then call `notifyListeners()`.
class ConversionsStore extends ChangeNotifier {
  ConversionsStore() {
    final now = DateTime.now();
    // The two recent conversions from the design.
    _jobs.addAll([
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

  final List<ConversionJob> _jobs = [];
  Timer? _ticker;
  int _counter = 0;

  List<ConversionJob> get jobs => List.unmodifiable(_jobs);

  /// Finished conversions, newest first.
  List<ConversionJob> get recent => _jobs
      .where((j) => j.status == ConversionStatus.completed)
      .take(5)
      .toList();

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

    final job = ConversionJob(
      id: 'cv-${_counter++}',
      source: source,
      format: settings.format,
      outputName: name.toLowerCase().endsWith('.${settings.format.ext}')
          ? name
          : '$name.${settings.format.ext}',
      sizeMb: estimateOutputMb(source, settings.format, settings.quality),
      createdAt: DateTime.now(),
    );

    _jobs.insert(0, job);
    _ticker ??= Timer.periodic(const Duration(milliseconds: 600), (_) => _tick());
    notifyListeners();
    return job;
  }

  void cancel(String id) {
    final job = byId(id);
    if (job == null || job.status != ConversionStatus.running) return;
    job.status = ConversionStatus.cancelled;
    _jobs.remove(job);
    notifyListeners();
  }

  void markSaved(String id) {
    final job = byId(id);
    if (job == null) return;
    job.saved = true;
    notifyListeners();
  }

  /// Deletes every finished conversion (frees the space it used).
  void clearCompleted() {
    _jobs.removeWhere((j) => j.status == ConversionStatus.completed);
    notifyListeners();
  }

  void _tick() {
    var running = false;
    for (final job in _jobs) {
      if (job.status != ConversionStatus.running) continue;
      job.progress += 0.035;
      if (job.progress >= 1) {
        job
          ..progress = 1
          ..status = ConversionStatus.completed;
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
}

final conversionsStore = ConversionsStore();
