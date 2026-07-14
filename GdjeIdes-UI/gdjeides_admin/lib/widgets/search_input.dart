import 'package:flutter/material.dart';
import 'package:gdjeides_admin/utils/util.dart';

class SearchInput extends StatelessWidget {
  final String hint;
  final void Function(String) onChanged;
  final TextEditingController? controller;
  final double? width;

  const SearchInput({
    super.key,
    this.hint = "Pretraga...",
    required this.onChanged,
    this.controller,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
        filled: true,
        fillColor: AppColors.cardBg,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        border: _b(AppColors.border),
        enabledBorder: _b(AppColors.border),
        focusedBorder: _b(AppColors.primary, w: 1.5),
      ),
    );
    return SizedBox(width: width, child: field);
  }

  OutlineInputBorder _b(Color c, {double w = 1}) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c, width: w),
      );
}
