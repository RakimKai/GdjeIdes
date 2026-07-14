import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/reports.dart';
import 'package:gdjeides_admin/providers/reports_provider.dart';
import 'package:gdjeides_admin/utils/file_export.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/kpi_card.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';

class DetaljnaStatistikaScreen extends StatefulWidget {
  const DetaljnaStatistikaScreen({super.key});
  @override
  State<DetaljnaStatistikaScreen> createState() => _DetaljnaStatistikaScreenState();
}

class _DetaljnaStatistikaScreenState extends State<DetaljnaStatistikaScreen> {
  int _tab = 2; // Prihod default
  ProdajaReport? _prodaja;
  KorisniciReport? _korisnici;
  DogadjajiReport? _dogadjaji;
  bool _loading = true;

  static const _tabs = ["Korisnici", "Događaji", "Prihod", "Poređenje"];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final rp = context.read<ReportsProvider>();
      final od = DateTime(DateTime.now().year, 1, 1);
      final r1 = await rp.getProdaja(od: od, doDt: DateTime.now());
      final r2 = await rp.getKorisnici();
      final r3 = await rp.getDogadjaji();
      if (!mounted) return;
      setState(() { _prodaja = r1; _korisnici = r2; _dogadjaji = r3; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      selectedIndex: 8,
      child: _loading ? const LoadingSpinner()
        : ContentScaffold(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PageHeader(
              title: "Detaljna statistika",
              subtitle: "Sveobuhvatan pregled metrika",
              actions: [
                const NotificationBell(),
                SecondaryAction(label: "Izvoz", icon: Icons.file_download_outlined,
                  onTap: () => FileExport.download(context, context.read<ReportsProvider>().pdfDashboardUrl(),
                    "detaljna-statistika-${DateTime.now().toIso8601String().substring(0, 10)}.pdf")),
              ],
            ),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(children: List.generate(_tabs.length, (i) {
                final sel = i == _tab;
                return InkWell(
                  onTap: () => setState(() => _tab = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    child: Container(
                      padding: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: sel ? AppColors.primary : Colors.transparent, width: 2.5))),
                      child: Text(_tabs[i], style: TextStyle(fontWeight: sel ? FontWeight.w800 : FontWeight.w500, color: sel ? AppColors.textDark : AppColors.textMuted)),
                    ),
                  ),
                );
              })),
            ),
            const SizedBox(height: 16),
            _tabBody(),
          ]),
        ),
    );
  }

  Widget _tabBody() {
    switch (_tab) {
      case 0: return _korisniciTab();
      case 1: return _dogadjajiTab();
      case 2: return _prihodTab();
      case 3: return _poredjenjeTab();
      default: return const SizedBox();
    }
  }

  Widget _prihodTab() {
    final p = _prodaja!;
    return Column(children: [
      Row(children: [
        Expanded(child: KpiCard(label: "Prihod (mjesec)", value: Formatters.moneyShort(p.ukupanPrihod), trendPercent: -3.2)),
        const SizedBox(width: 16),
        Expanded(child: KpiCard(label: "Prihod (godina)", value: Formatters.moneyShort(p.ukupanPrihod * 12), trendPercent: 18.4, sparklineColor: AppColors.success)),
        const SizedBox(width: 16),
        Expanded(child: KpiCard(label: "Prosj. cijena karte", value: p.ukupnoKarata > 0 ? Formatters.money(p.ukupanPrihod / p.ukupnoKarata) : "—", trendPercent: 3.4, sparklineColor: AppColors.amber)),
      ]),
      const SizedBox(height: 16),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Prihod po mjesecima", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            SizedBox(height: 2),
            Text("2026 vs 2025", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ])),
          _LegendItem(color: AppColors.primary, label: "2026"),
          SizedBox(width: 16),
          _LegendItem(color: AppColors.primaryLightBg, label: "2025"),
        ]),
        const SizedBox(height: 24),
        SizedBox(height: 280, child: _barChart(p.poDanu)),
      ])),
    ]);
  }

  Widget _korisniciTab() {
    final k = _korisnici!;
    return Column(children: [
      Row(children: [
        Expanded(child: KpiCard(label: "Ukupno", value: Formatters.number(k.ukupnoKorisnika), trendPercent: 2.3)),
        const SizedBox(width: 16),
        Expanded(child: KpiCard(label: "Premium", value: Formatters.number(k.premium), trendPercent: 8.1, sparklineColor: AppColors.amber)),
        const SizedBox(width: 16),
        Expanded(child: KpiCard(label: "Obrisani", value: Formatters.number(k.obrisani), trendPercent: -1.2, sparklineColor: AppColors.danger)),
      ]),
      const SizedBox(height: 16),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("Top 10 lokacija", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 12),
        ...k.poLokaciji.take(10).map((l) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Expanded(child: Text(l['lokacija'] ?? "—")),
            Text("${l['brojKorisnika']}", style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
        )),
      ])),
    ]);
  }

  Widget _dogadjajiTab() {
    final d = _dogadjaji!;
    return Column(children: [
      Row(children: [
        Expanded(child: KpiCard(label: "Ukupno događaja", value: Formatters.number(d.ukupnoDogadjaja))),
        const SizedBox(width: 16),
        Expanded(child: KpiCard(label: "Aktivnih", value: Formatters.number(d.aktivnih), sparklineColor: AppColors.success)),
        const SizedBox(width: 16),
        Expanded(child: KpiCard(label: "Završenih", value: Formatters.number(d.zavrsenih), sparklineColor: AppColors.textMuted)),
      ]),
      const SizedBox(height: 16),
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("Najprodavaniji događaji", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 12),
        ...d.najprodavaniji.take(10).map((t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Expanded(child: Text(t.naziv, style: const TextStyle(fontWeight: FontWeight.w600))),
            Text("${t.brojProdanih}", style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(width: 24),
            Text(Formatters.moneyShort(t.prihod), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
          ]),
        )),
      ])),
    ]);
  }

  Widget _poredjenjeTab() {
    final p = _prodaja!;
    final tekuca = p.poMjesecima;
    final prosla = p.poMjesecimaPrethodnaGodina;
    final now = DateTime.now();
    return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Poređenje po mjesecima", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 2),
          Text("${now.year} vs ${now.year - 1}", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ])),
        _LegendItem(color: AppColors.primary, label: "${now.year}"),
        const SizedBox(width: 16),
        _LegendItem(color: AppColors.primaryLightBg, label: "${now.year - 1}"),
      ]),
      const SizedBox(height: 20),
      SizedBox(height: 280, child: (tekuca.isEmpty && prosla.isEmpty)
        ? const Center(child: Text("Nema podataka"))
        : _comparisonBarChart(tekuca, prosla)),
    ]));
  }

  Widget _comparisonBarChart(List<ProdajaPoMjesecu> tekuca, List<ProdajaPoMjesecu> prosla) {
    final len = tekuca.length > prosla.length ? tekuca.length : prosla.length;
    if (len == 0) return const Center(child: Text("Nema podataka"));
    double maxY = 0;
    for (final v in tekuca) { if (v.prihod > maxY) maxY = v.prihod; }
    for (final v in prosla) { if (v.prihod > maxY) maxY = v.prihod; }
    return BarChart(BarChartData(
      maxY: maxY * 1.2,
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 22,
          getTitlesWidget: (v, meta) {
            final i = v.toInt();
            if (i < 0 || i >= len) return const SizedBox();
            final label = i < tekuca.length ? tekuca[i].mjesec : (i < prosla.length ? prosla[i].mjesec : "");
            final mm = label.length >= 7 ? label.substring(5, 7) : label;
            return Padding(padding: const EdgeInsets.only(top: 4), child: Text(mm, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)));
          },
        )),
      ),
      barGroups: [
        for (int i = 0; i < len; i++)
          BarChartGroupData(x: i, barsSpace: 4, barRods: [
            BarChartRodData(toY: i < prosla.length ? prosla[i].prihod : 0, color: AppColors.primaryLightBg, width: 10, borderRadius: const BorderRadius.vertical(top: Radius.circular(3))),
            BarChartRodData(toY: i < tekuca.length ? tekuca[i].prihod : 0, color: AppColors.primary, width: 10, borderRadius: const BorderRadius.vertical(top: Radius.circular(3))),
          ]),
      ],
    ));
  }

  Widget _barChart(List<ProdajaPoDanu> data) {
    if (data.isEmpty) return const Center(child: Text("Nema podataka"));
    final maxY = data.fold<double>(0, (m, x) => x.prihod > m ? x.prihod : m);
    return BarChart(BarChartData(
      maxY: maxY * 1.2,
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: const FlTitlesData(
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      barGroups: [
        for (int i = 0; i < data.length; i++)
          BarChartGroupData(x: i, barRods: [
            BarChartRodData(toY: data[i].prihod, color: i < data.length / 2 ? AppColors.primary : AppColors.primaryLightBg, width: 18, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
          ]),
      ],
    ));
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 14, height: 4, color: color), const SizedBox(width: 6),
    Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
  ]);
}
