// Zajedničke male komponente za mobilnu app
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/utils/util.dart';

class BrandG extends StatelessWidget {
  final double size;
  const BrandG({super.key, this.size = 40});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(size * 0.27)),
    alignment: Alignment.center,
    child: Text("G", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * 0.55, height: 1)),
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle({super.key, required this.title, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
    child: Row(children: [
      Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark))),
      if (action != null) GestureDetector(onTap: onAction, child: Text(action!, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600))),
    ]),
  );
}

class Pill extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;
  const Pill({super.key, required this.label, required this.color, required this.bg});

  factory Pill.trending() => const Pill(label: "U TRENDU", color: Color(0xFFEC4899), bg: Color(0xFFFCE7F3));
  factory Pill.koncert() => const Pill(label: "KONCERT", color: AppColors.textDark, bg: Color(0xFFE5E7EB));
  factory Pill.zaDana(int dana) => Pill(label: "ZA $dana DANA", color: AppColors.primary, bg: AppColors.primaryLightBg);
  factory Pill.danas() => const Pill(label: "DANAS", color: AppColors.success, bg: AppColors.successBg);
  factory Pill.zaSedmicu() => const Pill(label: "ZA 7 DANA", color: Color(0xFFEC4899), bg: Color(0xFFFCE7F3));

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.3)),
  );
}

class PosterPlaceholder extends StatelessWidget {
  final double? height;
  final double? width;
  final Color color;
  final BorderRadius? radius;
  final String? imageUrl;
  const PosterPlaceholder({super.key, this.height, this.width, this.color = AppColors.brandBlack, this.radius, this.imageUrl});
  @override
  Widget build(BuildContext context) {
    final dark = color.computeLuminance() < 0.5;
    final r = radius ?? BorderRadius.circular(14);
    // Prikaz base64 data URL postera (iz admin upload-a)
    if (imageUrl != null && imageUrl!.startsWith("data:image")) {
      try {
        final bytes = base64Decode(imageUrl!.split(",").last);
        return ClipRRect(borderRadius: r,
          child: Image.memory(bytes, width: width, height: height, fit: BoxFit.cover));
      } catch (_) {}
    }
    return Container(
      width: width, height: height,
      decoration: BoxDecoration(color: color, borderRadius: r),
      alignment: Alignment.center,
      child: Text("EVENT POSTER",
        style: TextStyle(fontSize: 10, color: dark ? Colors.white.withValues(alpha: 0.4) : AppColors.textMuted, fontWeight: FontWeight.w700, letterSpacing: 1)),
    );
  }
}

class PrimaryBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool loading;
  const PrimaryBtn({super.key, required this.label, this.onTap, this.icon, this.loading = false});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity, height: 52,
    child: ElevatedButton(
      onPressed: loading ? null : onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary, foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
        if (loading) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
        else if (icon != null) Padding(padding: const EdgeInsets.only(right: 8), child: Icon(icon, size: 18)),
        Text(loading ? "..." : label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      ]),
    ),
  );
}

class SecondaryBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  const SecondaryBtn({super.key, required this.label, this.onTap, this.icon});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textDark,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) Padding(padding: const EdgeInsets.only(right: 6), child: Icon(icon, size: 18)),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}

class AppLoading extends StatelessWidget {
  final String? message;
  const AppLoading({super.key, this.message});
  @override
  Widget build(BuildContext context) => Center(child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const CircularProgressIndicator(color: AppColors.primary),
      if (message != null) ...[
        const SizedBox(height: 12),
        Text(message!, style: const TextStyle(color: AppColors.textMuted)),
      ]
    ],
  ));
}

class AppError extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const AppError({super.key, required this.message, this.onRetry});
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.error_outline, size: 40, color: AppColors.danger),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
      if (onRetry != null) ...[
        const SizedBox(height: 12),
        TextButton(onPressed: onRetry, child: const Text("Pokušaj ponovo")),
      ],
    ]),
  ));
}

class EmptyHint extends StatelessWidget {
  final String title;
  final String? message;
  final IconData icon;
  const EmptyHint({super.key, required this.title, this.message, this.icon = Icons.inbox_outlined});
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(40),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(color: AppColors.borderLight, shape: BoxShape.circle),
        child: Icon(icon, size: 32, color: AppColors.textMuted),
      ),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      if (message != null) ...[
        const SizedBox(height: 4),
        Text(message!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
      ],
    ]),
  ));
}

class RoundIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool hasDot;
  const RoundIconBtn({super.key, required this.icon, this.onTap, this.hasDot = false});
  @override
  Widget build(BuildContext context) {
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        decoration: BoxDecoration(color: AppColors.cardBg, shape: BoxShape.circle,
          border: Border.all(color: AppColors.border, width: 1)),
        child: IconButton(onPressed: onTap, icon: Icon(icon, color: AppColors.textDark, size: 20)),
      ),
      if (hasDot) Positioned(right: 8, top: 8,
        child: Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle))),
    ]);
  }
}
