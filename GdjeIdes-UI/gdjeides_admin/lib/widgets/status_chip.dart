import 'package:flutter/material.dart';
import 'package:gdjeides_admin/utils/util.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;
  const StatusChip({super.key, required this.label, required this.color, required this.bg});

  factory StatusChip.fromNarudzba(NarudzbaStatus s) =>
      StatusChip(label: s.label, color: s.color, bg: s.bg);

  factory StatusChip.fromPrijava(PrijavaStatus s) =>
      StatusChip(label: s.label, color: s.color, bg: s.bg);

  factory StatusChip.aktivan() => const StatusChip(label: "Aktivan", color: AppColors.success, bg: AppColors.successBg);
  factory StatusChip.suspendovan() => const StatusChip(label: "Suspendovan", color: AppColors.danger, bg: AppColors.dangerBg);
  factory StatusChip.novi() => const StatusChip(label: "Novi", color: AppColors.pink, bg: AppColors.pinkBg);
  factory StatusChip.premium() => const StatusChip(label: "Premium", color: AppColors.amber, bg: AppColors.warningBg);
  factory StatusChip.objavljen() => const StatusChip(label: "Objavljen", color: AppColors.success, bg: AppColors.successBg);
  factory StatusChip.nacrt() => const StatusChip(label: "Nacrt", color: AppColors.warning, bg: AppColors.warningBg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}
