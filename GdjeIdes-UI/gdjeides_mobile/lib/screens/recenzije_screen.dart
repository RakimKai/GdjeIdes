import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/komentari_sheet.dart';
import 'package:gdjeides_mobile/screens/nova_recenzija_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/bottom_nav.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class RecenzijeScreen extends StatefulWidget {
  const RecenzijeScreen({super.key});
  @override
  State<RecenzijeScreen> createState() => _RecenzijeScreenState();
}

class _RecenzijeScreenState extends State<RecenzijeScreen> with SingleTickerProviderStateMixin {
  late TabController _tc;
  List<Recenzija> _data = [];
  bool _loading = true;
  int _tab = 1;

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 3, vsync: this, initialIndex: 1);
    _tc.addListener(() {
      if (!_tc.indexIsChanging) {
        setState(() => _tab = _tc.index);
        _load();
      }
    });
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final path = ["recenzije/praceni", "recenzije/trending", "recenzije/za-vas"][_tab];
      final r = await Api.get(path, {"PageSize": 30, "IncludeKorisnik": true, "IncludeDogadjaj": true});
      if (!mounted) return;
      setState(() {
        _data = ((r['results'] ?? r) as List).map((e) => Recenzija.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return MobileShell(
      index: 3,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () async {
          final res = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const NovaRecenzijaScreen()),
          );
          if (res == true) _load();
        },
        child: const Icon(Icons.rate_review_outlined),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text("Recenzije", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TabBar(
            controller: _tc,
            indicatorColor: AppColors.primary,
            indicatorWeight: 2.5,
            labelColor: AppColors.textDark, unselectedLabelColor: AppColors.textMuted,
            labelStyle: const TextStyle(fontWeight: FontWeight.w800),
            tabs: const [Tab(text: "Praćeni"), Tab(text: "U trendu"), Tab(text: "Za Vas")],
          )),
        Expanded(child: _loading ? const AppLoading() :
          _data.isEmpty ? const EmptyHint(title: "Nema recenzija") :
          ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _data.length,
            itemBuilder: (_, i) => _card(_data[i], i),
          )),
      ]),
      // Floating button for new review handled by parent if needed
    );
  }

  Widget _card(Recenzija r, int i) {
    final c = AppColors.posterColors[(i + 1) % AppColors.posterColors.length];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(radius: 20, backgroundColor: c,
            child: c.computeLuminance() < 0.5
                ? const Icon(Icons.person, color: Colors.white, size: 16)
                : Text((r.korisnik?.ime ?? "?").substring(0, 1), style: const TextStyle(fontWeight: FontWeight.w800))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("${r.korisnik?.ime ?? ""} ${(r.korisnik?.prezime.isNotEmpty ?? false) ? r.korisnik!.prezime.substring(0, 1) : ""}.", style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(Formatters.fromNow(r.datumKreiranja), style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ])),
        ]),
        const SizedBox(height: 8),
        if (r.dogadjaj != null) Text("${r.dogadjaj!.naziv} — ${r.dogadjaj!.mjesto?.grad ?? ""}", style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.primary)),
        const SizedBox(height: 4),
        Row(children: List.generate(5, (j) => Icon(j < r.ocjena ? Icons.star_rounded : Icons.star_border_rounded, size: 16, color: AppColors.amber))),
        if (r.tekst != null && r.tekst!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(r.tekst!, style: const TextStyle(color: AppColors.textDark, height: 1.5, fontSize: 13)),
        ],
        if (r.fotografijeUrls.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(height: 80, child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: r.fotografijeUrls.take(4).length,
            itemBuilder: (_, k) {
              final url = r.fotografijeUrls[k];
              return Padding(padding: const EdgeInsets.only(right: 6),
                child: ClipRRect(borderRadius: BorderRadius.circular(8),
                  child: _reviewPhoto(url)));
            },
          )),
        ],
        const SizedBox(height: 10),
        Row(children: [
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => _lajk(r),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(children: [
                Icon(r.jeLajkovana ? Icons.favorite : Icons.favorite_border,
                  size: 16, color: r.jeLajkovana ? AppColors.pink : AppColors.textMuted),
                const SizedBox(width: 4),
                Text("${r.brojLajkova}",
                  style: TextStyle(color: r.jeLajkovana ? AppColors.pink : AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => _openKomentari(r),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(children: [
                const Icon(Icons.mode_comment_outlined, size: 16, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text("${r.brojKomentara}", style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _reviewPhoto(String url) {
    if (url.startsWith("data:image")) {
      try {
        final bytes = base64Decode(url.split(",").last);
        return Image.memory(bytes, width: 80, height: 80, fit: BoxFit.cover);
      } catch (_) {}
    }
    if (url.startsWith("http")) {
      return Image.network(url, width: 80, height: 80, fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(width: 80, height: 80, color: AppColors.borderLight));
    }
    return Container(width: 80, height: 80, color: AppColors.borderLight,
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, color: AppColors.textMuted));
  }

  Future<void> _lajk(Recenzija r) async {
    try {
      final res = await Api.post("recenzije/${r.id}/lajkaj");
      if (!mounted) return;
      if (res is Map) {
        setState(() {
          r.jeLajkovana = res['jeLajkovana'] ?? !r.jeLajkovana;
          r.brojLajkova = res['brojLajkova'] ?? r.brojLajkova;
        });
      } else {
        setState(() {
          r.jeLajkovana = !r.jeLajkovana;
          r.brojLajkova += r.jeLajkovana ? 1 : -1;
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _openKomentari(Recenzija r) async {
    final n = await showKomentariSheet(context, r.id, r.brojKomentara);
    if (n != null && mounted) {
      setState(() => r.brojKomentara = n);
    }
  }
}
