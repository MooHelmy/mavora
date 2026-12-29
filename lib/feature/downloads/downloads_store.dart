import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../core/account_store.dart';
import '../../core/app_prefs.dart';
import '../../core/app_storage.dart';
import '../../core/app_theme.dart';
import '../../core/service_config.dart';
import '../download_flow/media_models.dart';
import '../home/recent_activity.dart';
import '../notifications/notifications_screen.dart';
import 'download_item.dart';

/// Persistent downloads manager supporting real HTTP streaming downloads
/// (with pause/resume via Range requests) plus demo simulation for seed items.
class DownloadsStore extends ChangeNotifier {
  static const _kStoreKey = 'downloads_items_v1';
  static const _maxParallel = 2;

  final List<DownloadItem> _items = [];
  final Map<String, HttpClient> _activeClients = {};
  final Set<String> _activeHttpIds = {};
  Timer? _ticker;
  int _counter = 0;
  bool _loaded = false;

  DownloadsStore() {
    _seedDefaults();
  }

  void _seedDefaults() {
    final now = DateTime.now();
    _items
      ..clear()
      ..addAll([
        DownloadItem(
          id: 'seed-1',
          title: 'رحلة إلى الطبيعة',
          kind: MediaKind.video,
          qualityLabel: '1080p',
          sizeMb: 24.5,
          createdAt: now.subtract(const Duration(minutes: 3)),
          progress: 0.65,
          status: DownloadStatus.downloading,
          isDemo: true,
          isExampleDemo: true,
        ),
        DownloadItem(
          id: 'seed-2',
          title: 'الموسيقى الهادئة',
          kind: MediaKind.audio,
          qualityLabel: '720p',
          sizeMb: 3.8,
          createdAt: now.subtract(const Duration(minutes: 2)),
          status: DownloadStatus.queued,
          isDemo: true,
          isExampleDemo: true,
        ),
        DownloadItem(
          id: 'seed-3',
          title: 'مناظر طبيعية خلابة',
          kind: MediaKind.video,
          qualityLabel: '1080p',
          sizeMb: 31.2,
          createdAt: now.subtract(const Duration(minutes: 1)),
          progress: 0.97,
          status: DownloadStatus.downloading,
          thumb: ThumbStyle.lake,
          isDemo: true,
          isExampleDemo: true,
        ),
      ]);
    _ensureTicker();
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
      _items.clear();
      for (final e in list) {
        if (e is Map<String, dynamic>) {
          final item = DownloadItem.fromJson(e);
          // Any active HTTP download interrupted by app termination resumes cleanly as paused.
          if (item.status == DownloadStatus.downloading && !item.isDemo && !item.isExampleDemo) {
            item.status = DownloadStatus.paused;
          }
          _items.add(item);
        }
      }
      _counter = _items.length;
      _promoteQueued();
      _ensureTicker();
      notifyListeners();
    } catch (_) {
      _seedDefaults();
    }
  }

  List<DownloadItem> get items => List.unmodifiable(_items);

  DownloadItem? byId(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Home "النشاط الأخير": downloads started from the flow (newest first),
  /// then the demo history from the design.
  List<RecentActivity> get recent {
    final fresh = _items.where((e) => !e.isDemo).map(_toRecent);
    return [...fresh, ...demoRecentActivity].take(5).toList();
  }

  // ── actions ──────────────────────────────────────────────────────────────

  void add(DownloadRequest request) {
    final id = 'dl-${DateTime.now().millisecondsSinceEpoch}-${_counter++}';
    final stream = request.resolvedStreamUrl;
    final item = DownloadItem(
      id: id,
      title: request.info.title,
      kind: request.kind,
      qualityLabel: request.quality.label,
      sizeMb: request.quality.sizeMb,
      createdAt: DateTime.now(),
      thumbnailUrl: request.info.thumbnailUrl,
      sourceUrl: request.info.url,
      streamUrl: stream,
      isExampleDemo: request.info.isExampleDemo,
    );
    _items.insert(0, item);
    _promoteQueued();
    _ensureTicker();
    _persist();
    notifyListeners();
  }

  void pause(String id) {
    final item = byId(id);
    if (item == null || item.status != DownloadStatus.downloading) return;
    item.status = DownloadStatus.paused;
    _activeClients.remove(id)?.close(force: true);
    _activeHttpIds.remove(id);
    _promoteQueued();
    _persist();
    notifyListeners();
  }

  /// Start now / resume (also used by the ▶ button of a waiting item).
  void resume(String id) {
    final item = byId(id);
    if (item == null) return;
    if (item.status == DownloadStatus.paused || item.status == DownloadStatus.queued) {
      item
        ..status = DownloadStatus.downloading
        ..errorMessage = null;
      _startIfRealHttp(item);
      _ensureTicker();
      _persist();
      notifyListeners();
    }
  }

  void retry(String id) {
    final item = byId(id);
    if (item == null || item.status != DownloadStatus.failed) return;
    item
      ..progress = 0
      ..errorMessage = null
      ..status = DownloadStatus.queued;
    _promoteQueued();
    _ensureTicker();
    _persist();
    notifyListeners();
  }

  /// Removes the item (cancel for running ones, delete for finished ones).
  /// Returns where it was, so the UI can offer "undo" with [restore].
  (DownloadItem, int)? remove(String id) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index < 0) return null;
    _activeClients.remove(id)?.close(force: true);
    _activeHttpIds.remove(id);
    final item = _items.removeAt(index);
    if (item.status != DownloadStatus.completed) {
      AppStorage.deleteFileIfExists(item.localPath);
    }
    _promoteQueued();
    _persist();
    notifyListeners();
    return (item, index);
  }

  /// Deletes finished downloads: all of them, or only audio (`true`) /
  /// only video (`false`).
  void removeCompleted({bool? audio}) {
    final toDelete = _items
        .where(
          (e) => e.status == DownloadStatus.completed && (audio == null || e.isAudio == audio),
        )
        .toList();
    for (final item in toDelete) {
      AppStorage.deleteFileIfExists(item.localPath);
      _items.remove(item);
    }
    _persist();
    notifyListeners();
  }

  Future<void> clearAll() async {
    for (final client in _activeClients.values) {
      client.close(force: true);
    }
    _activeClients.clear();
    _activeHttpIds.clear();
    for (final item in _items) {
      await AppStorage.deleteFileIfExists(item.localPath);
    }
    _items.clear();
    _ticker?.cancel();
    _ticker = null;
    AppPrefs.remove(_kStoreKey);
    notifyListeners();
  }

  void restore(DownloadItem item, int index) {
    _items.insert(index.clamp(0, _items.length), item);
    _ensureTicker();
    _persist();
    notifyListeners();
  }

  // ── real HTTP downloader & simulation fallback ───────────────────────────

  void _promoteQueued() {
    var running = _items.where((e) => e.status == DownloadStatus.downloading).length;
    final queued = _items.where((e) => e.status == DownloadStatus.queued).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (final item in queued) {
      if (running >= _maxParallel) break;
      item.status = DownloadStatus.downloading;
      running++;
      _startIfRealHttp(item);
    }

    for (final item in _items) {
      if (item.status == DownloadStatus.downloading) {
        _startIfRealHttp(item);
      }
    }
  }

  bool _usesSimulatedTicker(DownloadItem item) => item.isDemo || item.isExampleDemo;

  void _startIfRealHttp(DownloadItem item) {
    if (_usesSimulatedTicker(item)) return;
    if (_activeHttpIds.contains(item.id)) return;

    final url = item.streamUrl;
    if (url == null || url.isEmpty) {
      item
        ..status = DownloadStatus.failed
        ..errorMessage =
            'الرابط لا يحتوي على ملف وسائط مباشر. أضف رابط خادم الاستخراج في الإعدادات أو استخدم رابط MP4/MP3 مباشر.';
      _notifyDownloadResult(item, success: false);
      _persist();
      notifyListeners();
      return;
    }

    _activeHttpIds.add(item.id);
    unawaited(_downloadHttp(item, url));
  }

  Future<void> _downloadHttp(DownloadItem item, String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    _activeClients[item.id] = client;
    IOSink? sink;

    try {
      if (serviceConfig.wifiOnly) {
        final results = await Connectivity().checkConnectivity();
        final onWifiOrEthernet = results.contains(ConnectivityResult.wifi) ||
            results.contains(ConnectivityResult.ethernet);
        if (!onWifiOrEthernet) {
          item
            ..status = DownloadStatus.paused
            ..errorMessage = 'متوقف مؤقتًا: التنزيل عبر Wi-Fi فقط مفعّل في الإعدادات';
          _activeHttpIds.remove(item.id);
          _persist();
          notifyListeners();
          return;
        }
      }

      final dir = await AppStorage.downloadsDir();
      final targetPath = '${dir.path}${Platform.pathSeparator}${AppStorage.sanitizeFileName(item.fileName)}';
      item.localPath = targetPath;
      final file = File(targetPath);
      final existingBytes = file.existsSync() ? await file.length() : 0;

      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'Mavora/1.0');
      if (existingBytes > 0) {
        req.headers.set(HttpHeaders.rangeHeader, 'bytes=$existingBytes-');
      }

      final res = await req.close();
      if (res.statusCode >= 400) {
        throw HttpException('HTTP ${res.statusCode}', uri: Uri.parse(url));
      }

      final isResumed = res.statusCode == 206 && existingBytes > 0;
      final totalBytes = res.contentLength > 0
          ? res.contentLength + (isResumed ? existingBytes : 0)
          : (item.sizeMb * 1024 * 1024).round();
      if (totalBytes > 0) {
        item.sizeMb = totalBytes / (1024 * 1024);
      }

      sink = file.openWrite(mode: isResumed ? FileMode.append : FileMode.write);
      var received = isResumed ? existingBytes : 0;
      var lastNotify = DateTime.now();

      await for (final chunk in res) {
        if (item.status != DownloadStatus.downloading) {
          await sink.flush();
          await sink.close();
          return;
        }
        sink.add(chunk);
        received += chunk.length;
        if (totalBytes > 0) {
          item.progress = (received / totalBytes).clamp(0.0, 0.99);
        }
        final now = DateTime.now();
        if (now.difference(lastNotify).inMilliseconds >= 350) {
          lastNotify = now;
          notifyListeners();
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (item.status == DownloadStatus.downloading) {
        item
          ..progress = 1
          ..status = DownloadStatus.completed
          ..completedAt = DateTime.now();
        _syncDownloadToFirestore(item);
        _notifyDownloadResult(item, success: true);
      }
    } catch (e) {
      await sink?.close();
      if (item.status == DownloadStatus.downloading) {
        item
          ..status = DownloadStatus.failed
          ..errorMessage = 'تعذّر تنزيل الملف من الخادم ($e)';
        _notifyDownloadResult(item, success: false);
      }
    } finally {
      _activeClients.remove(item.id)?.close(force: true);
      _activeHttpIds.remove(item.id);
      _promoteQueued();
      _persist();
      notifyListeners();
    }
  }

  void _ensureTicker() {
    final hasSimulated = _items.any(
      (e) =>
          _usesSimulatedTicker(e) &&
          (e.status == DownloadStatus.downloading || e.status == DownloadStatus.queued),
    );
    if (!hasSimulated) return;
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    var changed = false;
    for (final item in _items) {
      if (!_usesSimulatedTicker(item) || item.status != DownloadStatus.downloading) continue;
      changed = true;
      item.progress += item.isAudio ? 0.06 : 0.04;
      if (item.progress >= 1) {
        item
          ..progress = 1
          ..status = DownloadStatus.completed
          ..completedAt = DateTime.now();
        if (!item.isDemo) {
          _notifyDownloadResult(item, success: true);
        }
      }
    }
    _promoteQueued();

    final busy = _items.any(
      (e) =>
          _usesSimulatedTicker(e) &&
          (e.status == DownloadStatus.downloading || e.status == DownloadStatus.queued),
    );
    if (!busy) {
      _ticker?.cancel();
      _ticker = null;
    }
    if (changed) {
      _persist();
      notifyListeners();
    }
  }

  void _notifyDownloadResult(DownloadItem item, {required bool success}) {
    if (!appNotifications.value) return;
    final hidePreview = AppPrefs.getBool('privacy_hide_preview', true);
    notificationsStore.add(
      AppNotification(
        id: 'notif-dl-${item.id}',
        title: success ? 'اكتمل التنزيل' : 'فشل التنزيل',
        body: hidePreview
            ? (success ? 'اكتمل تنزيل أحد الملفات بنجاح.' : 'تعذّر إكمال أحد التنزيلات.')
            : (success
                ? 'تم تحميل "${item.title}" بنجاح.'
                : 'تعذّر تحميل "${item.title}".'),
        time: DateTime.now(),
        icon: success ? Icons.file_download_done_rounded : Icons.error_outline_rounded,
        color: success ? const Color(0xFF2DB872) : const Color(0xFFE5303F),
      ),
    );
  }

  void _syncDownloadToFirestore(DownloadItem item) {
    final uid = accountStore.currentUid;
    if (!accountStore.isFirebaseActive || uid == null || item.isDemo) return;
    unawaited(
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('downloads')
          .doc(item.id)
          .set(item.toJson(), SetOptions(merge: true))
          .catchError((_) {}),
    );
  }

  void _persist() {
    if (!_loaded) return;
    try {
      final data = _items.map((e) => e.toJson()).toList();
      AppPrefs.setString(_kStoreKey, jsonEncode(data));
    } catch (_) {}
  }

  RecentActivity _toRecent(DownloadItem e) => RecentActivity(
        title: e.fileName,
        subtitle: switch (e.status) {
          DownloadStatus.completed => 'تم التحميل بنجاح',
          DownloadStatus.failed => 'فشل التحميل',
          DownloadStatus.downloading => 'جاري التنزيل',
          _ => 'تمت الإضافة إلى التنزيلات',
        },
        timeAgo: timeAgoAr(e.createdAt),
        kind: e.isAudio ? ActivityKind.downloadedAudio : ActivityKind.downloadedVideo,
        downloadId: e.id,
      );
}

final downloadsStore = DownloadsStore();
