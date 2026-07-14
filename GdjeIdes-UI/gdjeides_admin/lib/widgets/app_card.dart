import 'package:flutter/material.dart';
import 'package:gdjeides_admin/utils/util.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final BorderRadius? radius;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.radius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = radius ?? BorderRadius.circular(12);
    final card = Container(
      decoration: BoxDecoration(
        color: color ?? AppColors.cardBg,
        borderRadius: r,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      padding: padding,
      child: child,
    );
    if (onTap == null) return card;
    return InkWell(borderRadius: r, onTap: onTap, child: card);
  }
}
