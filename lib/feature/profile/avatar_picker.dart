import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/app_theme.dart';
import '../download_flow/flow_palette.dart';
import '../home/home_style.dart';

enum _Action { camera, gallery, remove }

/// The camera badge of الملف الشخصي: take a photo, pick one from the gallery
/// or remove the current one. The chosen photo is copied into the app's own
/// folder and its path is kept in [appAvatarPath] (saved by `AppPrefs`).
Future<void> changeAvatar(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final hasPhoto = appAvatarPath.value != null;

  final action = await showModalBottomSheet<_Action>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = FlowPalette.of(ctx);
      final red = p.isDark ? const Color(0xFFFF7A84) : const Color(0xFFE5303F);

      Widget option(IconData icon, String label, Color color, _Action value) => InkWell(
            onTap: () => Navigator.of(ctx).pop(value),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
              child: Row(
                children: [
                  Icon(icon, color: color, size: 26),
                  const SizedBox(width: 14),
                  Text(label, style: Hm.ar(16.5, weight: FontWeight.w600, color: color)),
                ],
              ),
            ),
          );

      return Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: EdgeInsets.fromLTRB(18, 12, 18, MediaQuery.of(ctx).padding.bottom + 16),
          decoration: BoxDecoration(
            color: p.isDark ? const Color(0xFF0E1A30) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border.all(color: p.cardBorder, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.radioIdle.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'تغيير الصورة الشخصية',
                style: Hm.ar(17, weight: FontWeight.w700, color: p.text),
              ),
              const SizedBox(height: 6),
              option(Icons.photo_camera_outlined, 'التقاط صورة', p.accent, _Action.camera),
              option(Icons.photo_library_outlined, 'اختيار من المعرض', p.accent, _Action.gallery),
              if (hasPhoto)
                option(Icons.delete_outline_rounded, 'إزالة الصورة', red, _Action.remove),
            ],
          ),
        ),
      );
    },
  );

  switch (action) {
    case null:
      return;
    case _Action.remove:
      _deleteFile(appAvatarPath.value);
      appAvatarPath.value = null;
      _say(messenger, 'تمت إزالة الصورة');
    case _Action.camera:
      await _pick(messenger, ImageSource.camera);
    case _Action.gallery:
      await _pick(messenger, ImageSource.gallery);
  }
}

Future<void> _pick(ScaffoldMessengerState messenger, ImageSource source) async {
  try {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.front,
    );
    if (picked == null) return; // cancelled

    // Keep our own copy (the picker's file lives in a cache the system may
    // clear). A new name each time, so Flutter never shows a stale image.
    final docs = await getApplicationDocumentsDirectory();
    final target = '${docs.path}${Platform.pathSeparator}'
        'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(target);

    _deleteFile(appAvatarPath.value);
    appAvatarPath.value = target;
    _say(messenger, 'تم تحديث الصورة الشخصية');
  } on PlatformException {
    _say(messenger, 'تعذّر الوصول إلى الكاميرا أو الصور، تأكد من منح الإذن من إعدادات الجهاز');
  } catch (_) {
    _say(messenger, 'تعذّر تحديث الصورة، حاول مرة أخرى');
  }
}

void _deleteFile(String? path) {
  if (path == null) return;
  try {
    final file = File(path);
    if (file.existsSync()) file.deleteSync();
  } catch (_) {
    // not important: a leftover file only wastes a few KB
  }
}

void _say(ScaffoldMessengerState messenger, String text) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Directionality(textDirection: TextDirection.rtl, child: Text(text)),
      ),
    );
}
