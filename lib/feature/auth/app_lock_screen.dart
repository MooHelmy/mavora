import 'package:flutter/material.dart';

import '../../core/account_store.dart';
import '../../core/auth_style.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';

/// App Lock screen shown at startup when the user enables "قفل التطبيق".
class AppLockScreen extends StatefulWidget {
  const AppLockScreen({
    super.key,
    required this.onUnlocked,
    required this.onSwitchAccount,
  });

  final VoidCallback onUnlocked;
  final VoidCallback onSwitchAccount;

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final _pin = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _verify() {
    final code = _pin.text.trim();
    if (code.length < 4) {
      setState(() => _error = 'أدخل رمز القفل (4 أرقام على الأقل)');
      return;
    }
    if (accountStore.unlockWithPin(code)) {
      widget.onUnlocked();
    } else {
      setState(() => _error = 'رمز القفل غير صحيح');
    }
  }

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    return AuthScaffold(
      logoTop: 118,
      logoWidthFactor: 0.34,
      children: [
        const SizedBox(height: 24),
        Container(
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Au.link.withValues(alpha: 0.14),
            border: Border.all(color: Au.link, width: 1.5),
          ),
          child: Icon(Icons.lock_outline_rounded, color: Au.link, size: 36),
        ),
        const SizedBox(height: 18),
        Text('التطبيق مقفل', style: Au.title().copyWith(fontSize: 30)),
        const SizedBox(height: 8),
        Text(
          'أدخل رمز القفل للمتابعة إلى ${accountStore.profile.name}',
          textAlign: TextAlign.center,
          style: Au.subtitle(16),
        ),
        const SizedBox(height: 28),
        AuthTextField(
          controller: _pin,
          hint: 'رمز القفل',
          leadingIcon: Icons.pin_outlined,
          isPassword: true,
          latin: true,
          height: 52,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _verify(),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: Au.mutedText(13.5).copyWith(color: Au.error),
          ),
        ],
        const SizedBox(height: 22),
        AuthButton(label: 'فتح التطبيق', height: 52, onPressed: _verify),
        const SizedBox(height: 20),
        AuthSwitchRow(
          text: 'تبديل الحساب؟',
          action: 'تسجيل الخروج',
          onTap: () {
            accountStore.logout();
            widget.onSwitchAccount();
          },
        ),
      ],
    );
  }
}
