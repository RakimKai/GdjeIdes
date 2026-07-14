import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/izbor_karata_screen.dart';
import 'package:gdjeides_mobile/screens/lineup_screen.dart';
import 'package:gdjeides_mobile/screens/mjesto_profil_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class DetaljiScreen extends StatefulWidget {
  final Dogadjaj dogadjaj;
  const DetaljiScreen({super.key, required this.dogadjaj});
  @override
  State<DetaljiScreen> createState() => _DetaljiScreenState();
}

class _DetaljiScreenState extends State<DetaljiScreen> {
  Dogadjaj? _d;
  bool _loading = true;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _d = widget.dogadjaj;
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await Api.get("dogadjaji/${widget.dogadjaj.id}");
      if (!mounted) return;
      setState(() { _d = Dogadjaj.fromJson(r); _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _toggleFavorit() async {
    final d = _d ?? widget.dogadjaj;
    if (!Authorization.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Prijavite se za dodavanje u favorite")),
      );
      return;
    }
    try {
      final r = await Api.post("favoriti/toggle/${d.id}");
      if (!mounted) return;
      setState(() { d.jeFavorit = (r is Map && r['isFavorit'] == true); });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _d ?? widget.dogadjaj;
    final dana = d.datum.difference(DateTime.now()).inDays;
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          backgroundColor: AppColors.brandBlack,
          foregroundColor: Colors.white,
          expandedHeight: 320,
          pinned: true,
          leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => Navigator.pop(context)),
          actions: [
            IconButton(
              icon: Icon(
                d.jeFavorit ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: d.jeFavorit ? Colors.redAccent : Colors.white,
              ),
              onPressed: _toggleFavorit,
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(background: PosterPlaceholder(color: AppColors.brandBlack, height: 320, radius: BorderRadius.zero, imageUrl: d.posterPath)),
        ),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (d.kategorije.isNotEmpty) ...[
                Pill(label: d.kategorije.first.naziv.toUpperCase(), color: AppColors.textDark, bg: AppColors.borderLight),
                const SizedBox(width: 6),
              ],
              if (dana >= 0 && dana <= 7) Pill.trending(),
            ]),
            const SizedBox(height: 10),
            Text(d.naziv, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.event, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(Formatters.dateShort(d.datum), style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
              const SizedBox(width: 12),
              const Icon(Icons.access_time, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(Formatters.time(d.vrijeme), style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: PrimaryBtn(label: "Kupiti karte", icon: Icons.confirmation_number_outlined,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => IzborKarataScreen(dogadjaj: d))))),
              const SizedBox(width: 8),
              SizedBox(width: 52, height: 52, child: OutlinedButton(
                onPressed: _toggleFavorit,
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: EdgeInsets.zero),
                child: Icon(
                  d.jeFavorit ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: d.jeFavorit ? Colors.redAccent : AppColors.textDark,
                ),
              )),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              for (int i = 0; i < 4; i++) Padding(
                padding: const EdgeInsets.only(right: 16),
                child: GestureDetector(
                  onTap: () => setState(() => _tab = i),
                  child: Container(
                    padding: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _tab == i ? AppColors.primary : Colors.transparent, width: 2))),
                    child: Text(["O događaju","Izvođači","Lokacija","Recenzije"][i],
                      style: TextStyle(fontWeight: _tab == i ? FontWeight.w800 : FontWeight.w500, color: _tab == i ? AppColors.textDark : AppColors.textMuted)),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            _tabBody(d),
            const SizedBox(height: 32),
            _priceBar(d),
            const SizedBox(height: 32),
          ]),
        )),
      ]),
    );
  }

  Widget _tabBody(Dogadjaj d) {
    switch (_tab) {
      case 0: return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(d.opis ?? d.kratakOpis ?? "Nema opisa.", style: const TextStyle(color: AppColors.textDark, height: 1.6, fontSize: 14)),
        const SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 6, children: d.kategorije.map((k) => Pill(label: k.naziv, color: AppColors.textDark, bg: AppColors.borderLight)).toList()),
      ]);
      case 1: return TextButton.icon(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => LineupScreen(dogadjaj: d))),
        icon: const Icon(Icons.mic_outlined, color: AppColors.primary),
        label: const Text("Pogledaj lineup", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
      );
      case 2: return d.mjesto == null ? const Text("—") : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(d.mjesto!.naziv, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text("${d.mjesto!.adresa}, ${d.mjesto!.grad}", style: const TextStyle(color: AppColors.textMuted)),
        const SizedBox(height: 8),
        TextButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MjestoProfilScreen(mjesto: d.mjesto!))),
            icon: const Icon(Icons.map_outlined, color: AppColors.primary), label: const Text("Detalji mjesta")),
      ]);
      case 3: return Row(children: [
        const Icon(Icons.star_rounded, color: AppColors.amber),
        const SizedBox(width: 6),
        Text(d.brojOcjena > 0 ? "${d.prosjecnaOcjena.toStringAsFixed(2)}" : "Nema ocjena", style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(width: 6),
        Text("· ${d.brojOcjena} recenzija", style: const TextStyle(color: AppColors.textMuted)),
      ]);
    }
    return const SizedBox();
  }

  Widget _priceBar(Dogadjaj d) {
    final progres = d.brojProdanihKarata > 0 ? 0.85 : 0.2;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Text("RASPON CIJENA", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5))),
          Pill(label: "${(progres * 100).round()}% prodato", color: AppColors.amber, bg: AppColors.warningBg),
        ]),
        const SizedBox(height: 6),
        Text(d.rasponCijena, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}
