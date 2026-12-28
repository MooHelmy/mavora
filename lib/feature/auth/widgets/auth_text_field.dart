import 'package:flutter/material.dart';

import '../../../core/auth_style.dart';

/// Rounded input from the design (dark or light).
///
///  • [leadingIcon]  → icon on the right side (start in RTL)  — sign-up style
///  • [trailingIcon] → fixed icon on the left side (end in RTL) — login e-mail
///  • [isPassword]   → eye toggle on the left side
///  • [latin]        → left-to-right text (e-mail), hint also left-aligned
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.leadingIcon,
    this.trailingIcon,
    this.isPassword = false,
    this.latin = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.autofillHints,
    this.height = 50,
  });

  final TextEditingController controller;
  final String hint;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isPassword;
  final bool latin;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final Iterable<String>? autofillHints;
  final double height;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  static const _slotWidth = 58.0;
  static const _slotHeight = 40.0;
  static const _iconSize = 28.0;

  bool _obscure = true;

  OutlineInputBorder _border(Color color, [double width = 1.3]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );

  Widget _slot(Widget child) => SizedBox(
    width: _slotWidth,
    height: _slotHeight,
    child: Center(child: child),
  );

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    Widget? prefix;
    Widget? suffix;

    if (widget.leadingIcon != null) {
      prefix = _slot(Icon(widget.leadingIcon, color: Au.ink, size: _iconSize));
    }

    if (widget.isPassword) {
      suffix = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _obscure = !_obscure),
        child: _slot(
          Icon(
            _obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: Au.ink,
            size: _iconSize,
          ),
        ),
      );
    } else if (widget.trailingIcon != null) {
      suffix = _slot(Icon(widget.trailingIcon, color: Au.ink, size: _iconSize));
    }

    const slotConstraints = BoxConstraints(minWidth: _slotWidth, minHeight: 0);

    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword && _obscure,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      autofillHints: widget.autofillHints,
      cursorColor: Au.link,
      textDirection: widget.latin ? TextDirection.ltr : null,
      textAlign: widget.latin ? TextAlign.left : TextAlign.start,
      textAlignVertical: TextAlignVertical.center,
      style: widget.latin ? Au.inputLatin() : Au.input(),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Au.field,
        hintText: widget.hint,
        hintStyle: widget.latin ? Au.inputHintLatin() : Au.inputHint(),
        hintTextDirection: widget.latin ? TextDirection.ltr : null,
        errorStyle: Au.errorText(),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: (widget.height - _slotHeight) / 2,
        ),
        prefixIcon: prefix,
        prefixIconConstraints: slotConstraints,
        suffixIcon: suffix,
        suffixIconConstraints: slotConstraints,
        border: _border(Au.fieldBorder),
        enabledBorder: _border(Au.fieldBorder),
        focusedBorder: _border(Au.link, 1.6),
        errorBorder: _border(Au.error),
        focusedErrorBorder: _border(Au.error, 1.6),
      ),
    );
  }
}
