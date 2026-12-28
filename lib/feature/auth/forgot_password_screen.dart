import 'package:flutter/material.dart';

import '../../core/auth_style.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';

final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// "استعادة كلمة المرور": asks for the e-mail, then confirms that the reset
/// link was sent.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.onBack,
    this.initialEmail = '',
  });

  /// Back to the login screen.
  final VoidCallback onBack;
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sent = true);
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
          _sent
              ? 'تحقق من بريدك الإلكتروني'
              : 'أدخل بريدك وسنرسل لك رابطًا لإعادة التعيين',
          textAlign: TextAlign.center,
          style: Au.subtitle(17),
        ),
        const SizedBox(height: 36),
        if (_sent) ...[
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Au.good.withValues(alpha: 0.15),
              border: Border.all(color: Au.good, width: 1.6),
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              color: Au.good,
              size: 42,
            ),
          ),
          const SizedBox(height: 20),
          Text('تم إرسال رابط الاستعادة إلى', style: Au.mutedText(16)),
          const SizedBox(height: 6),
          Text(
            _email.text.trim(),
            textDirection: TextDirection.ltr,
            style: Au.inputLatin().copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 32),
          AuthButton(
            label: 'العودة لتسجيل الدخول',
            height: 54,
            onPressed: widget.onBack,
          ),
          const SizedBox(height: 18),
          InkWell(
            onTap: () => setState(() => _sent = false),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'لم يصلك البريد؟ أعد المحاولة',
                style: Au.linkText(16),
              ),
            ),
          ),
        ] else ...[
          Form(
            key: _formKey,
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
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) => _emailRegex.hasMatch((v ?? '').trim())
                      ? null
                      : 'أدخل بريدًا إلكترونيًا صحيحًا',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AuthButton(
            label: 'إرسال رابط الاستعادة',
            height: 54,
            onPressed: _submit,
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
