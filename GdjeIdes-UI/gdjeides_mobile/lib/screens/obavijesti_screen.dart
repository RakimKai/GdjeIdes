import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class ObavijestiScreen extends StatefulWidget {
  const ObavijestiScreen({super.key});
  @override
  State<ObavijestiScreen> createState() => _ObavijestiScreenState();
}

class _ObavijestiScreenState extends State<ObavijestiScreen> {
  List<Obavijest> _data = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final r = await Api.get("obavijesti", {"PageSize": 100});
      if (!mounted) return;
      setState(() {
        _data = ((r['results'] ?? []) as List).map((e) => Obavijest.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _markAll() async {
    try {
      await Api.put("obavijesti/sve-procitano");
      _load();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final danas = _data.where((o) => DateTime.now().difference(o.datumKreiranja).inDays == 0).toList();
    final jucer = _data.where((o) => DateTime.now().difference(o.datumKreiranja).inDays == 1).toList();
    final sedmica = _data.where((o) {
      final d = DateTime.now().difference(o.datumKreiranja).inDays;
      return d >= 2 && d <= 7;
    }).toList();
    final ostalo = _data.where((o) => DateTime.now().difference(o.datumKreiranja).inDays > 7).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark,
        title: const Text("Obavještenja", style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [TextButton(onPressed: _markAll, child: const Text("Sve pročitano", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)))],
      ),
      body: _loading ? const AppLoading()
        : _data.isEmpty ? const EmptyHint(title: "Nema obavijesti", icon: Icons.notifications_off_outlined)
        : ListView(children: [
          if (danas.isNotEmpty) ..._group("Danas", danas),
          if (jucer.isNotEmpty) ..._group("Jučer", jucer),
          if (sedmica.isNotEmpty) ..._group("Ova sedmica", sedmica),
          if (ostalo.isNotEmpty) ..._group("Starije", ostalo),
        ]),
    );
  }

  List<Widget> _group(String title, List<Obavijest> items) => [
    Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Text(title.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5))),
    Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(children: items.map((o) => _row(o)).toList()),
    ),
  ];

  Widget _row(Obavijest o) {
    final (ic, c, bg) = _iconForTip(o.tip);
    return InkWell(
      onTap: () async { try { await Api.put("obavijesti/${o.id}/procitano"); _load(); } catch (_) {} },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.borderLight))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(ic, color: c, size: 18)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(o.naslov, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            if (o.poruka != null) Text(o.poruka!, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            const SizedBox(height: 2),
            Text(Formatters.fromNow(o.datumKreiranja), style: const TextStyle(color: AppColors.textFaint, fontSize: 11)),
          ])),
          if (!o.isRead) Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
        ]),
      ),
    );
  }

  (IconData, Color, Color) _iconForTip(String tip) {
    switch (tip) {
      case "NoviDogadjaj": return (Icons.event_rounded, AppColors.primary, AppColors.primaryLightBg);
      case "PotvrdenaNarudzba": return (Icons.check_circle_rounded, AppColors.success, AppColors.successBg);
      case "Podsjetnik": return (Icons.alarm_rounded, AppColors.warning, AppColors.warningBg);
      case "CijenaSpustena": return (Icons.local_offer_rounded, AppColors.teal, AppColors.tealBg);
      case "NoviPratitelj": return (Icons.person_add_rounded, AppColors.pink, AppColors.pinkBg);
      case "LajkRecenzije": return (Icons.favorite_rounded, AppColors.pink, AppColors.pinkBg);
      default: return (Icons.notifications_rounded, AppColors.textMuted, AppColors.borderLight);
    }
  }
}
