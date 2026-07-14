import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/reports.dart';
import 'package:gdjeides_admin/providers/reports_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/kpi_card.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DashboardStats? _stats;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await context.read<ReportsProvider>().getDashboard();
      if (!mounted) return;
      setState(() {
        _stats = s;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll("Exception: ", "");
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      selectedIndex: 0,
      child: _loading
          ? const LoadingSpinner(message: "Učitavanje komandne table...")
          : _error != null
              ? Center(child: Text(_error!))
              : ContentScaffold(child: _body()),
    );
  }

  Widget _body() {
    final s = _stats!;
    final spot6M = _spots(s.prodajaZadnjih6Mjeseci.map((p) => p.prihod).toList());
    final topSedmica = s.top5OveSedmice.isNotEmpty ? s.top5OveSedmice : s.topDogadjaji;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: "Komandna tabla",
          subtitle: "Pregled aktivnosti platforme Gdje Ideš",
          actions: const [
            NotificationBell(),
          ],
        ),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 2.4,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            KpiCard(
              label: "Korisnika",
              value: Formatters.number(s.ukupnoKorisnika),
              trendPercent: s.novihKorisnikaOvajMjesec > 0
                  ? (s.novihKorisnikaOvajMjesec / (s.ukupnoKorisnika == 0 ? 1 : s.ukupnoKorisnika) * 100)
                  : 0,
              trendCompare: "ovaj mjesec",
            ),
            KpiCard(
              label: "Aktivnih događaja",
              value: "${s.aktivnihDogadjaja} / ${s.ukupnoDogadjaja}",
            ),
            KpiCard(
              label: "Prodano ovaj mjesec",
              value: Formatters.number(s.prodanoOvajMjesec),
              sparkline: s.prodajaZadnjih6Mjeseci.map((p) => p.prihod).toList(),
            ),
            KpiCard(
              label: "Prihod ovaj mjesec",
              value: Formatters.moneyShort(s.prihodOvajMjesec),
              sparklineColor: AppColors.success,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Prodaja zadnjih 6 mjeseci", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 4),
                    const Text("Mjesečni prihod u KM", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    const SizedBox(height: 16),
                    SizedBox(height: 240, child: _lineChart(spot6M)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Top 5 ove sedmice", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 4),
                    const Text("Po broju prodanih karata", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    const SizedBox(height: 16),
                    if (topSedmica.isEmpty)
                      const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Text("Nema podataka", style: TextStyle(color: AppColors.textMuted)))
                    else
                      ...topSedmica.take(5).map(_topRow),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Prodaja po kategoriji", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 16),
              if (s.kategorije.isEmpty)
                const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Text("Nema podataka", style: TextStyle(color: AppColors.textMuted)))
              else
                ...s.kategorije.take(8).map(_katRow),
            ],
          ),
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Skorije aktivnosti", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 12),
              if (s.skorijeAktivnosti.isEmpty)
                const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Text("Nema aktivnosti", style: TextStyle(color: AppColors.textMuted)))
              else
                ...s.skorijeAktivnosti.take(10).map(_aktivnostRow),
            ],
          ),
        ),
      ],
    );
  }

  Widget _aktivnostRow(SkorijaAktivnost a) {
    IconData icon;
    Color color;
    switch (a.tip.toLowerCase()) {
      case 'narudzba': case 'narudžba': icon = Icons.shopping_cart_outlined; color = AppColors.primary; break;
      case 'korisnik': icon = Icons.person_add_outlined; color = AppColors.teal; break;
      case 'dogadjaj': case 'događaj': icon = Icons.event_outlined; color = AppColors.amber; break;
      case 'prijava': icon = Icons.flag_outlined; color = AppColors.danger; break;
      default: icon = Icons.circle_notifications_outlined; color = AppColors.textMuted;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(a.opis, style: const TextStyle(fontWeight: FontWeight.w600))),
        Text(a.vrijeme != null ? Formatters.date(a.vrijeme) : "—", style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      ]),
    );
  }

  Widget _topRow(TopDogadjaj t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.naziv, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text("${t.brojProdanih} karata", style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                ],
              ),
            ),
            Text(Formatters.moneyShort(t.prihod), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
          ],
        ),
      );

  Widget _katRow(KategorijaStat k) {
    final maxPrihod = _stats!.kategorije.fold<double>(0, (m, x) => x.prihod > m ? x.prihod : m);
    final pct = maxPrihod > 0 ? (k.prihod / maxPrihod).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 160, child: Text(k.naziv, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(
            child: Stack(
              children: [
                Container(height: 8, decoration: BoxDecoration(color: AppColors.borderLight, borderRadius: BorderRadius.circular(4))),
                FractionallySizedBox(
                  widthFactor: pct,
                  child: Container(height: 8, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(4))),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(width: 100, child: Text("${k.brojProdanih}", textAlign: TextAlign.right, style: const TextStyle(color: AppColors.textMuted))),
          SizedBox(width: 120, child: Text(Formatters.moneyShort(k.prihod), textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  List<FlSpot> _spots(List<double> values) {
    if (values.isEmpty) return [const FlSpot(0, 0), const FlSpot(1, 0)];
    return [for (int i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i])];
  }

  Widget _lineChart(List<FlSpot> spots) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: spots.isEmpty ? 1 : null,
          getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.borderLight, strokeWidth: 1, dashArray: [4, 4]),
        ),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.brandBlack,
            getTooltipItems: (items) => items
                .map((s) => LineTooltipItem("${s.y.toStringAsFixed(0)} KM", const TextStyle(color: Colors.white)))
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, color: AppColors.primaryLightBg),
          ),
        ],
      ),
    );
  }
}
