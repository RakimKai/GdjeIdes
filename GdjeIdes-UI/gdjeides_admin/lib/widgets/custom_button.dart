import 'package:flutter/material.dart';
import 'package:gdjeides_admin/utils/util.dart';

class CustomButton extends StatelessWidget {
  final String buttonText;
  final VoidCallback? onPress;
  final Color? buttonColor;
  final Color? textColor;
  final bool isDisabled;
  final IconData? icon;
  final bool outlined;

  const CustomButton({
    super.key,
    required this.buttonText,
    this.onPress,
    this.buttonColor,
    this.textColor,
    this.isDisabled = false,
    this.icon,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = buttonColor ?? AppColors.primary;
    if (outlined) {
      return OutlinedButton(
        onPressed: isDisabled ? null : onPress,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: _content(color),
      );
    }
    return ElevatedButton(
      onPressed: isDisabled ? null : onPress,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor ?? Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        disabledBackgroundColor: Colors.grey[300],
        elevation: 0,
      ),
      child: _content(Colors.white),
    );
  }

  Widget _content(Color fg) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
        ],
        Text(
          buttonText,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: fg),
        ),
      ],
    );
  }
}
