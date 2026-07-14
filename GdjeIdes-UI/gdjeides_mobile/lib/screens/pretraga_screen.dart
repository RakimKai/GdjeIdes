import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/izvodjac_profil_screen.dart';
import 'package:gdjeides_mobile/screens/mjesto_profil_screen.dart';
import 'package:gdjeides_mobile/screens/rezultati_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/bottom_nav.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class PretragaScreen extends StatefulWidget {
  const PretragaScreen({super.key});
  @override
  State<PretragaScreen> createState() => _PretragaScreenState();
}

class _PretragaScreenState extends State<PretragaScreen> {
  List<Kategorija> _kategorije = [];
  List<Izvodjac> _izvodjaci = [];
  List<Mjesto> _mjesta = [];
  bool _loading = true;
  final _search = TextEditingController();

  static const _katIkone = {
    "Muzika": Icons.music_note_rounded,
    "Koncerti": Icons.music_note_rounded,
    "Sport": Icons.sports_soccer_rounded,
    "Pozorište": Icons.theater_comedy_rounded,
    "Festivali": Icons.festival_rounded,
    "Komedija": Icons.sentiment_very_satisfied_rounded,
    "Konferencije": Icons.groups_rounded,
  };

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final k = await Api.get("kategorije", {"PageSize": 20});
      final i = await Api.get("izvodjaci/trending", {"count": 8});
      final m = await Api.get("mjesta", {"PageSize": 6});
      if (!mounted) return;
      setState(() {
        _kategorije = ((k['results'] ?? []) as List).map((e) => Kategorija.fromJson(e)).where((kat) => kat.parentId == null).toList();
        _izvodjaci = (i as List).map((e) => Izvodjac.fromJson(e)).toList();
        _mjesta = ((m['results'] ?? []) as List).map((e) => Mjesto.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return MobileShell(
      index: 1,
      child: _loading ? const AppLoading() : ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: "Tražite događaje, izvođače, mjesta...",
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.primary),
                  onPressed: () {
                    final v = _search.text.trim();
                    if (v.isEmpty) return;
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => RezultatiScreen(query: v)));
                  },
                ),
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
              ),
              onSubmitted: (v) {
                if (v.trim().isEmpty) return;
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => RezultatiScreen(query: v.trim())));
              },
            ),
          ),
          SectionTitle(title: "Popularne kategorije", action: "Sve", onAction: () {}),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.builder(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.0),
              itemCount: _kategorije.length,
              itemBuilder: (_, i) {
                final k = _kategorije[i];
                final ic = _katIkone[k.naziv] ?? Icons.event_rounded;
                final bg = AppColors.posterColors[(i + 1) % AppColors.posterColors.length];
                return GestureDetector(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RezultatiScreen(query: k.naziv, kategorijaId: k.id))),
                  child: Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                        child: Icon(ic, color: bg.computeLuminance() < 0.5 ? Colors.white : AppColors.textDark, size: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(k.naziv, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                );
              },
            ),
          ),
          SectionTitle(title: "Izvođači u trendu", action: "Sve", onAction: () {}),
          SizedBox(height: 110, child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _izvodjaci.length,
            itemBuilder: (_, i) {
              final iz = _izvodjaci[i];
              final c = AppColors.posterColors[(i + 1) % AppColors.posterColors.length];
              return GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => IzvodjacProfilScreen(izvodjac: iz))),
                child: Container(
                  width: 78, margin: const EdgeInsets.only(right: 10),
                  child: Column(children: [
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: c.computeLuminance() < 0.5
                        ? const Icon(Icons.music_note, color: Colors.white, size: 22)
                        : Text(iz.ime.isEmpty ? "?" : iz.ime[0], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22)),
                    ),
                    const SizedBox(height: 6),
                    Text(iz.ime, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                  ]),
                ),
              );
            },
          )),
          SectionTitle(title: "Popularna mjesta", action: "Sve", onAction: () {}),
          ..._mjesta.map((m) => InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MjestoProfilScreen(mjesto: m))),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                const Icon(Icons.place_outlined, color: AppColors.textMuted, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.naziv, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text("${m.grad} · kap. ${m.kapacitet}", style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                ])),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              ]),
            ),
          )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
