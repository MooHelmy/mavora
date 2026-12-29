import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Resolves app-managed directories and performs safe disk operations
/// (downloads, converted media, exported subtitles, and temp cache cleanup).
abstract final class AppStorage {
  static Future<Directory> _baseDir() async {
    try {
      return await getApplicationDocumentsDirectory();
    } catch (_) {
      return Directory.systemTemp.createTempSync('mavora_docs_');
    }
  }

  static Future<Directory> _subDir(String name) async {
    final base = await _baseDir();
    final dir = Directory('${base.path}${Platform.pathSeparator}$name');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<Directory> downloadsDir() => _subDir('mavora_downloads');
  static Future<Directory> convertedDir() => _subDir('mavora_converted');
  static Future<Directory> exportsDir() => _subDir('mavora_exports');

  static Future<Directory> tempDir() async {
    try {
      return await getTemporaryDirectory();
    } catch (_) {
      return Directory.systemTemp;
    }
  }

  static Future<File> storeFile(String name) async {
    final base = await _baseDir();
    return File('${base.path}${Platform.pathSeparator}$name');
  }

  /// Calculates total bytes inside [dir] safely.
  static Future<int> dirSizeBytes(Directory dir) async {
    if (!dir.existsSync()) return 0;
    var total = 0;
    try {
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          total += await entity.length();
        }
      }
    } catch (_) {
      // Ignore transient OS permission/lock issues on temp files.
    }
    return total;
  }

  static Future<double> cacheSizeMb() async {
    final tmp = await tempDir();
    final bytes = await dirSizeBytes(tmp);
    return bytes / (1024 * 1024);
  }

  /// Deletes temporary files created by Mavora or cached thumbnails/exports.
  static Future<void> clearCache() async {
    try {
      final tmp = await tempDir();
      if (!tmp.existsSync()) return;
      await for (final entity in tmp.list(followLinks: false)) {
        try {
          if (entity is File) {
            await entity.delete();
          } else if (entity is Directory &&
              entity.path.split(Platform.pathSeparator).last.startsWith('mavora_')) {
            await entity.delete(recursive: true);
          }
        } catch (_) {}
      }
    } catch (_) {}
  }

  static Future<void> deleteFileIfExists(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final f = File(path);
      if (f.existsSync()) {
        await f.delete();
      }
    } catch (_) {}
  }

  static String sanitizeFileName(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[\\/:*?"<>|]+'), '_').trim();
    return cleaned.isEmpty ? 'mavora_file' : cleaned;
  }
}
