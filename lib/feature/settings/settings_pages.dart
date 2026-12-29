import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/account_store.dart';
import '../../core/app_prefs.dart';
import '../../core/app_storage.dart';
import '../../core/service_config.dart';
import '../convert/conversions_store.dart';
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../downloads/downloads_store.dart';
import '../home/home_style.dart';
import '../notifications/notifications_screen.dart';
import '../profile/user_profile.dart';
import '../studio/studio_store.dart';
import 'settings_kit.dart';

// ── الخصوصية والأمان ────────────────────────────────────────────────────────

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const PrivacySecurityScreen()),
  );

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _appLock = accountStore.isAppLockEnabled;
  bool _hidePreview = AppPrefs.getBool('privacy_hide_preview', true);
  bool _analytics = AppPrefs.getBool('privacy_analytics', true);

  Future<void> _toggleAppLock(bool enable) async {
    if (!enable) {
      accountStore.disableAppLock();
      setState(() => _appLock = false);
      if (mounted) showAppSnack(context, 'تم إيقاف قفل التطبيق');
      return;
    }

    final pin = await showDialog<String>(
      context: context,
      builder: (_) => const _SetPinDialog(),
    );
    if (pin == null || !mounted) return;
    accountStore.setAppLockPin(pin);
    setState(() => _appLock = true);
    showAppSnack(context, 'تم تفعيل قفل التطبيق برمز الأمان');
  }

  Future<void> _changePassword() async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (done == true && mounted) {
      showAppSnack(context, 'تم تغيير كلمة المرور بنجاح');
    }
  }

  void _legal(String title) => showLegalSheet(context, title);

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'الخصوصية والأمان',
      subtitle: 'تحكم في أمان حسابك وبياناتك',
      children: [
        const SectionLabel('الأمان'),
        SettingsSwitchTile(
          icon: Icons.fingerprint_rounded,
          title: 'قفل التطبيق',
          subtitle: 'طلب رمز القفل عند فتح التطبيق أو العودة إليه',
          value: _appLock,
          onChanged: _toggleAppLock,
        ),
        const SizedBox(height: 8),
        SettingsNavTile(
          icon: Icons.lock_reset_rounded,
          title: 'تغيير كلمة المرور',
          subtitle: 'حدّث كلمة مرور حسابك',
          onTap: _changePassword,
        ),
        const SectionLabel('الخصوصية'),
        SettingsSwitchTile(
          icon: Icons.visibility_off_outlined,
          title: 'إخفاء محتوى الإشعارات',
          subtitle: 'عدم إظهار تفاصيل الملفات في الإشعارات',
          value: _hidePreview,
          onChanged: (v) {
            AppPrefs.setBool('privacy_hide_preview', v);
            setState(() => _hidePreview = v);
          },
        ),
        const SizedBox(height: 8),
        SettingsSwitchTile(
          icon: Icons.insights_rounded,
          title: 'مشاركة بيانات الاستخدام',
          subtitle: 'ساعدنا على تحسين التطبيق بشكل مجهول',
          value: _analytics,
          onChanged: (v) {
            AppPrefs.setBool('privacy_analytics', v);
            setState(() => _analytics = v);
          },
        ),
        const SectionLabel('القانونية'),
        SettingsNavTile(
          icon: Icons.privacy_tip_outlined,
          title: 'سياسة الخصوصية',
          onTap: () => _legal('سياسة الخصوصية'),
        ),
        const SizedBox(height: 8),
        SettingsNavTile(
          icon: Icons.description_outlined,
          title: 'شروط الاستخدام',
          onTap: () => _legal('شروط الاستخدام'),
        ),
      ],
    );
  }
}

class _SetPinDialog extends StatefulWidget {
  const _SetPinDialog();

  @override
  State<_SetPinDialog> createState() => _SetPinDialogState();
}

class _SetPinDialogState extends State<_SetPinDialog> {
  final _form = GlobalKey<FormState>();
  final _pin = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('تعيين رمز القفل', style: Hm.ar(18, weight: FontWeight.w700, color: p.text)),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _pin,
                obscureText: true,
                keyboardType: TextInputType.number,
                validator: (v) => (v ?? '').trim().length < 4 ? 'أدخل 4 أرقام على الأقل' : null,
                style: Hm.latin(15, color: p.text),
                decoration: appFieldDecoration(p, 'رمز القفل الجديد (4+ أرقام)'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _confirm,
                obscureText: true,
                keyboardType: TextInputType.number,
                validator: (v) => v != _pin.text ? 'الرمزان غير متطابقين' : null,
                style: Hm.latin(15, color: p.text),
                decoration: appFieldDecoration(p, 'تأكيد رمز القفل'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('إلغاء', style: Hm.ar(15, color: p.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              if (_form.currentState!.validate()) {
                Navigator.of(context).pop(_pin.text.trim());
              }
            },
            child: Text('حفظ', style: Hm.ar(15, weight: FontWeight.w700, color: p.accent)),
          ),
        ],
      ),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    final err = await accountStore.changePassword(
      currentPassword: _current.text,
      newPassword: _next.text,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    Widget field(
      TextEditingController c,
      String hint,
      FormFieldValidator<String> v,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: c,
        obscureText: true,
        validator: v,
        style: Hm.ar(15, color: p.text),
        cursorColor: p.accent,
        decoration: appFieldDecoration(p, hint),
      ),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'تغيير كلمة المرور',
          style: Hm.ar(18, weight: FontWeight.w700, color: p.text),
        ),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              field(
                _current,
                'كلمة المرور الحالية',
                (v) => (v ?? '').isEmpty ? 'أدخل كلمة المرور الحالية' : null,
              ),
              field(
                _next,
                'كلمة المرور الجديدة',
                (v) => (v ?? '').length < 8 ? '8 أحرف على الأقل' : null,
              ),
              field(
                _confirm,
                'تأكيد كلمة المرور',
                (v) => v != _next.text ? 'كلمتا المرور غير متطابقتين' : null,
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: Hm.ar(13, color: const Color(0xFFE5303F)),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('إلغاء', style: Hm.ar(15, color: p.textSecondary)),
          ),
          TextButton(
            onPressed: _save,
            child: Text(
              'حفظ',
              style: Hm.ar(15, weight: FontWeight.w700, color: p.accent),
            ),
          ),
        ],
      ),
    );
  }
}

// ── إعدادات الخادم والذكاء الاصطناعي والتنزيل ────────────────────────────────

class ServiceSettingsScreen extends StatefulWidget {
  const ServiceSettingsScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const ServiceSettingsScreen()),
  );

  @override
  State<ServiceSettingsScreen> createState() => _ServiceSettingsScreenState();
}

class _ServiceSettingsScreenState extends State<ServiceSettingsScreen> {
  late final _aiKey = TextEditingController(text: serviceConfig.aiApiKey);
  late final _aiBase = TextEditingController(text: serviceConfig.aiBaseUrl);
  late final _mediaBackend = TextEditingController(text: serviceConfig.mediaBackendUrl);
  late bool _wifiOnly = serviceConfig.wifiOnly;
  late String _defaultQuality = serviceConfig.defaultQuality;

  @override
  void dispose() {
    _aiKey.dispose();
    _aiBase.dispose();
    _mediaBackend.dispose();
    super.dispose();
  }

  void _save() {
    serviceConfig.updateAi(apiKey: _aiKey.text, baseUrl: _aiBase.text);
    serviceConfig.updateMediaBackend(_mediaBackend.text);
    serviceConfig.setWifiOnly(_wifiOnly);
    serviceConfig.setDefaultQuality(_defaultQuality);
    showAppSnack(context, 'تم حفظ إعدادات الخدمات والتنزيل');
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return SettingsPage(
      title: 'الخدمات والاتصال',
      subtitle: 'إعدادات التنزيل والذكاء الاصطناعي والخوادم',
      children: [
        const SectionLabel('تفضيلات التنزيل'),
        SettingsSwitchTile(
          icon: Icons.wifi_rounded,
          title: 'التنزيل عبر Wi-Fi فقط',
          subtitle: 'إيقاف التنزيل التلقائي على بيانات الهاتف',
          value: _wifiOnly,
          onChanged: (v) => setState(() => _wifiOnly = v),
        ),
        const SizedBox(height: 8),
        FlowCard(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.high_quality_rounded, color: p.accent, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'الجودة الافتراضية',
                  style: Hm.ar(16, weight: FontWeight.w700, color: p.text),
                ),
              ),
              DropdownButton<String>(
                value: _defaultQuality,
                underline: const SizedBox.shrink(),
                dropdownColor: p.card,
                items: const ['1080p', '720p', '480p', '360p']
                    .map((q) => DropdownMenuItem(value: q, child: Text(q)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _defaultQuality = v);
                },
              ),
            ],
          ),
        ),
        const SectionLabel('الذكاء الاصطناعي (Whisper / GPT)'),
        FlowCard(
          radius: 18,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _aiKey,
                obscureText: true,
                textDirection: TextDirection.ltr,
                style: Hm.latin(14, color: p.text),
                decoration: appFieldDecoration(p, 'OpenAI API Key (اختياري)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _aiBase,
                textDirection: TextDirection.ltr,
                style: Hm.latin(14, color: p.text),
                decoration: appFieldDecoration(p, 'AI Base URL'),
              ),
              const SizedBox(height: 8),
              Text(
                'عند إضافة مفتاح API سيستخدم الاستوديو التفريغ والترجمة الحقيقية عبر الشبكة، وإلا يعمل بالمعالجة المحلية.',
                style: Hm.ar(12.5, color: p.textSecondary, height: 1.5),
              ),
            ],
          ),
        ),
        const SectionLabel('خادم استخراج الوسائط (اختياري)'),
        FlowCard(
          radius: 18,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _mediaBackend,
                textDirection: TextDirection.ltr,
                style: Hm.latin(14, color: p.text),
                decoration: appFieldDecoration(p, 'https://api.yourdomain.com'),
              ),
              const SizedBox(height: 8),
              Text(
                'يمكنك ربط خادم yt-dlp / FFmpeg خاص لدعم الروابط غير المباشرة، بينما تعمل روابط الوسائط المباشرة (MP4/MP3) بدون خادم.',
                style: Hm.ar(12.5, color: p.textSecondary, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FlowPrimaryButton(
          label: 'حفظ الإعدادات',
          icon: Icons.save_outlined,
          onPressed: _save,
        ),
      ],
    );
  }
}

// ── اللغة والمنطقة ──────────────────────────────────────────────────────────

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const LanguageScreen()));

  @override
  Widget build(BuildContext context) {
    return const SettingsPage(
      title: 'اللغة والمنطقة',
      subtitle: 'لغة واجهة التطبيق والتنسيق الإقليمي',
      children: [
        _LanguageTile(name: 'العربية', native: 'اللغة الأساسية للتطبيق (RTL)', selected: true),
        SizedBox(height: 8),
        _LanguageTile(
          name: 'English',
          native: 'دعم الترجمة والتصدير متاح في الاستوديو',
          selected: false,
          soon: true,
        ),
        SizedBox(height: 14),
        FlowInfoPill(text: 'واجهة التطبيق مصممة بالكامل باللغة العربية', height: 48, radius: 14),
      ],
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.name,
    required this.native,
    required this.selected,
    this.soon = false,
  });

  final String name;
  final String native;
  final bool selected;
  final bool soon;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Opacity(
      opacity: soon ? 0.68 : 1,
      child: FlowCard(
        radius: 18,
        onTap: soon
            ? () => showAppSnack(context, 'واجهة التطبيق عربية؛ يمكنك الترجمة للإنجليزية من الاستوديو')
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(Icons.language_rounded, color: p.accent, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Hm.ar(
                      16.5,
                      weight: FontWeight.w700,
                      color: p.text,
                      height: 1.35,
                    ),
                  ),
                  Text(
                    native,
                    style: Hm.ar(12.5, color: p.textSecondary, height: 1.4),
                  ),
                ],
              ),
            ),
            if (soon)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: p.isDark
                      ? const Color(0xFF1E2B45)
                      : const Color(0xFFE8F0FB),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('للاستوديو', style: Hm.ar(12, color: p.textSecondary)),
              )
            else if (selected)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF3B8DF8),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── إدارة الحساب ────────────────────────────────────────────────────────────

class AccountManagementScreen extends StatelessWidget {
  const AccountManagementScreen({super.key, this.profile});

  final UserProfile? profile;

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const AccountManagementScreen()),
  );

  Future<void> _pause(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'إيقاف الحساب مؤقتًا؟',
      body: 'سيتم تسجيل خروجك ويمكنك إعادة تفعيل حسابك في أي وقت بتسجيل الدخول مرة أخرى.',
      action: 'إيقاف',
    );
    if (!ok || !context.mounted) return;
    accountStore.pauseCurrentAccount();
    showAppSnack(context, 'تم إيقاف الحساب مؤقتًا');
    context.go('/login');
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (ok != true || !context.mounted) return;
    await accountStore.deleteCurrentAccount();
    await downloadsStore.clearAll();
    await conversionsStore.clearAll();
    await studioStore.clearAll();
    notificationsStore.clear();
    await AppStorage.clearCache();
    if (!context.mounted) return;
    showAppSnack(context, 'تم حذف الحساب وبياناته نهائيًا');
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final activeProfile = profile ?? accountStore.profile;

    return SettingsPage(
      title: 'إدارة الحساب',
      subtitle: 'تحكم في حسابك وبياناتك',
      children: [
        FlowCard(
          radius: 18,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.isDark
                      ? const Color(0xFF1E3660)
                      : const Color(0xFFD9E8FE),
                ),
                child: Icon(Icons.person_rounded, color: p.accent, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeProfile.name,
                      style: Hm.ar(
                        17.5,
                        weight: FontWeight.w700,
                        color: p.text,
                        height: 1.3,
                      ),
                    ),
                    Text(
                      activeProfile.email,
                      style: Hm.latin(
                        13.5,
                        color: p.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SectionLabel('إجراءات الحساب'),
        SettingsNavTile(
          icon: Icons.pause_circle_outline_rounded,
          title: 'إيقاف الحساب مؤقتًا',
          subtitle: 'يمكنك العودة في أي وقت',
          onTap: () => _pause(context),
        ),
        const SizedBox(height: 8),
        SettingsNavTile(
          icon: Icons.delete_forever_rounded,
          title: 'حذف الحساب نهائيًا',
          subtitle: 'سيتم حذف كل بياناتك ولا يمكن التراجع',
          danger: true,
          onTap: () => _delete(context),
        ),
      ],
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  static const _word = 'حذف';
  final _controller = TextEditingController();
  bool _match = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'حذف الحساب نهائيًا؟',
          style: Hm.ar(18, weight: FontWeight.w700, color: p.text),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'سيتم حذف حسابك وكل بياناتك ولا يمكن استرجاعها. اكتب "$_word" للتأكيد.',
              style: Hm.ar(14.5, color: p.textSecondary, height: 1.6),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              onChanged: (v) => setState(() => _match = v.trim() == _word),
              style: Hm.ar(15, color: p.text),
              cursorColor: p.accent,
              decoration: appFieldDecoration(p, _word),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('إلغاء', style: Hm.ar(15, color: p.textSecondary)),
          ),
          TextButton(
            onPressed: _match ? () => Navigator.of(context).pop(true) : null,
            child: Text(
              'حذف الحساب',
              style: Hm.ar(
                15,
                weight: FontWeight.w700,
                color: _match ? const Color(0xFFE5303F) : p.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
