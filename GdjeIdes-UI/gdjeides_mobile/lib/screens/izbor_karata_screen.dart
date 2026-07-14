import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/checkout_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class IzborKarataScreen extends StatefulWidget {
  final Dogadjaj dogadjaj;
  const IzborKarataScreen({super.key, required this.dogadjaj});
  @override
  State<IzborKarataScreen> createState() => _IzborKarataScreenState();
}

class _IzborKarataScreenState extends State<IzborKarataScreen> {
  List<TipKarte> _tipovi = [];
  Map<int, int> _kolicine = {};
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final r = await Api.get("tipovikarata/po-dogadjaju/${widget.dogadjaj.id}");
      if (!mounted) return;
      setState(() {
        _tipovi = (r as List).map((e) => TipKarte.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  double get _total => _tipovi.fold(0.0, (s, t) => s + (_kolicine[t.id] ?? 0) * t.cijena);
  int get _ukupnoKarata => _kolicine.values.fold(0, (s, v) => s + v);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark, title: const Text("Odabir karata", style: TextStyle(fontWeight: FontWeight.w800))),
      body: _loading ? const AppLoading() : Column(children: [
        // Vizualni prikaz zona
        Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
          child: Column(children: [
            const Text("POZORNICA", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 1)),
            Container(height: 8, margin: const EdgeInsets.only(top: 4, bottom: 14),
              decoration: BoxDecoration(color: AppColors.brandBlack, borderRadius: BorderRadius.circular(2))),
            Row(children: [
              Expanded(child: _zona("TRIBINA A", AppColors.tealBg)),
              const SizedBox(width: 8),
              Expanded(child: _zona("PARTER", AppColors.pinkBg)),
              const SizedBox(width: 8),
              Expanded(child: _zona("VIP", AppColors.primaryLightBg)),
            ]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _legend(AppColors.primary, "VIP"),
              const SizedBox(width: 12),
              _legend(AppColors.pink, "Parter"),
              const SizedBox(width: 12),
              _legend(AppColors.teal, "Tribina"),
              const SizedBox(width: 12),
              _legend(AppColors.border, "Rasprodato"),
            ]),
          ]),
        ),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 20),
          child: Align(alignment: Alignment.centerLeft, child: Text("Tipovi karata", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)))),
        Expanded(child: _tipovi.isEmpty ? const EmptyHint(title: "Nema dostupnih karata")
          : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            itemCount: _tipovi.length,
            itemBuilder: (_, i) => _tipRow(_tipovi[i]),
          )),
        if (_total > 0) Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          decoration: const BoxDecoration(color: AppColors.brandBlack),
          child: SafeArea(top: false, child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("UKUPNO ($_ukupnoKarata KARTA)", style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
              const SizedBox(height: 4),
              Text(Formatters.money(_total), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            ])),
            ElevatedButton(
              onPressed: _ukupnoKarata > 0 ? _proceed : null,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Text("Nastaviti", style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ]),
            ),
          ])),
        ),
      ]),
    );
  }

  Widget _zona(String label, Color bg) => Container(
    height: 60,
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
    alignment: Alignment.center,
    child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textDark, letterSpacing: 0.4)),
  );

  Widget _legend(Color c, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
    const SizedBox(width: 4),
    Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
  ]);

  Widget _tipRow(TipKarte t) {
    final qty = _kolicine[t.id] ?? 0;
    final dist = t.dostupno;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: qty > 0 ? AppColors.primary : AppColors.border, width: qty > 0 ? 1.5 : 1)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.naziv, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          if (t.opis != null) Text(t.opis!, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 4),
          Text("${Formatters.money(t.cijena)} · $dist dostupno", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        ])),
        _stepper(t.id, qty, dist),
      ]),
    );
  }

  Widget _stepper(int id, int qty, int max) => Container(
    decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(20)),
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton(icon: const Icon(Icons.remove, size: 16), onPressed: qty == 0 ? null : () => setState(() => _kolicine[id] = qty - 1)),
      SizedBox(width: 24, child: Text("$qty", textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800))),
      IconButton(icon: const Icon(Icons.add, size: 16, color: AppColors.primary), onPressed: qty >= max || qty >= 10 ? null : () => setState(() => _kolicine[id] = qty + 1)),
    ]),
  );

  void _proceed() {
    final stavke = <Map<String, dynamic>>[];
    _kolicine.forEach((id, qty) {
      if (qty > 0) stavke.add({"tipKarteId": id, "kolicina": qty});
    });
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => CheckoutScreen(dogadjaj: widget.dogadjaj, stavke: stavke, tipovi: _tipovi, kolicine: _kolicine)));
  }
}
