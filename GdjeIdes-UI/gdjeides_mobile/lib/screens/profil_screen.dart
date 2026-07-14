import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/login_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/bottom_nav.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});
  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  int _brojKarata = 0;
  double _potroseno = 0;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final r = await Api.get("narudzbe/moje", {"PageSize": 200});
      final items = (r['results'] as List?) ?? [];
      int karte = 0;
      double iznos = 0;
      for (final n in items) {
        if (n['status'] != 'Paid') continue;
        iznos += ((n['ukupanIznos'] as num?)?.toDouble() ?? 0);
        for (final s in ((n['stavke'] as List?) ?? [])) {
          karte += ((s['kolicina'] as num?)?.toInt() ?? 0);
        }
      }
      if (!mounted) return;
      setState(() { _brojKarata = karte; _potroseno = iznos; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  String get _initials {
    final full = (Authorization.fullName ?? "").trim();
    if (full.isEmpty) return "?";
    final parts = full.split(RegExp(r"\s+"));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts.last[0]).toUpperCase();
  }

  void _urediProfil() {
    final imeCtrl = TextEditingController(text: Authorization.fullName ?? "");
    String? err;
    bool busy = false;
    showDialog(context: context, builder: (dctx) => StatefulBuilder(builder: (dctx, setSt) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: const Text("Uredi profil", style: TextStyle(fontWeight: FontWeight.w800)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: imeCtrl, decoration: const InputDecoration(labelText: "Ime i prezime")),
        if (err != null) Padding(padding: const EdgeInsets.only(top: 10),
          child: Text(err!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600, fontSize: 13))),
      ]),
      actions: [
        TextButton(onPressed: busy ? null : () => Navigator.pop(dctx), child: const Text("Otkaži")),
        ElevatedButton(onPressed: busy ? null : () async {
          final ime = imeCtrl.text.trim();
          if (ime.isEmpty) { setSt(() => err = "Unesite ime i prezime"); return; }
          final parts = ime.split(RegExp(r"\s+"));
          setSt(() { err = null; busy = true; });
          try {
            await Api.put("korisnici/${Authorization.id}", {
              "ime": parts.isNotEmpty ? parts.first : ime,
              "prezime": parts.length > 1 ? parts.sublist(1).join(" ") : "",
              "email": Authorization.email,
            });
            Authorization.fullName = ime;
            if (!dctx.mounted) return;
            Navigator.pop(dctx);
            if (!mounted) return;
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profil ažuriran")));
          } catch (e) {
            setSt(() { err = e.toString().replaceAll("Exception: ", ""); busy = false; });
          }
        }, child: Text(busy ? "…" : "Spremi")),
      ],
    )));
  }

  void _promijeniLozinku() {
    final staraCtrl = TextEditingController();
    final novaCtrl = TextEditingController();
    final potvrdaCtrl = TextEditingController();
    String? err;
    bool busy = false;
    showDialog(context: context, builder: (dctx) => StatefulBuilder(builder: (dctx, setSt) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: const Text("Promjena lozinke", style: TextStyle(fontWeight: FontWeight.w800)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: staraCtrl, obscureText: true, decoration: const InputDecoration(labelText: "Stara lozinka")),
        const SizedBox(height: 8),
        TextField(controller: novaCtrl, obscureText: true, decoration: const InputDecoration(labelText: "Nova lozinka")),
        const SizedBox(height: 8),
        TextField(controller: potvrdaCtrl, obscureText: true, decoration: const InputDecoration(labelText: "Potvrdi novu")),
        if (err != null) Padding(padding: const EdgeInsets.only(top: 10),
          child: Text(err!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600, fontSize: 13))),
      ]),
      actions: [
        TextButton(onPressed: busy ? null : () => Navigator.pop(dctx), child: const Text("Otkaži")),
        ElevatedButton(onPressed: busy ? null : () async {
          if (staraCtrl.text.isEmpty) { setSt(() => err = "Unesite staru lozinku"); return; }
          if (novaCtrl.text.length < 6) { setSt(() => err = "Nova lozinka mora imati najmanje 6 karaktera"); return; }
          if (novaCtrl.text != potvrdaCtrl.text) { setSt(() => err = "Nova i potvrda se ne poklapaju"); return; }
          setSt(() { err = null; busy = true; });
          try {
            await Api.post("korisnici/${Authorization.id}/promijeni-lozinku", {
              "staraLozinka": staraCtrl.text,
              "novaLozinka": novaCtrl.text,
              "novaLozinkaPotvrda": potvrdaCtrl.text,
            });
            if (!dctx.mounted) return;
            Navigator.pop(dctx);
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lozinka promijenjena")));
          } catch (e) {
            setSt(() { err = e.toString().replaceAll("Exception: ", ""); busy = false; });
          }
        }, child: Text(busy ? "…" : "Spremi")),
      ],
    )));
  }

  @override
  Widget build(BuildContext context) {
    return MobileShell(
      index: 4,
      child: ListView(children: [
        const SizedBox(height: 24),
        Center(child: Column(children: [
          CircleAvatar(radius: 40, backgroundColor: AppColors.primaryLightBg,
            child: Text(_initials,
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 28))),
          const SizedBox(height: 12),
          Text(Authorization.fullName ?? "Korisnik", style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
          Text(Authorization.email ?? "", style: const TextStyle(color: AppColors.textMuted)),
        ])),
        const SizedBox(height: 20),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Expanded(child: _statCard("Kupljenih karata", _loading ? "…" : "$_brojKarata", Icons.confirmation_number_outlined, AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(child: _statCard("Potrošeno", _loading ? "…" : "${_potroseno.toStringAsFixed(2)} KM", Icons.payments_outlined, AppColors.success)),
          ])),
        const SizedBox(height: 8),
        _section("Moj nalog", [
          _item(Icons.person_outline, "Uredi profil", onTap: _urediProfil),
          _item(Icons.lock_outline_rounded, "Promjena lozinke", onTap: _promijeniLozinku, isLast: true),
        ]),
        Padding(padding: const EdgeInsets.all(20),
          child: OutlinedButton.icon(
            onPressed: () {
              Authorization.clear();
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
            },
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            label: const Text("Odjavi se", style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.dangerBg), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          )),
        const SizedBox(height: 30),
      ]),
    );
  }

  Widget _statCard(String label, String value, IconData ic, Color c) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: c.withValues(alpha: 0.12), shape: BoxShape.circle),
        child: Icon(ic, size: 18, color: c)),
      const SizedBox(height: 10),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
      Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
    ]),
  );

  Widget _section(String title, List<Widget> children) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Text(title.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5))),
    Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(children: children),
    ),
  ]);

  Widget _item(IconData ic, String label, {VoidCallback? onTap, bool isLast = false}) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.borderLight))),
      child: Row(children: [
        Icon(ic, size: 20, color: AppColors.textMuted),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
        const Icon(Icons.chevron_right_rounded, color: AppColors.textFaint),
      ]),
    ),
  );
}
