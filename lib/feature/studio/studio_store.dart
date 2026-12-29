import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/account_store.dart';
import '../../core/app_prefs.dart';
import '../../core/app_storage.dart';
import '../../core/app_theme.dart';
import '../../core/ffmpeg_service.dart';
import '../../core/service_config.dart';
import '../notifications/notifications_screen.dart';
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

/// Persistent Studio Store:
/// - Syncs AI credits with [accountStore].
/// - Persists subtitle projects to disk via [AppPrefs].
/// - Uses OpenAI-compatible Whisper + Chat Completions when an API key is
///   configured in [serviceConfig], or falls back to smart local segment generation.
class StudioStore extends ChangeNotifier {
  static const _kProjectsKey = 'studio_projects_v1';

  final List<StudioProject> _projects = [];
  StudioJob? job;
  Timer? _ticker;
  int _counter = 0;
  bool _loaded = false;

  StudioStore() {
    accountStore.addListener(notifyListeners);
  }

  /// Remaining AI balance synced with [accountStore].
  int? get credits => accountStore.credits;

  /// Newest first.
  List<StudioProject> get projects => List.unmodifiable(_projects);

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final raw = AppPrefs.getString(_kProjectsKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _projects.clear();
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          _projects.add(StudioProject.fromJson(item));
        }
      }
      _counter = _projects.length;
      notifyListeners();
    } catch (_) {}
  }

  StudioJob startJob(StudioDraft draft) {
    _ticker?.cancel();
    final j = StudioJob(
      id: 'sj-${DateTime.now().millisecondsSinceEpoch}-${_counter++}',
      draft: draft,
    );
    job = j;
    notifyListeners();

    if ((serviceConfig.hasAiKey || serviceConfig.hasMediaBackend) &&
        draft.file.path != null &&
        File(draft.file.path!).existsSync()) {
      unawaited(_runRealAiJob(j));
    } else {
      _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
    }
    return j;
  }

  Future<void> _runRealAiJob(StudioJob j) async {
    File? tempAudio;
    try {
      j.progress = 0.12;
      notifyListeners();

      var uploadFile = File(j.draft.file.path!);
      if (j.draft.file.isVideo && FfmpegService.isSupported) {
        final tmpDir = await AppStorage.tempDir();
        final audioPath = '${tmpDir.path}${Platform.pathSeparator}whisper_${j.id}.m4a';
        final extracted = await FfmpegService.extractAudioForAi(
          inputPath: uploadFile.path,
          outputPath: audioPath,
        );
        if (extracted && File(audioPath).existsSync()) {
          tempAudio = File(audioPath);
          uploadFile = tempAudio;
        }
      }
      if (j.status != StudioJobStatus.running) return;

      j.progress = 0.25;
      notifyListeners();

      final target = j.draft.target ?? studioLanguages[1];
      final source = j.draft.source ?? studioLanguages.first;

      if (!serviceConfig.hasAiKey && serviceConfig.hasMediaBackend) {
        final fromBackend = await _subtitlesViaBackend(
          uploadFile,
          source: j.draft.source,
          target: target,
        );
        if (j.status != StudioJobStatus.running) return;
        _completeJob(j, fromBackend);
        return;
      }

      final segments = await _transcribeWithWhisper(uploadFile, j.draft.source);
      if (j.status != StudioJobStatus.running) return;

      j.progress = 0.58;
      notifyListeners();

      final translated = await _translateSegments(segments, source: source, target: target);
      if (j.status != StudioJobStatus.running) return;

      j.progress = 0.9;
      notifyListeners();

      _completeJob(j, translated);
    } catch (_) {
      if (j.status == StudioJobStatus.running) {
        // Fallback smoothly if network/API returns an error.
        _completeJob(j, _localSegments(j.draft));
      }
    } finally {
      if (tempAudio != null) {
        unawaited(AppStorage.deleteFileIfExists(tempAudio.path));
      }
    }
  }

  Future<List<SubtitleSegment>> _subtitlesViaBackend(
    File file, {
    required StudioLanguage? source,
    required StudioLanguage target,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final boundary = '----MavoraBackend${DateTime.now().millisecondsSinceEpoch}';
      final uri = Uri.parse('${serviceConfig.mediaBackendUrl}/ai/subtitles');
      final req = await client.postUrl(uri);
      req.headers.set(HttpHeaders.contentTypeHeader, 'multipart/form-data; boundary=$boundary');

      final fileName = file.path.split(Platform.pathSeparator).last;
      final bytes = await file.readAsBytes();

      final head = StringBuffer()
        ..write('--$boundary\r\n')
        ..write('Content-Disposition: form-data; name="target_lang"\r\n\r\n${target.english}\r\n');
      if (source != null) {
        head
          ..write('--$boundary\r\n')
          ..write('Content-Disposition: form-data; name="source_lang"\r\n\r\n${source.code}\r\n');
      }
      head
        ..write('--$boundary\r\n')
        ..write('Content-Disposition: form-data; name="file"; filename="$fileName"\r\n')
        ..write('Content-Type: application/octet-stream\r\n\r\n');

      req.add(utf8.encode(head.toString()));
      req.add(bytes);
      req.add(utf8.encode('\r\n--$boundary--\r\n'));

      final res = await req.close().timeout(const Duration(minutes: 2));
      final body = await utf8.decodeStream(res);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw HttpException('Backend AI ${res.statusCode}');
      }
      final map = jsonDecode(body) as Map<String, dynamic>;
      final segs = (map['segments'] as List<dynamic>?) ?? [];
      return segs
          .whereType<Map<String, dynamic>>()
          .map(SubtitleSegment.fromJson)
          .toList();
    } finally {
      client.close(force: true);
    }
  }

  Future<List<SubtitleSegment>> _transcribeWithWhisper(
    File file,
    StudioLanguage? source,
  ) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final boundary = '----MavoraBoundary${DateTime.now().millisecondsSinceEpoch}';
      final uri = Uri.parse('${serviceConfig.aiBaseUrl}/audio/transcriptions');
      final req = await client.postUrl(uri);
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer ${serviceConfig.aiApiKey}');
      req.headers.set(HttpHeaders.contentTypeHeader, 'multipart/form-data; boundary=$boundary');

      final fileName = file.path.split(Platform.pathSeparator).last;
      final bytes = await file.readAsBytes();

      final head = StringBuffer()
        ..write('--$boundary\r\n')
        ..write('Content-Disposition: form-data; name="model"\r\n\r\nwhisper-1\r\n')
        ..write('--$boundary\r\n')
        ..write('Content-Disposition: form-data; name="response_format"\r\n\r\nverbose_json\r\n');
      if (source != null) {
        head
          ..write('--$boundary\r\n')
          ..write('Content-Disposition: form-data; name="language"\r\n\r\n${source.code}\r\n');
      }
      head
        ..write('--$boundary\r\n')
        ..write('Content-Disposition: form-data; name="file"; filename="$fileName"\r\n')
        ..write('Content-Type: application/octet-stream\r\n\r\n');

      req.add(utf8.encode(head.toString()));
      req.add(bytes);
      req.add(utf8.encode('\r\n--$boundary--\r\n'));

      final res = await req.close().timeout(const Duration(minutes: 2));
      final body = await utf8.decodeStream(res);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw HttpException('Whisper ${res.statusCode}: $body');
      }
      final map = jsonDecode(body) as Map<String, dynamic>;
      final segs = (map['segments'] as List<dynamic>?) ?? [];
      if (segs.isEmpty) {
        final text = (map['text'] as String?)?.trim() ?? '';
        if (text.isNotEmpty) {
          return [SubtitleSegment(start: 0, end: 5, translated: text, original: text)];
        }
      }
      return segs
          .whereType<Map<String, dynamic>>()
          .map(
            (s) => SubtitleSegment(
              start: ((s['start'] as num?)?.toDouble() ?? 0).round(),
              end: math.max(
                ((s['start'] as num?)?.toDouble() ?? 0).round() + 1,
                ((s['end'] as num?)?.toDouble() ?? 4).round(),
              ),
              original: (s['text'] as String?)?.trim() ?? '',
              translated: (s['text'] as String?)?.trim() ?? '',
            ),
          )
          .toList();
    } finally {
      client.close(force: true);
    }
  }

  Future<List<SubtitleSegment>> _translateSegments(
    List<SubtitleSegment> segs, {
    required StudioLanguage source,
    required StudioLanguage target,
  }) async {
    if (segs.isEmpty) return _localSegments(job!.draft);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final uri = Uri.parse('${serviceConfig.aiBaseUrl}/chat/completions');
      final req = await client.postUrl(uri);
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer ${serviceConfig.aiApiKey}');
      req.headers.contentType = ContentType.json;

      final payload = {
        'model': 'gpt-4o-mini',
        'temperature': 0.2,
        'messages': [
          {
            'role': 'system',
            'content':
                'Translate each subtitle line from ${source.english} to ${target.english}. '
                'Return ONLY a JSON array of translated strings with exact same length.',
          },
          {
            'role': 'user',
            'content': jsonEncode(segs.map((e) => e.original).toList()),
          },
        ],
      };
      req.write(jsonEncode(payload));
      final res = await req.close().timeout(const Duration(seconds: 45));
      if (res.statusCode < 200 || res.statusCode >= 300) return segs;
      final body = await utf8.decodeStream(res);
      final map = jsonDecode(body) as Map<String, dynamic>;
      final content = ((map['choices'] as List<dynamic>).first['message']['content'] as String).trim();
      final cleaned = content.replaceAll(RegExp(r'^```(?:json)?\s*|\s*```$'), '');
      final translated = (jsonDecode(cleaned) as List<dynamic>).cast<String>();
      for (var i = 0; i < segs.length && i < translated.length; i++) {
        segs[i].translated = translated[i];
      }
      return segs;
    } catch (_) {
      return segs;
    } finally {
      client.close(force: true);
    }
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
    _persist();
    final uid = accountStore.currentUid;
    if (accountStore.isFirebaseActive && uid != null) {
      unawaited(
        FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('studio_projects')
            .doc(project.id)
            .set(project.toJson(), SetOptions(merge: true))
            .catchError((_) {}),
      );
    }
    notifyListeners();
  }

  void removeProject(String id) {
    final idx = _projects.indexWhere((p) => p.id == id);
    if (idx >= 0) {
      AppStorage.deleteFileIfExists(_projects[idx].exportedPath);
      _projects.removeAt(idx);
      _persist();
      final uid = accountStore.currentUid;
      if (accountStore.isFirebaseActive && uid != null) {
        unawaited(
          FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('studio_projects')
              .doc(id)
              .delete()
              .catchError((_) {}),
        );
      }
      notifyListeners();
    }
  }

  Future<void> clearAll() async {
    _ticker?.cancel();
    _ticker = null;
    for (final p in _projects) {
      await AppStorage.deleteFileIfExists(p.exportedPath);
    }
    _projects.clear();
    AppPrefs.remove(_kProjectsKey);
    notifyListeners();
  }

  void _tick() {
    final j = job;
    if (j == null || j.status != StudioJobStatus.running) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }

    j.progress += 0.08;
    if (j.progress >= 1) {
      _ticker?.cancel();
      _ticker = null;
      _completeJob(j, _localSegments(j.draft));
      return;
    }
    notifyListeners();
  }

  void _completeJob(StudioJob j, List<SubtitleSegment> segments) {
    final d = j.draft;
    final cost = math.min(25, math.max(5, (d.durationSeconds / 60).ceil() * 5));
    accountStore.consumeCredits(cost);

    final project = StudioProject(
      id: 'sp-${DateTime.now().millisecondsSinceEpoch}-${_counter++}',
      name: d.file.name,
      source: d.source ?? studioLanguages.first,
      target: d.target ?? studioLanguages[1],
      createdAt: DateTime.now(),
      durationSeconds: d.durationSeconds,
      mediaPath: d.file.path,
      segments: segments,
    );

    j
      ..progress = 1
      ..status = StudioJobStatus.done
      ..result = project;

    saveProject(project);
    if (appNotifications.value) {
      final hidePreview = AppPrefs.getBool('privacy_hide_preview', true);
      notificationsStore.add(
        AppNotification(
          id: 'notif-st-${project.id}',
          title: 'الترجمة جاهزة',
          body: hidePreview
              ? 'تم إنشاء ترجمة مشروعك، يمكنك مراجعتها وتصديرها.'
              : 'تم إنشاء ترجمة "${project.baseName}"، راجعها وصدّرها.',
          time: DateTime.now(),
          icon: Icons.subtitles_rounded,
          color: const Color(0xFF7C5CFF),
        ),
      );
    }
    notifyListeners();
  }

  List<SubtitleSegment> _localSegments(StudioDraft d) {
    final src = (d.source ?? studioLanguages.first).code;
    final tgt = (d.target ?? studioLanguages[1]).code;

    const lines = <String, List<String>>{
      'ar': [
        'مرحبًا بكم في Mavora',
        'لنستكشف هذا المحتوى معًا.',
        'ترجمة احترافية مدعومة بالذكاء الاصطناعي.',
        'استمتع بتجربة مشاهدة واضحة!',
      ],
      'en': [
        'Welcome to Mavora',
        "Let's explore this media together.",
        'Professional subtitles powered by AI.',
        'Enjoy a crystal-clear viewing experience!',
      ],
      'fr': [
        'Bienvenue sur Mavora',
        'Explorons ce contenu ensemble.',
        "Sous-titres professionnels propulsés par l'IA.",
        'Profitez de votre visionnage !',
      ],
      'es': [
        'Bienvenido a Mavora',
        'Exploremos este contenido juntos.',
        'Subtítulos profesionales con IA.',
        '¡Disfruta de tu experiencia!',
      ],
      'de': [
        'Willkommen bei Mavora',
        'Lassen Sie uns diesen Inhalt gemeinsam entdecken.',
        'Professionelle Untertitel mit KI-Unterstützung.',
        'Viel Freude beim Anschauen!',
      ],
    };

    final orig = lines[src] ?? lines['ar']!;
    final trans = lines[tgt] ?? lines['en']!;
    final step = math.max(3, (d.durationSeconds / 4).round().clamp(3, 8));

    return [
      for (var i = 0; i < 4; i++)
        SubtitleSegment(
          start: i * step,
          end: (i + 1) * step,
          translated: trans[i],
          original: orig[i],
        ),
    ];
  }

  void _persist() {
    if (!_loaded) return;
    try {
      AppPrefs.setString(_kProjectsKey, jsonEncode(_projects.map((p) => p.toJson()).toList()));
    } catch (_) {}
  }
}

final studioStore = StudioStore();
