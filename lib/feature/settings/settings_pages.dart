import 'package:flutter/material.dart';

import '../../core/app_prefs.dart';
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../home/home_style.dart';
import '../profile/user_profile.dart';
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
  bool _appLock = AppPrefs.getBool('privacy_app_lock', false);
  bool _hidePreview = AppPrefs.getBool('privacy_hide_preview', true);
  bool _analytics = AppPrefs.getBool('privacy_analytics', true);

  Future<void> _changePassword() async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (done == true && mounted) {
      showAppSnack(context, 'تم تغيير كلمة المرور');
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
          subtitle: 'طلب البصمة أو رمز الجهاز عند الفتح',
          value: _appLock,
          onChanged: (v) {
            AppPrefs.setBool('privacy_app_lock', v);
            setState(() => _appLock = v);
          },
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

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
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
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('إلغاء', style: Hm.ar(15, color: p.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              if (_form.currentState!.validate())
                Navigator.of(context).pop(true);
            },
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
      subtitle: 'اختر لغة التطبيق',
      children: [
        _LanguageTile(name: 'العربية', native: 'Arabic', selected: true),
        SizedBox(height: 8),
        _LanguageTile(
          name: 'English',
          native: 'الإنجليزية',
          selected: false,
          soon: true,
        ),
        SizedBox(height: 14),
        FlowInfoPill(text: 'سنضيف لغات أخرى قريبًا', height: 48, radius: 14),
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
      opacity: soon ? 0.6 : 1,
      child: FlowCard(
        radius: 18,
        onTap: soon ? () => showAppSnack(context, 'قريبًا') : null,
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
                child: Text('قريبًا', style: Hm.ar(12, color: p.textSecondary)),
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
  const AccountManagementScreen({super.key, this.profile = demoProfile});

  final UserProfile profile;

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const AccountManagementScreen()),
  );

  Future<void> _pause(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'إيقاف الحساب مؤقتًا؟',
      body: 'يمكنك إعادة تفعيل حسابك في أي وقت بتسجيل الدخول مرة أخرى.',
      action: 'إيقاف',
    );
    if (ok && context.mounted)
      showAppSnack(context, 'سيتم تنفيذ الطلب بعد ربط الحساب');
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (ok == true && context.mounted) {
      showAppSnack(context, 'سيتم تنفيذ الطلب بعد ربط الحساب');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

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
                      profile.name,
                      style: Hm.ar(
                        17.5,
                        weight: FontWeight.w700,
                        color: p.text,
                        height: 1.3,
                      ),
                    ),
                    Text(
                      profile.email,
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
