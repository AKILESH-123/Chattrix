import 'package:flutter/material.dart';

/// Customizable modern text field matching Chattrix light theme:
/// - Light lavender background (#F7F4FF)
/// - Rounded corners (18px)
/// - Purple icon
/// - Label and placeholder
/// - Password toggle or custom suffix widget (e.g. username availability checkmark)
/// - Inline error handling
class AuthTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? suffixWidget;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hintText,
    required this.prefixIcon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.onChanged,
    this.suffixWidget,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscureText = true;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? const Color(0xFF171D2B) : const Color(0xFFF7F4FF);
    final borderColor = isDark
        ? (_isFocused ? const Color(0xFF7C5CFF) : const Color(0xFF293244))
        : (_isFocused ? const Color(0xFF6C4DF6) : const Color(0xFFEBE4FF));
    final iconColor = isDark ? const Color(0xFF9B82FF) : const Color(0xFF6C4DF6);
    final labelColor = isDark ? const Color(0xFFF8FAFC) : const Color(0xFF111827);
    final textColor = isDark ? const Color(0xFFF8FAFC) : const Color(0xFF111827);
    final hintColor = isDark ? const Color(0xFF7F8AA3) : const Color(0xFF9CA3AF);
    final cursorColor = isDark ? const Color(0xFF9B82FF) : const Color(0xFF6C4DF6);
    final eyeColor = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF6B7280);

    return Focus(
      onFocusChange: (focused) => setState(() => _isFocused = focused),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: borderColor,
            width: _isFocused ? 1.6 : 1.0,
          ),
          boxShadow: _isFocused
              ? [
                  BoxShadow(
                    color: (isDark ? const Color(0xFF7C5CFF) : const Color(0xFF6C4DF6))
                        .withValues(alpha: isDark ? 0.22 : 0.14),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: (isDark ? const Color(0xFF7C5CFF) : const Color(0xFF6C4DF6))
                        .withValues(alpha: isDark ? 0.06 : 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Prefix Icon
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Icon(
                widget.prefixIcon,
                color: iconColor,
                size: 22,
              ),
            ),

            // Input Column (Label + Field)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: labelColor,
                    ),
                  ),
                  TextFormField(
                    controller: widget.controller,
                    obscureText: widget.isPassword ? _obscureText : false,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    onFieldSubmitted: widget.onFieldSubmitted,
                    onChanged: widget.onChanged,
                    validator: widget.validator,
                    cursorColor: cursorColor,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      fillColor: Colors.transparent,
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      hintText: widget.hintText,
                      hintStyle: TextStyle(
                        fontSize: 13.5,
                        color: hintColor,
                        fontWeight: FontWeight.normal,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      errorStyle: const TextStyle(fontSize: 11, height: 0.8),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),

            // Custom Suffix Widget or Password Visibility Toggle
            if (widget.suffixWidget != null)
              widget.suffixWidget!
            else if (widget.isPassword)
              IconButton(
                splashRadius: 20,
                icon: Icon(
                  _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: eyeColor,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscureText = !_obscureText),
              ),
          ],
        ),
      ),
    );
  }
}
