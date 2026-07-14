import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/event_card.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class OrganizatorProfilScreen extends StatefulWidget {
  final Organizator organizator;
  const OrganizatorProfilScreen({super.key, required this.organizator});
  @override
  State<OrganizatorProfilScreen> createState() => _OrganizatorProfilScreenState();
}

class _OrganizatorProfilScreenState extends State<OrganizatorProfilScreen> {
  List<Dogadjaj> _dogadjaji = [];
  bool _loading = true;
  bool _pratim = false;

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final r = await Api.get("organizatori/${widget.organizator.id}/dogadjaji");
      if (!mounted) return;
      setState(() { _dogadjaji = (r as List).map((e) => Dogadjaj.fromJson(e)).toList(); _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
    try {
      final p = await Api.get("pratitelji/organizator/${widget.organizator.id}/pratim");
      if (!mounted) return;
      if (p is Map && p['pratim'] != null) setState(() => _pratim = p['pratim'] == true);
    } catch (_) {}
  }

  Future<void> _kontakt() async {
    final o = widget.organizator;
    Uri? uri;
    if (o.kontaktEmail != null && o.kontaktEmail!.isNotEmpty) {
      uri = Uri(scheme: 'mailto', path: o.kontaktEmail);
    } else if (o.kontaktTelefon != null && o.kontaktTelefon!.isNotEmpty) {
      uri = Uri(scheme: 'tel', path: o.kontaktTelefon);
    }
    if (uri == null) return;
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
  Future<void> _toggle() async {
    try {
      if (_pratim) await Api.delete("organizatori/${widget.organizator.id}/prati");
      else await Api.post("organizatori/${widget.organizator.id}/prati");
      setState(() => _pratim = !_pratim);
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.organizator;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark, title: Text(o.naziv, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Center(child: CircleAvatar(radius: 40, backgroundColor: AppColors.primaryLightBg,
          child: Text(o.naziv.isEmpty ? "O" : o.naziv[0], style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 28)))),
        const SizedBox(height: 10),
        Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(o.naziv, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
          if (o.isVerifikovan) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.verified_rounded, color: AppColors.primary, size: 18)),
        ])),
        Center(child: Text(o.grad ?? "", style: const TextStyle(color: AppColors.textMuted))),
        const SizedBox(height: 8),
        Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 4, children: [
          if (o.isVerifikovan) Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: AppColors.primaryLightBg, borderRadius: BorderRadius.circular(20)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.verified_rounded, size: 12, color: AppColors.primary),
              SizedBox(width: 3),
              Text("Verifikovan", style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w800)),
            ]),
          ),
          if (o.isTopOrganizator) Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(20)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.emoji_events_rounded, size: 12, color: AppColors.amber),
              SizedBox(width: 3),
              Text("Top organizator", style: TextStyle(color: AppColors.amber, fontSize: 10, fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton(
            onPressed: _toggle,
            style: ElevatedButton.styleFrom(backgroundColor: _pratim ? AppColors.borderLight : AppColors.primary, foregroundColor: _pratim ? AppColors.textDark : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 0),
            child: Text(_pratim ? "Praćen" : "Pratiti", style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          if ((o.kontaktEmail?.isNotEmpty ?? false) || (o.kontaktTelefon?.isNotEmpty ?? false)) ...[
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: _kontakt,
              icon: const Icon(Icons.mail_outline_rounded, size: 16),
              label: const Text("Kontaktirati"),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _stat("Događaji", "${o.brojDogadjaja}"),
          _stat("Pratitelji", "${o.brojPratitelja}"),
          _stat("Ocjena", o.prosjecnaOcjena > 0 ? o.prosjecnaOcjena.toStringAsFixed(1) : "—"),
        ]),
        if (o.prosjecnaOcjena > 0) Padding(padding: const EdgeInsets.only(top: 6),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (j) =>
            Icon(j < o.prosjecnaOcjena.round() ? Icons.star_rounded : Icons.star_border_rounded,
              size: 18, color: AppColors.amber)))),
        const SizedBox(height: 24),
        const Text("Predstojeći događaji", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 10),
        SizedBox(height: 260, child: _loading ? const AppLoading() : _dogadjaji.isEmpty
          ? const EmptyHint(title: "Nema predstojećih")
          : ListView.builder(scrollDirection: Axis.horizontal, itemCount: _dogadjaji.length,
              itemBuilder: (_, i) => EventTallCard(d: _dogadjaji[i], colorIndex: i))),
      ]),
    );
  }
  Widget _stat(String l, String v) => Column(children: [
    Text(v, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
    Text(l, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
  ]);
}
