import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../feature/profile/user_profile.dart';
import 'app_prefs.dart';

class SubscriptionInfo {
  const SubscriptionInfo({
    required this.planId,
    required this.planName,
    required this.isYearly,
    required this.active,
    required this.autoRenew,
    required this.paymentMethod,
    required this.renewalDate,
    required this.features,
  });

  final String planId; // 'free', 'basic', 'premium', 'pro'
  final String planName;
  final bool isYearly;
  final bool active;
  final bool autoRenew;
  final String paymentMethod;
  final DateTime renewalDate;
  final List<String> features;

  bool get isPremium => active && planId != 'free';

  Map<String, dynamic> toJson() => {
        'planId': planId,
        'planName': planName,
        'isYearly': isYearly,
        'active': active,
        'autoRenew': autoRenew,
        'paymentMethod': paymentMethod,
        'renewalDate': renewalDate.toIso8601String(),
        'features': features,
      };

  factory SubscriptionInfo.fromJson(Map<String, dynamic> j) => SubscriptionInfo(
        planId: j['planId'] as String? ?? 'free',
        planName: j['planName'] as String? ?? 'الباقة المجانية',
        isYearly: j['isYearly'] as bool? ?? false,
        active: j['active'] as bool? ?? false,
        autoRenew: j['autoRenew'] as bool? ?? false,
        paymentMethod: j['paymentMethod'] as String? ?? 'بطاقة بنكية',
        renewalDate: DateTime.tryParse(j['renewalDate'] as String? ?? '') ??
            DateTime.now().add(const Duration(days: 30)),
        features: (j['features'] as List<dynamic>?)?.cast<String>() ??
            const ['تحميل الوسائط القياسي', 'تحويل محدود للملفات', '50 رصيد ذكاء اصطناعي'],
      );

  static SubscriptionInfo free() => SubscriptionInfo(
        planId: 'free',
        planName: 'الباقة المجانية',
        isYearly: false,
        active: false,
        autoRenew: false,
        paymentMethod: 'بطاقة بنكية',
        renewalDate: DateTime.now().add(const Duration(days: 30)),
        features: const ['تحميل الوسائط القياسي', 'تحويل محدود للملفات', '50 رصيد ذكاء اصطناعي'],
      );
}

class _StoredUser {
  _StoredUser({
    this.uid,
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
    required this.subscription,
    required this.credits,
    this.usedCredits = 0,
    this.paused = false,
    this.lastDailyRewardIso,
  });

  String? uid;
  String name;
  final String email;
  final String salt;
  String passwordHash;
  SubscriptionInfo subscription;
  int credits;
  int usedCredits;
  bool paused;
  String? lastDailyRewardIso;

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'email': email,
        'salt': salt,
        'passwordHash': passwordHash,
        'subscription': subscription.toJson(),
        'credits': credits,
        'usedCredits': usedCredits,
        'paused': paused,
        'lastDailyRewardIso': lastDailyRewardIso,
      };

  Map<String, dynamic> toFirestore() => {
        'uid': uid,
        'name': name,
        'email': email,
        'subscription': subscription.toJson(),
        'credits': credits,
        'usedCredits': usedCredits,
        'paused': paused,
        'lastDailyRewardIso': lastDailyRewardIso,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory _StoredUser.fromJson(Map<String, dynamic> j) => _StoredUser(
        uid: j['uid'] as String?,
        name: j['name'] as String? ?? 'مستخدم Mavora',
        email: j['email'] as String? ?? '',
        salt: j['salt'] as String? ?? '',
        passwordHash: j['passwordHash'] as String? ?? '',
        subscription: j['subscription'] is Map<String, dynamic>
            ? SubscriptionInfo.fromJson(j['subscription'] as Map<String, dynamic>)
            : SubscriptionInfo.free(),
        credits: (j['credits'] as num?)?.toInt() ?? 50,
        usedCredits: (j['usedCredits'] as num?)?.toInt() ?? 0,
        paused: j['paused'] as bool? ?? false,
        lastDailyRewardIso: j['lastDailyRewardIso'] as String?,
      );
}

/// Manages authentication, user profile, subscription, AI credits, and app lock.
///
/// Runs against Firebase Auth + Cloud Firestore when initialized, with local
/// cache & test fallback when running on unsupported hosts or unit tests.
class AccountStore extends ChangeNotifier {
  static const _kUsers = 'auth_users_v1';
  static const _kSessionEmail = 'auth_session_email_v1';
  static const _kPinHash = 'security_pin_hash_v1';
  static const _kPinSalt = 'security_pin_salt_v1';

  final Map<String, _StoredUser> _users = {};
  String? _currentEmail;
  String? _pendingResetCode;
  String? _pendingResetEmail;
  bool _unlocked = true;
  bool _firebaseEnabled = false;

  bool get isFirebaseActive => _firebaseEnabled;
  String? get currentUid =>
      _firebaseEnabled ? FirebaseAuth.instance.currentUser?.uid : _current?.uid;

  bool get isLoggedIn {
    if (_firebaseEnabled && FirebaseAuth.instance.currentUser != null) {
      return true;
    }
    return _currentEmail != null && _users.containsKey(_currentEmail);
  }

  bool get isAppLockEnabled =>
      AppPrefs.getBool('privacy_app_lock', false) &&
      (AppPrefs.getString(_kPinHash)?.isNotEmpty ?? false);
  bool get isUnlocked => !isAppLockEnabled || _unlocked;

  _StoredUser? get _current => _currentEmail == null ? null : _users[_currentEmail];

  UserProfile get profile {
    final u = _current;
    if (u == null) {
      if (_firebaseEnabled && FirebaseAuth.instance.currentUser != null) {
        final fb = FirebaseAuth.instance.currentUser!;
        return UserProfile(
          name: fb.displayName ?? 'مستخدم Mavora',
          email: fb.email ?? '',
          isPremium: false,
        );
      }
      return demoProfile;
    }
    return UserProfile(
      name: u.name,
      email: u.email,
      isPremium: u.subscription.isPremium,
    );
  }

  SubscriptionInfo get subscription => _current?.subscription ?? SubscriptionInfo.free();

  int get credits => _current?.credits ?? 250;
  int get usedCredits => _current?.usedCredits ?? 0;

  String get consumptionLabel {
    final used = usedCredits;
    if (used < 40) return 'منخفض';
    if (used < 150) return 'متوسط';
    return 'مرتفع';
  }

  bool get canClaimDailyReward {
    final u = _current;
    if (u == null) return false;
    final last = DateTime.tryParse(u.lastDailyRewardIso ?? '');
    if (last == null) return true;
    return DateTime.now().difference(last).inHours >= 24;
  }

  Duration get timeUntilNextReward {
    final u = _current;
    final last = DateTime.tryParse(u?.lastDailyRewardIso ?? '');
    if (last == null) return Duration.zero;
    final next = last.add(const Duration(hours: 24));
    final diff = next.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  Future<void> load({bool enableFirebase = false}) async {
    _firebaseEnabled = enableFirebase;
    _users.clear();
    final raw = AppPrefs.getString(_kUsers);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            final u = _StoredUser.fromJson(item);
            if (u.email.isNotEmpty) {
              _users[u.email.toLowerCase()] = u;
            }
          }
        }
      } catch (_) {}
    }

    if (_users.isEmpty && !_firebaseEnabled) {
      final salt = _randomSalt();
      _users['ahmed@example.com'] = _StoredUser(
        name: 'أحمد محمد',
        email: 'ahmed@example.com',
        salt: salt,
        passwordHash: _hash('Mavora@123', salt),
        subscription: SubscriptionInfo(
          planId: 'premium',
          planName: 'الباقة المميزة',
          isYearly: true,
          active: true,
          autoRenew: true,
          paymentMethod: 'VISA •••• 4242',
          renewalDate: DateTime(2027, 1, 25),
          features: const [
            'تحويل حتى 50 ملف',
            'دقة عالية (Full HD)',
            'دعم أولوية',
            'AI Subtitle Studio',
          ],
        ),
        credits: 250,
        usedCredits: 45,
      );
      _persistUsers();
    }

    if (_firebaseEnabled) {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null && fbUser.email != null) {
        final key = fbUser.email!.toLowerCase();
        _currentEmail = key;
        await _syncFromFirestore(fbUser);
      } else {
        _currentEmail = null;
      }
    } else {
      final savedEmail = AppPrefs.getString(_kSessionEmail)?.toLowerCase();
      if (savedEmail != null && _users.containsKey(savedEmail)) {
        _currentEmail = savedEmail;
      } else {
        _currentEmail = null;
      }
    }
    _unlocked = !isAppLockEnabled;
    notifyListeners();
  }

  Future<void> _syncFromFirestore(User fbUser) async {
    final key = (fbUser.email ?? '').toLowerCase();
    if (key.isEmpty) return;

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(fbUser.uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        final stored = _StoredUser.fromJson({
          ...data,
          'uid': fbUser.uid,
          'email': fbUser.email ?? key,
          'name': data['name'] ?? fbUser.displayName ?? 'مستخدم Mavora',
          'salt': _users[key]?.salt ?? '',
          'passwordHash': _users[key]?.passwordHash ?? '',
        });
        _users[key] = stored;
      } else {
        final fresh = _StoredUser(
          uid: fbUser.uid,
          name: fbUser.displayName ?? 'مستخدم Mavora',
          email: fbUser.email ?? key,
          salt: '',
          passwordHash: '',
          subscription: SubscriptionInfo.free(),
          credits: 50,
        );
        _users[key] = fresh;
        await FirebaseFirestore.instance
            .collection('users')
            .doc(fbUser.uid)
            .set(fresh.toFirestore(), SetOptions(merge: true));
      }
      _persistUsers();
    } catch (_) {
      // Keep cached user if offline.
      _users.putIfAbsent(
        key,
        () => _StoredUser(
          uid: fbUser.uid,
          name: fbUser.displayName ?? 'مستخدم Mavora',
          email: fbUser.email ?? key,
          salt: '',
          passwordHash: '',
          subscription: SubscriptionInfo.free(),
          credits: 50,
        ),
      );
    }
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final key = cleanEmail.toLowerCase();

    if (_firebaseEnabled) {
      try {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        final fbUser = cred.user;
        if (fbUser != null) {
          await fbUser.updateDisplayName(name.trim());
          final stored = _StoredUser(
            uid: fbUser.uid,
            name: name.trim(),
            email: cleanEmail,
            salt: '',
            passwordHash: '',
            subscription: SubscriptionInfo.free(),
            credits: 50,
          );
          _users[key] = stored;
          _currentEmail = key;
          _unlocked = true;
          AppPrefs.onboardingSeen = true;
          AppPrefs.setString(_kSessionEmail, key);
          _persistUsers();
          unawaited(
            FirebaseFirestore.instance
                .collection('users')
                .doc(fbUser.uid)
                .set(stored.toFirestore(), SetOptions(merge: true)),
          );
          notifyListeners();
          return null;
        }
      } on FirebaseAuthException catch (e) {
        return _mapFirebaseAuthError(e);
      } catch (_) {
        return 'تعذّر إنشاء الحساب، تأكد من اتصال الإنترنت';
      }
    }

    if (_users.containsKey(key)) {
      return 'هذا البريد الإلكتروني مسجل بالفعل';
    }
    final salt = _randomSalt();
    final user = _StoredUser(
      name: name.trim(),
      email: cleanEmail,
      salt: salt,
      passwordHash: _hash(password, salt),
      subscription: SubscriptionInfo.free(),
      credits: 50,
    );
    _users[key] = user;
    _currentEmail = key;
    _unlocked = true;
    AppPrefs.onboardingSeen = true;
    AppPrefs.setString(_kSessionEmail, key);
    _persistUsers();
    notifyListeners();
    return null;
  }

  Future<String?> login({required String email, required String password}) async {
    final cleanEmail = email.trim();
    final key = cleanEmail.toLowerCase();

    if (_firebaseEnabled) {
      try {
        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        final fbUser = cred.user;
        if (fbUser != null) {
          _currentEmail = key;
          await _syncFromFirestore(fbUser);
          final cur = _current;
          if (cur != null && cur.paused) {
            cur.paused = false;
            _pushProfileToFirestore();
          }
          _unlocked = true;
          AppPrefs.onboardingSeen = true;
          AppPrefs.setString(_kSessionEmail, key);
          _persistUsers();
          notifyListeners();
          return null;
        }
      } on FirebaseAuthException catch (e) {
        return _mapFirebaseAuthError(e);
      } catch (_) {
        return 'تعذّر تسجيل الدخول، تأكد من اتصال الإنترنت';
      }
    }

    final user = _users[key];
    if (user == null || user.passwordHash != _hash(password, user.salt)) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
    }
    user.paused = false;
    _currentEmail = key;
    _unlocked = true;
    AppPrefs.onboardingSeen = true;
    AppPrefs.setString(_kSessionEmail, key);
    _persistUsers();
    notifyListeners();
    return null;
  }

  void logout() {
    _currentEmail = null;
    AppPrefs.remove(_kSessionEmail);
    if (_firebaseEnabled) {
      unawaited(FirebaseAuth.instance.signOut());
    }
    notifyListeners();
  }

  /// For Firebase mode: sends an official password-reset email and returns
  /// `(sentViaFirebase: true, code: null, error: null)` or an error string.
  /// For local test mode: generates a 6-digit recovery code.
  Future<({bool sentViaFirebase, String? code, String? error})> requestPasswordResetAsync(
    String email,
  ) async {
    final clean = email.trim();
    if (_firebaseEnabled) {
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: clean);
        return (sentViaFirebase: true, code: null, error: null);
      } on FirebaseAuthException catch (e) {
        return (sentViaFirebase: false, code: null, error: _mapFirebaseAuthError(e));
      } catch (_) {
        return (
          sentViaFirebase: false,
          code: null,
          error: 'تعذّر إرسال رابط الاستعادة، حاول مرة أخرى',
        );
      }
    }
    final code = requestPasswordReset(clean);
    if (code == null) {
      return (
        sentViaFirebase: false,
        code: null,
        error: 'لا يوجد حساب مسجل بهذا البريد الإلكتروني',
      );
    }
    return (sentViaFirebase: false, code: code, error: null);
  }

  /// Local synchronous reset code generator (used in local/test mode).
  String? requestPasswordReset(String email) {
    final key = email.trim().toLowerCase();
    if (!_users.containsKey(key)) return null;
    final code = (100000 + Random.secure().nextInt(900000)).toString();
    _pendingResetCode = code;
    _pendingResetEmail = key;
    return code;
  }

  String? completePasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) {
    final key = email.trim().toLowerCase();
    if (_pendingResetEmail != key || _pendingResetCode != code.trim()) {
      return 'رمز التحقق غير صحيح';
    }
    final user = _users[key];
    if (user == null) return 'الحساب غير موجود';
    user.passwordHash = _hash(newPassword, user.salt);
    _pendingResetCode = null;
    _pendingResetEmail = null;
    _persistUsers();
    notifyListeners();
    return null;
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_firebaseEnabled) {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser == null || fbUser.email == null) {
        return 'لم يتم تسجيل الدخول';
      }
      try {
        final cred = EmailAuthProvider.credential(
          email: fbUser.email!,
          password: currentPassword,
        );
        await fbUser.reauthenticateWithCredential(cred);
        await fbUser.updatePassword(newPassword);
        return null;
      } on FirebaseAuthException catch (e) {
        return _mapFirebaseAuthError(e);
      } catch (_) {
        return 'تعذّر تحديث كلمة المرور';
      }
    }

    final u = _current;
    if (u == null) return 'لم يتم تسجيل الدخول';
    if (u.passwordHash != _hash(currentPassword, u.salt)) {
      return 'كلمة المرور الحالية غير صحيحة';
    }
    u.passwordHash = _hash(newPassword, u.salt);
    _persistUsers();
    notifyListeners();
    return null;
  }

  void setAppLockPin(String pin) {
    final salt = _randomSalt();
    AppPrefs.setString(_kPinSalt, salt);
    AppPrefs.setString(_kPinHash, _hash(pin, salt));
    AppPrefs.setBool('privacy_app_lock', true);
    _unlocked = true;
    notifyListeners();
  }

  void disableAppLock() {
    AppPrefs.setBool('privacy_app_lock', false);
    AppPrefs.remove(_kPinHash);
    AppPrefs.remove(_kPinSalt);
    _unlocked = true;
    notifyListeners();
  }

  bool unlockWithPin(String pin) {
    final salt = AppPrefs.getString(_kPinSalt) ?? '';
    final expected = AppPrefs.getString(_kPinHash) ?? '';
    if (expected.isEmpty || _hash(pin, salt) == expected) {
      _unlocked = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lockApp() {
    if (isAppLockEnabled) {
      _unlocked = false;
      notifyListeners();
    }
  }

  void activateSubscription({
    required String planId,
    required String planName,
    required bool isYearly,
    required String paymentMethod,
    required List<String> features,
    required int bonusCredits,
  }) {
    final u = _current;
    if (u == null) return;
    u.subscription = SubscriptionInfo(
      planId: planId,
      planName: planName,
      isYearly: isYearly,
      active: true,
      autoRenew: true,
      paymentMethod: paymentMethod,
      renewalDate: DateTime.now().add(Duration(days: isYearly ? 365 : 30)),
      features: features,
    );
    u.credits += bonusCredits;
    _persistUsers();
    _pushProfileToFirestore();
    notifyListeners();
  }

  void updateSubscriptionManagement({
    bool? isYearly,
    bool? autoRenew,
    String? paymentMethod,
  }) {
    final u = _current;
    if (u == null) return;
    final s = u.subscription;
    u.subscription = SubscriptionInfo(
      planId: s.planId,
      planName: s.planName,
      isYearly: isYearly ?? s.isYearly,
      active: s.active,
      autoRenew: autoRenew ?? s.autoRenew,
      paymentMethod: paymentMethod ?? s.paymentMethod,
      renewalDate: s.renewalDate,
      features: s.features,
    );
    _persistUsers();
    _pushProfileToFirestore();
    notifyListeners();
  }

  void cancelSubscription() {
    final u = _current;
    if (u == null) return;
    final s = u.subscription;
    u.subscription = SubscriptionInfo(
      planId: s.planId,
      planName: s.planName,
      isYearly: s.isYearly,
      active: false,
      autoRenew: false,
      paymentMethod: s.paymentMethod,
      renewalDate: s.renewalDate,
      features: s.features,
    );
    _persistUsers();
    _pushProfileToFirestore();
    notifyListeners();
  }

  bool consumeCredits(int amount) {
    final u = _current;
    if (u == null) return true;
    if (u.credits < amount) return false;
    u.credits -= amount;
    u.usedCredits += amount;
    _persistUsers();
    _pushProfileToFirestore();
    notifyListeners();
    return true;
  }

  int claimDailyReward({int amount = 15}) {
    final u = _current;
    if (u == null || !canClaimDailyReward) return 0;
    u.credits += amount;
    u.lastDailyRewardIso = DateTime.now().toIso8601String();
    _persistUsers();
    _pushProfileToFirestore();
    notifyListeners();
    return amount;
  }

  void pauseCurrentAccount() {
    final u = _current;
    if (u == null) return;
    u.paused = true;
    _persistUsers();
    _pushProfileToFirestore();
    logout();
  }

  Future<void> deleteCurrentAccount() async {
    final key = _currentEmail;
    final uid = currentUid;
    if (_firebaseEnabled && uid != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).delete();
        await FirebaseAuth.instance.currentUser?.delete();
      } catch (_) {}
    }
    if (key != null) {
      _users.remove(key);
      _persistUsers();
    }
    logout();
  }

  void _pushProfileToFirestore() {
    final u = _current;
    final uid = currentUid;
    if (!_firebaseEnabled || u == null || uid == null) return;
    unawaited(
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set(u.toFirestore(), SetOptions(merge: true))
          .catchError((_) {}),
    );
  }

  void _persistUsers() {
    final list = _users.values.map((u) => u.toJson()).toList();
    AppPrefs.setString(_kUsers, jsonEncode(list));
  }

  static String _mapFirebaseAuthError(FirebaseAuthException e) => switch (e.code) {
        'email-already-in-use' => 'هذا البريد الإلكتروني مسجل بالفعل',
        'invalid-email' => 'البريد الإلكتروني غير صحيح',
        'weak-password' => 'كلمة المرور ضعيفة جدًا',
        'user-not-found' || 'wrong-password' || 'invalid-credential' =>
          'البريد الإلكتروني أو كلمة المرور غير صحيحة',
        'too-many-requests' => 'محاولات كثيرة، حاول لاحقًا',
        'network-request-failed' => 'تأكد من اتصال الإنترنت',
        'requires-recent-login' => 'يرجى إعادة تسجيل الدخول لتنفيذ هذا الإجراء',
        _ => e.message ?? 'حدث خطأ في المصادقة',
      };

  static String _randomSalt() {
    final r = Random.secure();
    final bytes = List<int>.generate(16, (_) => r.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String _hash(String input, String salt) {
    final bytes = utf8.encode('$salt::$input');
    return sha256.convert(bytes).toString();
  }
}

final accountStore = AccountStore();
