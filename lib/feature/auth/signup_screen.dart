import 'package:flutter/material.dart';

import '../../core/account_store.dart';
import '../../core/auth_style.dart';
import '../notifications/notifications_screen.dart';
import '../settings/settings_kit.dart' show showLegalSheet;
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/password_strength.dart';

final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    required this.onSignedUp,
    required this.onLogin,
  });

  final VoidCallback onSignedUp;
  final VoidCallback onLogin;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _agree = false;
  bool _termsError = false;
  String? _authError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _authError = null);
    final valid = _formKey.currentState!.validate();
    if (!_agree) setState(() => _termsError = true);
    if (!valid || !_agree) return;

    setState(() => _busy = true);
    final err = await accountStore.signUp(
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      setState(() => _authError = err);
      return;
    }

    notificationsStore.add(
      AppNotification(
        id: 'welcome-${DateTime.now().millisecondsSinceEpoch}',
        title: 'أهلًا بك في Mavora',
        body: 'تم إنشاء حسابك ومنحك 50 رصيد ذكاء اصطناعي مجاني.',
        time: DateTime.now(),
        icon: Icons.celebration_rounded,
        color: const Color(0xFF2F8BFF),
      ),
    );
    widget.onSignedUp();
  }

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    return AuthScaffold(
      logoTop: 108,
      logoWidthFactor: 0.30,
      children: [
        const SizedBox(height: 22),
        Text('إنشاء حساب جديد', style: Au.title()),
        const SizedBox(height: 7),
        Text('انضم إلى مجتمع Mavora', style: Au.subtitle(17)),
        const SizedBox(height: 26),
        Form(
          key: _formKey,
          child: Column(
            children: [
              AuthTextField(
                controller: _name,
                hint: 'الاسم الكامل',
                leadingIcon: Icons.person_outline_rounded,
                height: 48,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'أدخل اسمك الكامل' : null,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _email,
                hint: 'البريد الإلكتروني',
                leadingIcon: Icons.mail_outline_rounded,
                height: 48,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: (v) => _emailRegex.hasMatch((v ?? '').trim())
                    ? null
                    : 'أدخل بريدًا إلكترونيًا صحيحًا',
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _password,
                hint: 'كلمة المرور',
                leadingIcon: Icons.lock_outline_rounded,
                isPassword: true,
                height: 48,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: (v) => (v ?? '').length < 8
                    ? 'يجب ألا تقل كلمة المرور عن 8 أحرف'
                    : null,
              ),
              const SizedBox(height: 13),

              // strength meter (updates while typing)
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _password,
                builder: (_, value, _) =>
                    PasswordStrengthMeter(level: passwordStrength(value.text)),
              ),
              const SizedBox(height: 6),

              // hint
              Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: Au.muted, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '8 أحرف على الأقل، حرف كبير، رقم، رمز خاص',
                      style: Au.mutedText(14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              AuthTextField(
                controller: _confirm,
                hint: 'تأكيد كلمة المرور',
                leadingIcon: Icons.lock_outline_rounded,
                isPassword: true,
                height: 48,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (v) =>
                    v != _password.text ? 'كلمتا المرور غير متطابقتين' : null,
              ),
            ],
          ),
        ),
        if (_authError != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Au.error.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Au.error.withValues(alpha: 0.6)),
            ),
            child: Text(
              _authError!,
              textAlign: TextAlign.center,
              style: Au.mutedText(13.5).copyWith(color: Au.error),
            ),
          ),
        ],
        const SizedBox(height: 18),

        _TermsRow(
          checked: _agree,
          hasError: _termsError,
          onChanged: (v) => setState(() {
            _agree = v;
            if (v) _termsError = false;
          }),
        ),
        const SizedBox(height: 17),

        AuthButton(
          label: _busy ? 'جاري إنشاء الحساب...' : 'إنشاء الحساب',
          height: 50,
          onPressed: _busy ? () {} : _submit,
        ),
        const SizedBox(height: 16),
        AuthSwitchRow(
          text: 'لديك حساب بالفعل؟',
          action: 'تسجيل الدخول',
          onTap: widget.onLogin,
        ),
      ],
    );
  }
}

/// ☐ أوافق على سياسة الخصوصية وشروط الاستخدام
class _TermsRow extends StatelessWidget {
  const _TermsRow({
    required this.checked,
    required this.hasError,
    required this.onChanged,
  });

  final bool checked;
  final bool hasError;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    final white = Au.mutedText(16).copyWith(color: Au.ink);
    final blue = Au.linkText(16, weight: FontWeight.w500);

    return InkWell(
      onTap: () => onChanged(!checked),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: checked ? Au.link : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: hasError ? Au.error : (checked ? Au.link : Au.ink),
                  width: 2,
                ),
              ),
              child: checked
                  ? const Icon(Icons.check_rounded, size: 17, color: Au.navy)
                  : null,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: 'أوافق على ', style: white),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showLegalSheet(context, 'سياسة الخصوصية'),
                        child: Text('سياسة الخصوصية', style: blue),
                      ),
                    ),
                    TextSpan(text: ' و', style: white),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showLegalSheet(context, 'شروط الاستخدام'),
                        child: Text('شروط الاستخدام', style: blue),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
