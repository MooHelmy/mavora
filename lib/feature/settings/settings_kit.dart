import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';

/// Shared building blocks of the settings sub-pages
/// (privacy, language, account, support).

void showAppSnack(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(message),
          ),
        ),
      );

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool danger = true,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final p = FlowPalette.of(ctx);
      return Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: p.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            title,
            style: Hm.ar(18, weight: FontWeight.w700, color: p.text),
          ),
          content: Text(
            body,
            style: Hm.ar(15, color: p.textSecondary, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('إلغاء', style: Hm.ar(15, color: p.textSecondary)),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                action,
                style: Hm.ar(
                  15,
                  weight: FontWeight.w700,
                  color: danger ? const Color(0xFFE5303F) : p.accent,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
  return ok == true;
}

/// Bottom sheet for the legal texts (privacy policy, terms of use).
Future<void> showLegalSheet(BuildContext context, String title) {
  final isPrivacy = title.contains('الخصوصية');
  final sections = isPrivacy ? _privacySections : _termsSections;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = FlowPalette.of(ctx);
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.78),
          padding: EdgeInsets.fromLTRB(
            22,
            18,
            22,
            MediaQuery.of(ctx).padding.bottom + 22,
          ),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: p.radioIdle,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Hm.ar(20, weight: FontWeight.w700, color: p.text),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (heading, body) in sections) ...[
                        Text(
                          heading,
                          style: Hm.ar(15.5, weight: FontWeight.w700, color: p.text, height: 1.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          body,
                          style: Hm.ar(14, color: p.textSecondary, height: 1.7),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

const _privacySections = <(String, String)>[
  (
    '1. البيانات التي نجمعها',
    'يحفظ تطبيق Mavora بيانات حسابك الأساسية (الاسم والبريد الإلكتروني وتفضيلات التطبيق) محليًا على جهازك مع تشفير كلمات المرور باستخدام خوارزمية SHA-256.',
  ),
  (
    '2. ملفات الوسائط',
    'تتم معالجة الملفات التي تختارها من جهازك محليًا. وفي حال تفعيلك لخدمات الذكاء الاصطناعي أو خادم الاستخراج في الإعدادات، تُرسل البيانات فقط إلى نقطة النهاية التي تحددها.',
  ),
  (
    '3. الأذونات',
    'نطلب إذن الوصول إلى الكاميرا والصور والملفات فقط عند اختيارك لالتقاط صورة شخصية أو استيراد وسائط للتحويل أو إنشاء الترجمات.',
  ),
  (
    '4. حقوقك والتحكم بالبيانات',
    'يمكنك تعديل بياناتك، مسح الملفات المؤقتة من إدارة التخزين، أو حذف حسابك نهائيًا في أي وقت من صفحة إدارة الحساب.',
  ),
];

const _termsSections = <(String, String)>[
  (
    '1. قبول الشروط',
    'باستخدامك لتطبيق Mavora فإنك توافق على الالتزام بهذه الشروط واستخدام أدوات التحميل والتحويل والترجمة بما يتوافق مع القوانين المعمول بها.',
  ),
  (
    '2. حقوق الملكية الفكرية',
    'أنت مسؤول عن التأكد من امتلاكك لحقوق استخدام أو تنزيل أو تعديل أي محتوى وسائط تقوم بمعالجته عبر التطبيق.',
  ),
  (
    '3. الاشتراكات ورصيد الذكاء الاصطناعي',
    'تمنحك الباقات المدفوعة ميزات موسعة ورصيدًا إضافيًا للذكاء الاصطناعي. يمكنك إدارة التجديد التلقائي أو إلغاء الاشتراك في أي وقت قبل تاريخ التجديد.',
  ),
  (
    '4. تحديثات الخدمة',
    'نعمل باستمرار على تحسين أداء التطبيق واستقراره، وقد نقوم بتحديث الميزات والسياسات مع إشعار المستخدمين بالتغييرات الجوهرية.',
  ),
];

/// Page frame: header (back · logo · bell), title, subtitle, content.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowScaffold(
      trailing: FlowTrailing.bell,
      plainHeader: true,
      headerGap: 20,
      background: ColoredBox(
        color: p.isDark ? const Color(0xFF0F1A2A) : const Color(0xFFF7F9FE),
      ),
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: Hm.ar(26, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Hm.ar(15, color: p.textSecondary, height: 1.5),
        ),
        const SizedBox(height: 20),
        ...children,
      ],
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Text(
        text,
        style: Hm.ar(16, weight: FontWeight.w700, color: p.text),
      ),
    );
  }
}

class SettingsNavTile extends StatelessWidget {
  const SettingsNavTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.danger = false,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool danger;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final red = p.isDark ? const Color(0xFFFF7A84) : const Color(0xFFE5303F);
    final color = danger ? red : p.accent;

    return FlowCard(
      radius: 18,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Hm.ar(
                    16.5,
                    weight: FontWeight.w700,
                    color: danger ? red : p.text,
                    height: 1.35,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: Hm.ar(12.5, color: p.textSecondary, height: 1.4),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
          Icon(Icons.chevron_right_rounded, color: p.icon, size: 28),
        ],
      ),
    );
  }
}

class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 18,
      onTap: () => onChanged(!value),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: p.accent, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Hm.ar(
                    16.5,
                    weight: FontWeight.w700,
                    color: p.text,
                    height: 1.35,
                  ),
                ),
                Text(
                  subtitle,
                  style: Hm.ar(12.5, color: p.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: const Color(0xFF2F7BFF),
            thumbColor: const WidgetStatePropertyAll(Colors.white),
            inactiveTrackColor: p.radioIdle.withValues(alpha: 0.5),
            trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

/// Outlined text field that follows the app palette (for dialogs / forms).
InputDecoration appFieldDecoration(FlowPalette p, String hint) {
  OutlineInputBorder border(Color c, [double w = 1.2]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c, width: w),
  );
  return InputDecoration(
    isDense: true,
    hintText: hint,
    hintStyle: Hm.ar(15, color: p.textSecondary),
    filled: true,
    fillColor: p.isDark ? const Color(0xFF111B2E) : const Color(0xFFF0F5FC),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: border(p.cardBorder),
    enabledBorder: border(p.cardBorder),
    focusedBorder: border(p.accent, 1.6),
    errorBorder: border(const Color(0xFFE5303F)),
    focusedErrorBorder: border(const Color(0xFFE5303F), 1.6),
    errorStyle: Hm.ar(12, color: const Color(0xFFE5303F), height: 1.2),
  );
}
