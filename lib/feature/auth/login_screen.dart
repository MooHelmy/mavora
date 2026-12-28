import 'package:flutter/material.dart';

import '../../core/auth_style.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';

final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onLoggedIn,
    required this.onSignUp,
    this.onForgotPassword,
  });

  final VoidCallback onLoggedIn;
  final VoidCallback onSignUp;
  final VoidCallback? onForgotPassword;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onLoggedIn();
    }
  }

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    return AuthScaffold(
      logoTop: 118,
      logoWidthFactor: 0.36,
      children: [
        const SizedBox(height: 28),
        Text('تسجيل الدخول', style: Au.title()),
        const SizedBox(height: 12),
        Text('مرحبًا بعودتك', style: Au.subtitle(18)),
        const SizedBox(height: 37),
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
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: (v) => _emailRegex.hasMatch((v ?? '').trim())
                    ? null
                    : 'أدخل بريدًا إلكترونيًا صحيحًا',
              ),
              const SizedBox(height: 15),
              Text('كلمة المرور', style: Au.label()),
              const SizedBox(height: 10),
              AuthTextField(
                controller: _password,
                hint: 'أدخل كلمة المرور',
                isPassword: true,
                height: 52,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _submit(),
                validator: (v) => (v ?? '').isEmpty ? 'أدخل كلمة المرور' : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: InkWell(
            onTap: widget.onForgotPassword,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text('نسيت كلمة المرور؟', style: Au.linkText(16)),
            ),
          ),
        ),
        const SizedBox(height: 19),
        AuthButton(label: 'تسجيل الدخول', height: 54, onPressed: _submit),
        const SizedBox(height: 28),
        AuthSwitchRow(
          text: 'ليس لديك حساب؟',
          action: 'إنشاء حساب',
          onTap: widget.onSignUp,
        ),
      ],
    );
  }
}
