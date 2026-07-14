import 'package:flutter/material.dart';
import 'package:gdjeides_admin/utils/util.dart';

class CustomInput extends StatelessWidget {
  final String labelText;
  final TextEditingController? controller;
  final IconData? prefixIcon;
  final bool obscuredText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int? maxLines;
  final void Function(String)? onChanged;

  const CustomInput({
    super.key,
    required this.labelText,
    this.controller,
    this.prefixIcon,
    this.obscuredText = false,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscuredText,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w500),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: AppColors.primary) : null,
        filled: true,
        fillColor: Colors.white,
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary, w: 2),
        errorBorder: _border(AppColors.danger),
      ),
    );
  }

  OutlineInputBorder _border(Color c, {double w = 1}) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c, width: w),
      );
}
