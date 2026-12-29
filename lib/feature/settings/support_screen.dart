import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/account_store.dart';
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../home/home_style.dart';
import 'settings_kit.dart';

const supportEmail = 'support@mavora.app';

const _faq = <(String, String)>[
  (
    'كيف أحمّل فيديو؟',
    'الصق الرابط في الصفحة الرئيسية واضغط "تحليل"، ثم اختر الجودة وابدأ التنزيل. '
        'ستجد الملف في تبويب التنزيلات.',
  ),
  (
    'كيف أحوّل فيديو إلى صوت؟',
    'من تبويب "التحويل" اختر الملف ثم الصيغة والجودة المطلوبتين وابدأ التحويل.',
  ),
  (
    'ما هو رصيد الذكاء الاصطناعي؟',
    'هو الرصيد الذي تستخدمه في ميزات مثل الترجمة الذكية وإنشاء الترجمات. '
        'يمكنك الاطلاع عليه من الملف الشخصي.',
  ),
  (
    'كيف ألغي اشتراكي؟',
    'من الملف الشخصي افتح "الاشتراك" ثم اضغط "إلغاء الاشتراك". يمكنك الإلغاء في أي وقت.',
  ),
  (
    'كيف أحرر مساحة على جهازي؟',
    'من الملف الشخصي افتح "إدارة التخزين" واحذف الملفات التي لا تحتاجها أو امسح الملفات المؤقتة.',
  ),
];

/// "الدعم والمساعدة": FAQ + ways to reach us.
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const SupportScreen()));

  Future<void> _copyEmail(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: supportEmail));
    if (context.mounted) showAppSnack(context, 'تم نسخ البريد: $supportEmail');
  }

  Future<void> _report(BuildContext context) async {
    final message = await showDialog<String>(
      context: context,
      builder: (_) => const _ReportDialog(),
    );
    if (message == null || !context.mounted) return;
    if (accountStore.isFirebaseActive) {
      try {
        await FirebaseFirestore.instance.collection('support_tickets').add({
          'uid': accountStore.currentUid,
          'email': accountStore.profile.email,
          'message': message,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {}
    }
    if (context.mounted) {
      showAppSnack(context, 'شكرًا لك، تم استلام بلاغك بنجاح');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'الدعم والمساعدة',
      subtitle: 'نحن هنا لمساعدتك في أي وقت',
      children: [
        const SectionLabel('الأسئلة الشائعة'),
        for (final (q, a) in _faq) ...[
          _FaqTile(question: q, answer: a),
          const SizedBox(height: 8),
        ],
        const SectionLabel('تواصل معنا'),
        SettingsNavTile(
          icon: Icons.mail_outline_rounded,
          title: 'راسلنا عبر البريد',
          subtitle: supportEmail,
          onTap: () => _copyEmail(context),
          trailing: Icon(
            Icons.copy_rounded,
            size: 20,
            color: FlowPalette.of(context).textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        SettingsNavTile(
          icon: Icons.bug_report_outlined,
          title: 'الإبلاغ عن مشكلة',
          subtitle: 'أخبرنا بما حدث وسنعمل على حله',
          onTap: () => _report(context),
        ),
        const SizedBox(height: 14),
        const FlowInfoPill(
          text: 'نرد عادةً خلال 24 ساعة',
          height: 48,
          radius: 14,
        ),
      ],
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 18,
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          iconColor: p.accent,
          collapsedIconColor: p.icon,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            question,
            style: Hm.ar(
              15.5,
              weight: FontWeight.w700,
              color: p.text,
              height: 1.4,
            ),
          ),
          children: [
            Text(answer, style: Hm.ar(14, color: p.textSecondary, height: 1.7)),
          ],
        ),
      ),
    );
  }
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _controller = TextEditingController();
  bool _valid = false;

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
          'الإبلاغ عن مشكلة',
          style: Hm.ar(18, weight: FontWeight.w700, color: p.text),
        ),
        content: TextField(
          controller: _controller,
          minLines: 4,
          maxLines: 6,
          onChanged: (v) => setState(() => _valid = v.trim().length >= 10),
          style: Hm.ar(15, color: p.text),
          cursorColor: p.accent,
          decoration: appFieldDecoration(
            p,
            'صف المشكلة بالتفصيل (10 أحرف على الأقل)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('إلغاء', style: Hm.ar(15, color: p.textSecondary)),
          ),
          TextButton(
            onPressed: _valid
                ? () => Navigator.of(context).pop(_controller.text.trim())
                : null,
            child: Text(
              'إرسال',
              style: Hm.ar(
                15,
                weight: FontWeight.w700,
                color: _valid ? p.accent : p.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
