import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/reports.dart';
import 'package:gdjeides_admin/providers/reports_provider.dart';
import 'package:gdjeides_admin/screens/detaljna_statistika_screen.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/empty_state.dart';
import 'package:gdjeides_admin/widgets/kpi_card.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/utils/file_export.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';

class AnalitikaScreen extends StatefulWidget {
  const AnalitikaScreen({super.key});
  @override
  State<AnalitikaScreen> createState() => _AnalitikaScreenState();
}

class _AnalitikaScreenState extends State<AnalitikaScreen> {
  ProdajaReport? _prodaja;
  DashboardStats? _dash;
  bool _loading = true;
  String _period = "Mjesec"; // Dan | Sedmica | Mjesec | Godina

  @override
  void initState() { super.initState(); _load(); }

  ({DateTime od, DateTime doDt}) _rangeForPeriod() {
    final now = DateTime.now();
    switch (_period) {
      case "Dan": return (od: DateTime(now.year, now.month, now.day), doDt: now);
      case "Sedmica":
        final start = now.subtract(Duration(days: now.weekday - 1));
        return (od: DateTime(start.year, start.month, start.day), doDt: now);
      case "Godina": return (od: DateTime(now.year, 1, 1), doDt: now);
      case "Mjesec":
      default: return (od: DateTime(now.year, now.month, 1), doDt: now);
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = _rangeForPeriod();
      final p = await context.read<ReportsProvider>().getProdaja(od: r.od, doDt: r.doDt);
      final d = await context.read<ReportsProvider>().getDashboard();
      if (!mounted) return;
      setState(() { _prodaja = p; _dash = d; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      selectedIndex: 8,
      child: _loading ? const LoadingSpinner(message: "Učitavanje analitike...")
        : ContentScaffold(child: _body()),
    );
  }

  Widget _body() {
    final p = _prodaja!;
    final d = _dash!;
    final period = "${Formatters.date(p.datumOd)} — ${Formatters.date(p.datumDo)}";
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader(
        title: "Analitika",
        subtitle: period,
        actions: [
          const NotificationBell(),
          SecondaryAction(label: "Ovaj mjesec", icon: Icons.calendar_today_outlined, onTap: () {}),
          SecondaryAction(label: "PDF izvještaj", icon: Icons.file_download_outlined,
            onTap: () => FileExport.download(context, context.read<ReportsProvider>().pdfDashboardUrl(),
              "dashboard-${DateTime.now().toIso8601String().substring(0, 10)}.pdf")),
          SecondaryAction(label: "CSV", icon: Icons.file_download_outlined,
            onTap: () => FileExport.download(context, context.read<ReportsProvider>().csvProdajaUrl(),
              "prodaja-${DateTime.now().toIso8601String().substring(0, 10)}.csv")),
        ],
      ),
      GridView.count(
        crossAxisCount: 4, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 2.4,
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        children: [
          KpiCard(label: "Ukupan prihod", value: Formatters.moneyShort(p.ukupanPrihod), trendPercent: 3.2, sparkline: p.poDanu.map((x) => x.prihod).toList()),
          KpiCard(label: "Prodato karata", value: Formatters.number(p.ukupnoKarata), trendPercent: 22.7, sparklineColor: AppColors.teal),
          KpiCard(label: "Novi korisnici", value: Formatters.number(d.novihKorisnikaOvajMjesec), trendPercent: 14, sparklineColor: AppColors.pink),
          KpiCard(label: "Prosj. vrijednost", value: Formatters.money(p.prosjecnaNarudzba), trendPercent: 3.4, sparklineColor: AppColors.amber),
        ],
      ),
      const SizedBox(height: 16),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("Trend prodaje", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              SizedBox(height: 4),
              Text("Dnevni prihod u KM", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ])),
            _segment(),
          ]),
          const SizedBox(height: 20),
          SizedBox(height: 280, child: p.poDanu.isEmpty ? const Center(child: EmptyState(title: "Nema podataka")) : _chart(p.poDanu)),
        ]),
      ),
      const SizedBox(height: 16),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Top 5 događaja", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 4),
          const Text("Po broju prodanih karata", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 16),
          if (p.top.isEmpty)
            const EmptyState(title: "Nema podataka")
          else
            ...p.top.take(5).map((t) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.naziv, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text("${t.brojProdanih} karata", style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                ])),
                Text(Formatters.moneyShort(t.prihod), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
              ]),
            )),
        ]))),
        const SizedBox(width: 16),
        Expanded(child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Prodaja po kategoriji", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 4),
          const Text("U KM, ovaj mjesec", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 16),
          if (d.kategorije.isEmpty) const EmptyState(title: "Nema podataka")
          else ..._katBars(d.kategorije),
        ]))),
      ]),
      const SizedBox(height: 16),
      AppCard(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DetaljnaStatistikaScreen())),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.primaryLightBg, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.show_chart_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Detaljna statistika", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            Text("Sveobuhvatan pregled metrika sa godišnjim poređenjima", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ])),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ]),
      ),
    ]);
  }

  Widget _segment() {
    final items = ["Dan", "Sedmica", "Mjesec", "Godina"];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(10)),
      child: Row(children: items.map((it) {
        final sel = it == _period;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () { setState(() => _period = it); _load(); },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: sel ? AppColors.primaryLightBg : Colors.transparent, borderRadius: BorderRadius.circular(8)),
              child: Text(it, style: TextStyle(fontWeight: sel ? FontWeight.w700 : FontWeight.w500, color: sel ? AppColors.primary : AppColors.textMuted, fontSize: 12)),
            ),
          ),
        );
      }).toList()),
    );
  }

  Widget _chart(List<ProdajaPoDanu> data) {
    final spots = [for (int i = 0; i < data.length; i++) FlSpot(i.toDouble(), data[i].prihod)];
    return LineChart(LineChartData(
      gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.borderLight, strokeWidth: 1, dashArray: [4, 4])),
      titlesData: const FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      lineTouchData: LineTouchData(touchTooltipData: LineTouchTooltipData(getTooltipColor: (_) => AppColors.brandBlack,
          getTooltipItems: (items) => items.map((s) => LineTooltipItem("${s.y.toStringAsFixed(0)} KM", const TextStyle(color: Colors.white))).toList())),
      lineBarsData: [
        LineChartBarData(spots: spots, isCurved: true, color: AppColors.primary, barWidth: 3,
          isStrokeCapRound: true, dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: true, color: AppColors.primaryLightBg)),
      ],
    ));
  }

  List<Widget> _katBars(List<KategorijaStat> kats) {
    final maxV = kats.fold<double>(0, (m, x) => x.prihod > m ? x.prihod : m);
    final palette = [AppColors.primary, AppColors.teal, AppColors.amber, AppColors.pink, AppColors.success, AppColors.danger];
    return [
      for (int i = 0; i < kats.length && i < 6; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            SizedBox(width: 130, child: Text(kats[i].naziv, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
            Expanded(child: Stack(children: [
              Container(height: 10, decoration: BoxDecoration(color: AppColors.borderLight, borderRadius: BorderRadius.circular(5))),
              FractionallySizedBox(widthFactor: maxV > 0 ? (kats[i].prihod / maxV).clamp(0.0, 1.0) : 0,
                  child: Container(height: 10, decoration: BoxDecoration(color: palette[i % palette.length], borderRadius: BorderRadius.circular(5)))),
            ])),
            const SizedBox(width: 12),
            SizedBox(width: 100, child: Text(Formatters.moneyShort(kats[i].prihod), textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
          ]),
        ),
    ];
  }
}
