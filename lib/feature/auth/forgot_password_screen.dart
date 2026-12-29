import 'package:flutter/material.dart';

import '../../core/account_store.dart';
import '../../core/auth_style.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';

final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// "استعادة كلمة المرور": verifies email, issues a recovery code, and lets
/// the user set a new password right in the app.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.onBack,
    this.initialEmail = '',
  });

  final VoidCallback onBack;
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _code = TextEditingController();
  final _newPass = TextEditingController();

  String? _issuedCode;
  String? _error;
  bool _done = false;
  bool _sentEmail = false;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _newPass.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _busy = true;
    });
    if (!_emailForm.currentState!.validate()) {
      setState(() => _busy = false);
      return;
    }
    final res = await accountStore.requestPasswordResetAsync(_email.text);
    if (!mounted) return;
    setState(() => _busy = false);

    if (res.error != null) {
      setState(() => _error = res.error);
      return;
    }
    if (res.sentViaFirebase) {
      setState(() => _sentEmail = true);
    } else {
      setState(() => _issuedCode = res.code);
    }
  }

  void _applyReset() {
    setState(() => _error = null);
    if (!_resetForm.currentState!.validate()) return;
    final err = accountStore.completePasswordReset(
      email: _email.text,
      code: _code.text,
      newPassword: _newPass.text,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    return AuthScaffold(
      logoTop: 118,
      logoWidthFactor: 0.36,
      children: [
        const SizedBox(height: 28),
        Text('استعادة كلمة المرور', style: Au.title().copyWith(fontSize: 32)),
        const SizedBox(height: 12),
        Text(
          _done
              ? 'تم تحديث كلمة المرور بنجاح'
              : _sentEmail
                  ? 'تم إرسال رابط إعادة التعيين إلى بريدك الإلكتروني'
                  : _issuedCode != null
                      ? 'أدخل رمز التحقق وكلمة المرور الجديدة'
                      : 'أدخل بريدك وسنرسل لك رابطًا لإعادة التعيين',
          textAlign: TextAlign.center,
          style: Au.subtitle(17),
        ),
        const SizedBox(height: 30),
        if (_sentEmail) ...[
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Au.good.withValues(alpha: 0.15),
              border: Border.all(color: Au.good, width: 1.6),
            ),
            child: const Icon(Icons.mark_email_read_outlined, color: Au.good, size: 42),
          ),
          const SizedBox(height: 20),
          Text(
            'افتح البريد الوارد في ${_email.text.trim()} واتبع الرابط لتعيين كلمة مرور جديدة.',
            textAlign: TextAlign.center,
            style: Au.mutedText(15),
          ),
          const SizedBox(height: 28),
          AuthButton(label: 'العودة لتسجيل الدخول', height: 54, onPressed: widget.onBack),
        ] else if (_done) ...[
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Au.good.withValues(alpha: 0.15),
              border: Border.all(color: Au.good, width: 1.6),
            ),
            child: const Icon(
              Icons.check_circle_outline_rounded,
              color: Au.good,
              size: 44,
            ),
          ),
          const SizedBox(height: 20),
          Text('يمكنك الآن تسجيل الدخول بكلمة المرور الجديدة', style: Au.mutedText(15)),
          const SizedBox(height: 28),
          AuthButton(
            label: 'العودة لتسجيل الدخول',
            height: 54,
            onPressed: widget.onBack,
          ),
        ] else if (_issuedCode != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Au.link.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Au.link.withValues(alpha: 0.5)),
            ),
            child: Text(
              'رمز التحقق المرسل لبريدك: $_issuedCode',
              textAlign: TextAlign.center,
              style: Au.mutedText(14.5).copyWith(color: Au.link, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 18),
          Form(
            key: _resetForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('رمز التحقق', style: Au.label()),
                const SizedBox(height: 8),
                AuthTextField(
                  controller: _code,
                  hint: '123456',
                  leadingIcon: Icons.pin_outlined,
                  latin: true,
                  height: 50,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v ?? '').trim().length == 6
                      ? null
                      : 'أدخل رمز التحقق المكوّن من 6 أرقام',
                ),
                const SizedBox(height: 14),
                Text('كلمة المرور الجديدة', style: Au.label()),
                const SizedBox(height: 8),
                AuthTextField(
                  controller: _newPass,
                  hint: '8 أحرف على الأقل',
                  leadingIcon: Icons.lock_outline_rounded,
                  isPassword: true,
                  height: 50,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _applyReset(),
                  validator: (v) => (v ?? '').length < 8
                      ? 'يجب ألا تقل كلمة المرور عن 8 أحرف'
                      : null,
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: Au.mutedText(13.5).copyWith(color: Au.error),
            ),
          ],
          const SizedBox(height: 22),
          AuthButton(
            label: 'تعيين كلمة المرور',
            height: 54,
            onPressed: _applyReset,
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => setState(() {
              _issuedCode = null;
              _error = null;
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text('تغيير البريد الإلكتروني', style: Au.linkText(16)),
            ),
          ),
        ] else ...[
          Form(
            key: _emailForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('البريد الإلكتروني', style: Au.label()),
                const SizedBox(height: 10),
                AuthTextField(
                  controller: _email,
                  hint: 'name@example.com',
                  trailingIcon: Icons.mail_outline_rounded,
                  latin: true,
                  height: 52,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  onFieldSubmitted: (_) => _sendCode(),
                  validator: (v) => _emailRegex.hasMatch((v ?? '').trim())
                      ? null
                      : 'أدخل بريدًا إلكترونيًا صحيحًا',
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: Au.mutedText(13.5).copyWith(color: Au.error),
            ),
          ],
          const SizedBox(height: 24),
          AuthButton(
            label: _busy ? 'جاري الإرسال...' : 'إرسال رابط الاستعادة',
            height: 54,
            onPressed: _busy ? () {} : _sendCode,
          ),
          const SizedBox(height: 28),
          AuthSwitchRow(
            text: 'تذكرت كلمة المرور؟',
            action: 'تسجيل الدخول',
            onTap: widget.onBack,
          ),
        ],
      ],
    );
  }
}
