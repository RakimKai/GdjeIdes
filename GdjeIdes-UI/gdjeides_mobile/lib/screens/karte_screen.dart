import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/bottom_nav.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';
import 'package:qr_flutter/qr_flutter.dart';

class KarteScreen extends StatefulWidget {
  const KarteScreen({super.key});
  @override
  State<KarteScreen> createState() => _KarteScreenState();
}

class _KarteScreenState extends State<KarteScreen> with SingleTickerProviderStateMixin {
  late TabController _tc;
  List<Map<String, dynamic>> _karte = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 2, vsync: this);
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await Api.get("narudzbe/moje", {"PageSize": 200, "IncludeStavke": true, "IncludeMjesto": true});
      if (!mounted) return;
      final flat = <Map<String, dynamic>>[];
      for (final n in ((r['results'] ?? []) as List)) {
        if (n['status'] != 'Paid') continue;
        final broj = n['brojNarudzbe']?.toString() ?? '';
        for (final s in ((n['stavke'] ?? []) as List)) {
          final tip = s['tipKarte'];
          final dog = tip?['dogadjaj'];
          for (final k in ((s['karte'] ?? []) as List)) {
            flat.add({
              'id': k['id'],
              'qrKod': k['qrKod'],
              'brojNarudzbe': broj,
              'tipNaziv': tip?['naziv'],
              'kolicina': s['kolicina'],
              'dog': dog,
            });
          }
        }
      }
      setState(() { _karte = flat; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final predstojece = _karte.where((k) {
      final d = k['dog']?['datum'];
      final dt = DateTime.tryParse(d ?? '');
      return dt != null && dt.isAfter(now);
    }).toList();
    final prosle = _karte.where((k) => !predstojece.contains(k)).toList();

    return MobileShell(
      index: 2,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text("Moje karte", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(10)),
            child: TabBar(
              controller: _tc,
              indicator: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6)]),
              indicatorPadding: const EdgeInsets.all(4),
              dividerHeight: 0,
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              tabAlignment: TabAlignment.fill,
              labelColor: AppColors.textDark, unselectedLabelColor: AppColors.textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: [
                Tab(text: "Predstojeće (${predstojece.length})"),
                Tab(text: "Prošle (${prosle.length})"),
              ],
            ),
          )),
        Expanded(child: _loading ? const AppLoading() : TabBarView(controller: _tc, children: [
          _list(predstojece, true), _list(prosle, false),
        ])),
      ]),
    );
  }

  Widget _list(List<Map<String, dynamic>> items, bool predstojece) {
    if (items.isEmpty) return EmptyHint(title: predstojece ? "Nemate predstojećih karata" : "Nemate prošlih karata", icon: Icons.confirmation_number_outlined);
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final k = items[i];
        final dog = k['dog'];
        final mjesto = dog?['mjesto'];
        final dt = DateTime.tryParse(dog?['datum'] ?? '');
        final dana = dt != null ? dt.difference(DateTime.now()).inDays : 0;
        final tipNaziv = k['tipNaziv']?.toString() ?? '';
        final kolicina = k['kolicina'] ?? 1;
        final brojNarudzbe = k['brojNarudzbe']?.toString() ?? '';
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (predstojece) Pill.zaDana(dana > 0 ? dana : 0),
            const SizedBox(height: 8),
            Row(children: [
              PosterPlaceholder(width: 60, height: 60, color: AppColors.posterColors[i % AppColors.posterColors.length], radius: BorderRadius.circular(10)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(dog?['naziv'] ?? "—", style: const TextStyle(fontWeight: FontWeight.w800)),
                Text("${dt != null ? Formatters.dateShort(dt) : "—"} · ${dog?['vrijeme']?.toString().substring(0, 5) ?? ""}", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                Text("${mjesto?['naziv'] ?? ""}, ${mjesto?['grad'] ?? ""}", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(height: 4),
                if (tipNaziv.isNotEmpty) Text("$tipNaziv × $kolicina",
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 12)),
                if (brojNarudzbe.isNotEmpty) Text("#$brojNarudzbe",
                  style: const TextStyle(color: AppColors.textFaint, fontSize: 11, fontFamily: 'monospace')),
                const SizedBox(height: 4),
                Text("KOD: ${k['qrKod']}", style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: AppColors.textFaint)),
              ])),
              if (predstojece) ElevatedButton(
                onPressed: () => _showQr(k['qrKod']),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
                child: const Text("Vidjeti", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ]),
          ]),
        );
      },
    );
  }

  void _showQr(String code) {
    showDialog(context: context, builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("Vaša karta", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 16),
          Container(
            width: 240, height: 240, padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(14)),
            child: QrImageView(data: code, version: QrVersions.auto),
          ),
          const SizedBox(height: 12),
          Text(code, style: const TextStyle(fontFamily: 'monospace', color: AppColors.textMuted, fontSize: 12)),
        ]),
      ),
    ));
  }
}

