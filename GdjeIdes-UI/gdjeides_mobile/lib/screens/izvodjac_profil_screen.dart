import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/event_card.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class IzvodjacProfilScreen extends StatefulWidget {
  final Izvodjac izvodjac;
  const IzvodjacProfilScreen({super.key, required this.izvodjac});
  @override
  State<IzvodjacProfilScreen> createState() => _IzvodjacProfilScreenState();
}

class _IzvodjacProfilScreenState extends State<IzvodjacProfilScreen> {
  List<Dogadjaj> _dogadjaji = [];
  bool _loading = true;
  bool _pratim = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final r = await Api.get("izvodjaci/${widget.izvodjac.id}/dogadjaji");
      if (!mounted) return;
      setState(() { _dogadjaji = (r as List).map((e) => Dogadjaj.fromJson(e)).toList(); _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
    try {
      final p = await Api.get("pratitelji/izvodjac/${widget.izvodjac.id}/pratim");
      if (!mounted) return;
      if (p is Map && p['pratim'] != null) setState(() => _pratim = p['pratim'] == true);
    } catch (_) {}
  }

  Future<void> _toggle() async {
    try {
      if (_pratim) await Api.delete("izvodjaci/${widget.izvodjac.id}/prati");
      else await Api.post("izvodjaci/${widget.izvodjac.id}/prati");
      setState(() => _pratim = !_pratim);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final iz = widget.izvodjac;
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          backgroundColor: AppColors.brandBlack, foregroundColor: Colors.white,
          expandedHeight: 280, pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              const PosterPlaceholder(color: AppColors.brandBlack, radius: BorderRadius.zero),
              Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.brandBlack.withValues(alpha: 0.9)]))),
              Positioned(left: 24, bottom: 20, right: 24,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  const Text("IZVOĐAČ", style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  const SizedBox(height: 4),
                  Text(iz.ime, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                  Text(iz.zanr ?? "—", style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ])),
            ]),
          ),
        ),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              ElevatedButton.icon(
                onPressed: _toggle,
                icon: Icon(_pratim ? Icons.check_rounded : Icons.add_rounded, size: 16),
                label: Text(_pratim ? "Praćen" : "Pratiti"),
                style: ElevatedButton.styleFrom(backgroundColor: _pratim ? AppColors.borderLight : AppColors.primary, foregroundColor: _pratim ? AppColors.textDark : Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 0),
              ),
              const SizedBox(width: 16),
              _stat("PRATI", _kFormat(iz.brojPratitelja)),
              const SizedBox(width: 16),
              _stat("DOGAĐAJI", "${_dogadjaji.length}"),
              const SizedBox(width: 16),
              _stat("OCJENA", iz.prosjecnaOcjena > 0 ? iz.prosjecnaOcjena.toStringAsFixed(1) : "—"),
            ]),
            const SizedBox(height: 24),
            const Text("O izvođaču", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 4),
            Text(iz.biografija ?? "Nema biografije.", style: const TextStyle(color: AppColors.textDark, height: 1.6)),
            const SizedBox(height: 16),
            if (iz.instagramUrl != null || iz.youTubeUrl != null || iz.spotifyUrl != null)
              Wrap(spacing: 8, children: [
                if (iz.instagramUrl != null) _social(Icons.camera_alt_outlined, "Instagram", iz.instagramUrl!),
                if (iz.youTubeUrl != null) _social(Icons.play_circle_outline, "YouTube", iz.youTubeUrl!),
                if (iz.spotifyUrl != null) _social(Icons.music_note_outlined, "Spotify", iz.spotifyUrl!),
              ]),
            const SizedBox(height: 24),
            const Text("Predstojeći događaji", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 10),
            SizedBox(height: 260, child: _loading ? const AppLoading() : _dogadjaji.isEmpty
              ? const EmptyHint(title: "Nema predstojećih")
              : ListView.builder(scrollDirection: Axis.horizontal, itemCount: _dogadjaji.length,
                  itemBuilder: (_, i) => EventTallCard(d: _dogadjaji[i], colorIndex: i))),
          ]),
        )),
      ]),
    );
  }

  Widget _social(IconData icon, String label, String url) => InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: () async {
      final uri = Uri.tryParse(url);
      if (uri != null && await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: AppColors.primaryLightBg, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12)),
      ]),
    ),
  );

  Widget _stat(String l, String v) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(v, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
    Text(l, style: const TextStyle(fontSize: 9, color: AppColors.textMuted, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
  ]);

  String _kFormat(int n) {
    if (n >= 1000) return "${(n / 1000).toStringAsFixed(0)}K";
    return n.toString();
  }
}
