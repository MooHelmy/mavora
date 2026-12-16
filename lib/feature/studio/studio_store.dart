import 'dart:async';

import 'package:flutter/foundation.dart';

import 'studio_models.dart';

enum StudioJobStatus { running, done, cancelled }

/// The translation currently being processed.
class StudioJob {
  StudioJob({required this.id, required this.draft});

  final String id;
  final StudioDraft draft;

  double progress = 0;
  StudioJobStatus status = StudioJobStatus.running;
  StudioProject? result;

  /// 0 تجهيز الصوت · 1 تفريغ الكلام · 2 ترجمة النصوص · 3 مزامنة التوقيتات · 4 تم
  int get stage {
    if (status == StudioJobStatus.done) return 4;
    if (progress < 0.2) return 0;
    if (progress < 0.55) return 1;
    if (progress < 0.85) return 2;
    return 3;
  }
}

/// Projects + the running job. Processing is *simulated*.
///
/// To make it real: in [startJob] send `draft.file` to your speech-to-text +
/// translation backend, update `job.progress` from its status, and build the
/// [StudioProject] from the returned segments instead of [_demoProject].
class StudioStore extends ChangeNotifier {
  StudioStore() {
    // The balance shows "-------" until it is "loaded".
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      credits = 250;
      notifyListeners();
    });
  }

  /// Remaining AI balance; `null` while loading.
  int? credits;

  final List<StudioProject> _projects = [];
  StudioJob? job;
  Timer? _ticker;
  int _counter = 0;

  /// Newest first.
  List<StudioProject> get projects => List.unmodifiable(_projects);

  StudioJob startJob(StudioDraft draft) {
    _ticker?.cancel();
    final j = StudioJob(id: 'sj-${_counter++}', draft: draft);
    job = j;
    _ticker = Timer.periodic(const Duration(milliseconds: 600), (_) => _tick());
    notifyListeners();
    return j;
  }

  void cancelJob() {
    final j = job;
    if (j == null || j.status != StudioJobStatus.running) return;
    j.status = StudioJobStatus.cancelled;
    _ticker?.cancel();
    _ticker = null;
    notifyListeners();
  }

  /// Adds the project, or replaces the one with the same id.
  void saveProject(StudioProject project) {
    final i = _projects.indexWhere((p) => p.id == project.id);
    if (i >= 0) {
      _projects[i] = project;
    } else {
      _projects.insert(0, project);
    }
    notifyListeners();
  }

  void removeProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void _tick() {
    final j = job;
    if (j == null || j.status != StudioJobStatus.running) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }

    j.progress += 0.04;
    if (j.progress >= 1) {
      j
        ..progress = 1
        ..status = StudioJobStatus.done
        ..result = _demoProject(j);
      // Saved right away so a project finished in the background is not lost.
      saveProject(j.result!);
      _ticker?.cancel();
      _ticker = null;
    }
    notifyListeners();
  }

  StudioProject _demoProject(StudioJob j) {
    final d = j.draft;
    return StudioProject(
      id: 'sp-${_counter++}',
      name: d.file.name,
      source: d.source ?? studioLanguages.first,
      target: d.target ?? studioLanguages[1],
      createdAt: DateTime.now(),
      durationSeconds: d.durationSeconds,
      segments: [
        SubtitleSegment(
          start: 0,
          end: 4,
          translated: 'Welcome to Mavora',
          original: 'مرحباً بكم في مافورا',
        ),
        SubtitleSegment(
          start: 4,
          end: 8,
          translated: "Let's explore the amazing world.",
          original: 'لنستكشف العالم المذهل.',
        ),
        SubtitleSegment(
          start: 8,
          end: 12,
          translated: 'Powered by AI technology.',
          original: 'مدعوم بتقنية الذكاء الاصطناعي',
        ),
        SubtitleSegment(
          start: 12,
          end: 16,
          translated: 'Enjoy your experience!',
          original: 'استمتع بتجربتك!',
        ),
      ],
    );
  }
}

final studioStore = StudioStore();
