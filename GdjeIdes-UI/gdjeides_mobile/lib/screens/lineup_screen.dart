import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/izvodjac_profil_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class LineupScreen extends StatefulWidget {
  final Dogadjaj dogadjaj;
  const LineupScreen({super.key, required this.dogadjaj});
  @override
  State<LineupScreen> createState() => _LineupScreenState();
}

class _LineupScreenState extends State<LineupScreen> {
  List<Izvodjac> _izvodjaci = [];
  bool _loading = true;
  String _tab = "Sve scene";

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final r = await Api.get("dogadjaji/${widget.dogadjaj.id}/izvodjaci");
      if (!mounted) return;
      setState(() { _izvodjaci = (r as List).map((e) => Izvodjac.fromJson(e)).toList(); _loading = false; });
    } catch (_) {
      // fallback: koristi iz dogadjaj kao embedded
      setState(() { _izvodjaci = widget.dogadjaj.izvodjaci; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark, title: const Text("Izvođači", style: TextStyle(fontWeight: FontWeight.w800))),
      body: _loading ? const AppLoading() : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("DOGAĐAJ", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5)),
            const SizedBox(height: 2),
            Text(widget.dogadjaj.naziv, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ])),
        SizedBox(height: 40, child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: ["Sve scene", "Glavna", "Akustična", "Klupska"].map((t) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _tab = t),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: _tab == t ? AppColors.primary : Colors.white, borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _tab == t ? AppColors.primary : AppColors.border)),
                child: Text(t, style: TextStyle(color: _tab == t ? Colors.white : AppColors.textDark, fontWeight: FontWeight.w600, fontSize: 12)),
              ),
            ),
          )).toList(),
        )),
        Expanded(child: _izvodjaci.isEmpty ? const EmptyHint(title: "Nema izvođača")
          : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _izvodjaci.length,
            itemBuilder: (_, i) {
              final iz = _izvodjaci[i];
              final c = AppColors.posterColors[(i + 1) % AppColors.posterColors.length];
              return InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => IzvodjacProfilScreen(izvodjac: iz))),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    CircleAvatar(radius: 24, backgroundColor: c,
                      child: c.computeLuminance() < 0.5 ? const Icon(Icons.music_note, color: Colors.white, size: 18) : Text(iz.ime.isEmpty ? "?" : iz.ime[0], style: const TextStyle(fontWeight: FontWeight.w800))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text(iz.ime, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(iz.zanr ?? "—", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    ])),
                    OutlinedButton(
                      onPressed: () => _prati(iz),
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary, side: const BorderSide(color: AppColors.primary), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                      child: const Text("Prati", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ]),
                ),
              );
            },
          )),
      ]),
    );
  }

  Future<void> _prati(Izvodjac iz) async {
    try {
      await Api.post("izvodjaci/${iz.id}/prati");
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sada pratite ${iz.ime}")));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}
