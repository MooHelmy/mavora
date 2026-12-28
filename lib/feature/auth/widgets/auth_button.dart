import 'package:flutter/material.dart';

import '../../../core/auth_style.dart';

/// Main light-blue gradient button.
class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 52,
  });

  final String label;
  final VoidCallback onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    final radius = BorderRadius.circular(18);
    return SizedBox(
      width: double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF86C9FF), Color(0xFF3E9DFF)],
          ),
          boxShadow: [
            BoxShadow(
              color: Au.link.withValues(alpha: 0.28),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: Center(child: Text(label, style: Au.button())),
          ),
        ),
      ),
    );
  }
}

/// "ليس لديك حساب؟ إنشاء حساب" / "لديك حساب بالفعل؟ تسجيل الدخول"
class AuthSwitchRow extends StatelessWidget {
  const AuthSwitchRow({
    super.key,
    required this.text,
    required this.action,
    required this.onTap,
  });

  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(text, style: Au.mutedText(17)),
        const SizedBox(width: 8),
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              action,
              style: Au.linkText(17, weight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
