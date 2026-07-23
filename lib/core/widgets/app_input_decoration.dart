import 'package:flutter/material.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

class AppInputDecoration {
  static InputDecoration textField({
    required String hint,
    required IconData icon,
    required bool isDark,
    String? serverError,
    Widget? suffix,
    Widget? prefix,
    bool filled = true,
  }) {
    return InputDecoration(
      hintText: hint,
      errorText: serverError,

      prefixIcon: prefix ?? Icon(icon, color: AppColors.textGrey, size: 20),

      suffixIcon: suffix,

      filled: filled,
      fillColor: isDark ? AppColors.darkCard : const Color(0xFFF5F5F5),

      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE0E0E0),
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final IconData icon;
  final bool isDark;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final TextStyle? style;

  const AppTextField({
    super.key,
    this.controller,
    required this.hint,
    required this.icon,
    required this.isDark,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.suffix,
    this.validator,
    this.onFieldSubmitted,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      style:
          style ??
          TextStyle(
            color: isDark ? AppColors.textWhite : AppColors.textDark,
            fontSize: 15,
          ),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      decoration: AppInputDecoration.textField(
        hint: hint,
        icon: icon,
        isDark: isDark,
        suffix: suffix,
      ),
    );
  }
}
