import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mavora/core/account_store.dart';
import 'package:mavora/core/app_prefs.dart';
import 'package:mavora/core/service_config.dart';
import 'package:mavora/feature/auth/login_screen.dart';
import 'package:mavora/feature/auth/signup_screen.dart';
import 'package:mavora/feature/convert/conversions_store.dart';
import 'package:mavora/feature/convert/convert_models.dart';
import 'package:mavora/feature/download_flow/download_flow.dart';
import 'package:mavora/feature/download_flow/media_analysis_service.dart';
import 'package:mavora/feature/download_flow/media_models.dart';
import 'package:mavora/feature/download_flow/settings_screen.dart';
import 'package:mavora/feature/downloads/download_item.dart';
import 'package:mavora/feature/downloads/downloads_store.dart';
import 'package:mavora/feature/home/home_screen.dart';
import 'package:mavora/feature/studio/studio_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.init();
    serviceConfig.load();
    await accountStore.load(enableFirebase: false);
  });

  group('AccountStore & Auth', () {
    test('signs up, prevents duplicates, logs in, resets and changes password', () async {
      expect(accountStore.isLoggedIn, isFalse);

      // Sign up new user
      final signUpErr = await accountStore.signUp(
        name: 'سارة علي',
        email: 'sara@mavora.app',
        password: 'Password1!',
      );
      expect(signUpErr, isNull);
      expect(accountStore.isLoggedIn, isTrue);
      expect(accountStore.profile.name, 'سارة علي');
      expect(accountStore.credits, 50);

      // Duplicate signup rejected
      final dupErr = await accountStore.signUp(
        name: 'سارة 2',
        email: 'SARA@mavora.app',
        password: 'Password1!',
      );
      expect(dupErr, isNotNull);

      // Change password
      expect(
        await accountStore.changePassword(
          currentPassword: 'wrong',
          newPassword: 'NewPassword2!',
        ),
        isNotNull,
      );
      expect(
        await accountStore.changePassword(
          currentPassword: 'Password1!',
          newPassword: 'NewPassword2!',
        ),
        isNull,
      );

      // Logout & login with new password
      accountStore.logout();
      expect(accountStore.isLoggedIn, isFalse);
      expect(
        await accountStore.login(email: 'sara@mavora.app', password: 'Password1!'),
        isNotNull,
      );
      expect(
        await accountStore.login(email: 'sara@mavora.app', password: 'NewPassword2!'),
        isNull,
      );
      expect(accountStore.isLoggedIn, isTrue);

      // Password reset flow
      final code = accountStore.requestPasswordReset('sara@mavora.app');
      expect(code, isNotNull);
      expect(code!.length, 6);
      expect(
        accountStore.completePasswordReset(
          email: 'sara@mavora.app',
          code: '000000',
          newPassword: 'ResetPass3!',
        ),
        isNotNull,
      );
      expect(
        accountStore.completePasswordReset(
          email: 'sara@mavora.app',
          code: code,
          newPassword: 'ResetPass3!',
        ),
        isNull,
      );
    });

    test('manages subscription, daily rewards, and app lock PIN', () async {
      await accountStore.login(email: 'ahmed@example.com', password: 'Mavora@123');
      expect(accountStore.profile.isPremium, isTrue);

      final before = accountStore.credits;
      final added = accountStore.claimDailyReward(amount: 15);
      expect(added, 15);
      expect(accountStore.credits, before + 15);
      expect(accountStore.canClaimDailyReward, isFalse);

      accountStore.cancelSubscription();
      expect(accountStore.subscription.active, isFalse);
      expect(accountStore.profile.isPremium, isFalse);

      accountStore.activateSubscription(
        planId: 'pro',
        planName: 'الباقة الاحترافية',
        isYearly: true,
        paymentMethod: 'VISA •••• 4242',
        features: const ['تحويل غير محدود'],
        bonusCredits: 1500,
      );
      expect(accountStore.profile.isPremium, isTrue);
      expect(accountStore.credits, before + 15 + 1500);

      accountStore.setAppLockPin('4321');
      expect(accountStore.isAppLockEnabled, isTrue);
      accountStore.lockApp();
      expect(accountStore.isUnlocked, isFalse);
      expect(accountStore.unlockWithPin('0000'), isFalse);
      expect(accountStore.unlockWithPin('4321'), isTrue);
      accountStore.disableAppLock();
      expect(accountStore.isAppLockEnabled, isFalse);
    });
  });

  group('DownloadFlow & Stores', () {
    test('normalizes URLs and analyzes example link', () async {
      expect(DownloadFlow.normalizeUrl(''), isNull);
      expect(DownloadFlow.normalizeUrl('not a url'), isNull);
      expect(
        DownloadFlow.normalizeUrl('youtube.com/watch?v=example'),
        'https://youtube.com/watch?v=example',
      );

      const service = RealMediaAnalysisService();
      final info = await service.analyze('https://www.youtube.com/watch?v=example');
      expect(info.source, 'YouTube');
      expect(info.isExampleDemo, isTrue);
      expect(info.videoQualities, isNotEmpty);
    });

    test('downloadsStore add, pause, resume, remove and restore', () async {
      await downloadsStore.load();
      final initialCount = downloadsStore.items.length;

      const info = MediaInfo(
        url: 'https://www.youtube.com/watch?v=example',
        title: 'اختبار التنزيل',
        description: 'وصف',
        source: 'YouTube',
        duration: '01:00',
        isExampleDemo: true,
        videoQualities: [VideoQuality(label: '1080p', sizeMb: 12.0)],
        audioQualities: [VideoQuality(label: 'MP3', sizeMb: 2.0)],
        options: [MediaOption(kind: MediaKind.video, title: 'فيديو', details: '1080p')],
      );

      downloadsStore.add(
        DownloadRequest(info: info, kind: MediaKind.video, quality: info.videoQualities.first),
      );
      expect(downloadsStore.items.length, initialCount + 1);
      final added = downloadsStore.items.first;
      expect(added.title, 'اختبار التنزيل');

      downloadsStore.pause(added.id);
      if (added.status == DownloadStatus.paused) {
        downloadsStore.resume(added.id);
        expect(added.status, DownloadStatus.downloading);
      }

      final removed = downloadsStore.remove(added.id);
      expect(removed, isNotNull);
      downloadsStore.restore(removed!.$1, removed.$2);
      expect(downloadsStore.byId(added.id), isNotNull);
    });

    test('conversionsStore processes real local temp file', () async {
      await conversionsStore.load();
      final tmp = await Directory.systemTemp.createTemp('mavora_test_');
      final src = File('${tmp.path}${Platform.pathSeparator}clip.mp4');
      await src.writeAsBytes(List<int>.filled(4096, 42));

      final job = conversionsStore.start(
        PickedMedia(name: 'clip.mp4', sizeMb: 0.1, isVideo: true, path: src.path),
        ConversionSettings(format: OutputFormat.mp4, fileName: 'clip_out'),
      );

      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(job.status, ConversionStatus.completed);
      expect(job.outputPath, isNotNull);
      expect(File(job.outputPath!).existsSync(), isTrue);

      conversionsStore.markSaved(job.id);
      expect(job.saved, isTrue);

      await tmp.delete(recursive: true);
    });

    test('StudioProject generates valid SRT and WebVTT formats', () {
      final project = StudioProject(
        id: 'sp-test',
        name: 'demo.mp4',
        source: studioLanguages[0],
        target: studioLanguages[1],
        createdAt: DateTime(2026),
        durationSeconds: 10,
        segments: [
          SubtitleSegment(start: 0, end: 4, translated: 'Hello', original: 'مرحبا'),
        ],
      );

      final srt = project.buildSubtitleFile(ExportMethod.srt);
      expect(srt, contains('00:00:00,000 --> 00:00:04,000'));
      expect(srt, contains('Hello'));

      final vtt = project.buildSubtitleFile(ExportMethod.vtt);
      expect(vtt, startsWith('WEBVTT'));
      expect(vtt, contains('00:00:00.000 --> 00:00:04.000'));
    });
  });

  group('Widget Smoke Tests', () {
    testWidgets('LoginScreen renders and logs in with valid account', (tester) async {
      var loggedIn = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            onLoggedIn: () => loggedIn = true,
            onSignUp: () {},
          ),
        ),
      );

      expect(find.text('تسجيل الدخول'), findsWidgets);
      await tester.tap(find.text('تعبئة حساب تجريبي'));
      await tester.pump();
      await tester.tap(find.text('تسجيل الدخول').last);
      await tester.pumpAndSettle();
      expect(loggedIn, isTrue);
    });

    testWidgets('SignUpScreen renders form fields', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SignUpScreen(onSignedUp: () {}, onLogin: () {}),
        ),
      );
      expect(find.text('إنشاء حساب جديد'), findsOneWidget);
      expect(find.text('إنشاء الحساب'), findsOneWidget);
    });

    testWidgets('HomeScreen and SettingsScreen render cleanly', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
      expect(find.text('مرحبًا بك مجددًا!'), findsOneWidget);
      expect(find.text('تحليل'), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      expect(find.text('الإعدادات'), findsOneWidget);
      expect(find.text('الخدمات والاتصال'), findsOneWidget);
    });
  });
}
