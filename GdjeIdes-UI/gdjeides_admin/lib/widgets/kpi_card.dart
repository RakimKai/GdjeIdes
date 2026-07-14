import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';

class KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final double? trendPercent;
  final String trendCompare;
  final List<double>? sparkline;
  final Color sparklineColor;
  final IconData? icon;

  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    this.trendPercent,
    this.trendCompare = "vs prošli mjesec",
    this.sparkline,
    this.sparklineColor = AppColors.primary,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6,
                  ),
                ),
              ),
              if (sparkline != null && sparkline!.length > 1)
                SizedBox(width: 70, height: 22, child: _spark()),
              if (icon != null) Icon(icon, size: 18, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textDark, height: 1.1)),
          if (trendPercent != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  trendPercent! >= 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                  color: trendPercent! >= 0 ? AppColors.success : AppColors.danger,
                  size: 14,
                ),
                const SizedBox(width: 2),
                Text(
                  "${trendPercent!.abs().toStringAsFixed(1)}%",
                  style: TextStyle(
                    color: trendPercent! >= 0 ? AppColors.success : AppColors.danger,
                    fontWeight: FontWeight.w700, fontSize: 12,
                  ),
                ),
                const SizedBox(width: 6),
                Text(trendCompare, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _spark() {
    final spots = <FlSpot>[
      for (int i = 0; i < sparkline!.length; i++) FlSpot(i.toDouble(), sparkline![i])
    ];
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: sparklineColor,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}
