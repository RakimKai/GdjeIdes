import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/potvrda_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class CheckoutScreen extends StatefulWidget {
  final Dogadjaj dogadjaj;
  final List<Map<String, dynamic>> stavke;
  final List<TipKarte> tipovi;
  final Map<int, int> kolicine;
  const CheckoutScreen({super.key, required this.dogadjaj, required this.stavke, required this.tipovi, required this.kolicine});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _kartica = TextEditingController(text: "4242 4242 4242 4242");
  final _rok = TextEditingController(text: "12 / 28");
  final _cvv = TextEditingController(text: "123");
  final _promo = TextEditingController();
  bool _processing = false;
  int _kartic = 0; // 0 = postojeca, 1 = nova
  double _popust = 0;
  bool _promoValidating = false;

  double get _medjuzbir => widget.tipovi.fold(0.0, (s, t) => s + (widget.kolicine[t.id] ?? 0) * t.cijena);
  double get _naknada => (_medjuzbir * 0.05);
  double get _ukupno => _medjuzbir + _naknada - _popust;

  Future<void> _primijeniPromo() async {
    final kod = _promo.text.trim();
    if (kod.isEmpty) return;
    setState(() => _promoValidating = true);
    try {
      final r = await Api.get("narudzbe/validiraj-promo", {"kod": kod, "iznos": _medjuzbir});
      if (!mounted) return;
      final vazeci = r is Map && r['vazeci'] == true;
      final poruka = r is Map ? (r['poruka']?.toString() ?? '') : '';
      if (vazeci) {
        setState(() => _popust = ((r['popust'] as num?)?.toDouble() ?? 0));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
          "Popust primijenjen: -${_popust.toStringAsFixed(2)} KM")));
      } else {
        setState(() => _popust = 0);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
          poruka.isEmpty ? "Nevažeći promo kod" : poruka)));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
    } finally {
      if (mounted) setState(() => _promoValidating = false);
    }
  }

  Future<void> _placa() async {
    setState(() => _processing = true);
    try {
      // 1. Kreiraj narudžbu (status Pending)
      final data = await Api.post("narudzbe", {
        "stavke": widget.stavke,
        "promoKod": _promo.text.trim().isEmpty ? null : _promo.text.trim(),
      });
      final narudzba = Narudzba.fromJson(data);

      // 2. Pokušaj Stripe checkout session
      Map<String, dynamic>? checkout;
      try {
        checkout = await Api.post("stripe/create-checkout-session", {
          "narudzbaId": narudzba.id,
          "successUrl": "https://example.com/success?session_id={CHECKOUT_SESSION_ID}",
          "cancelUrl": "https://example.com/cancel",
        });
      } catch (_) {
        // Stripe nije konfiguriran → fallback simulacija plaćanja
      }

      if (checkout != null && checkout['url'] != null) {
        // Otvori Stripe Checkout u browseru
        final url = Uri.parse(checkout['url']);
        await launchUrl(url, mode: LaunchMode.externalApplication);

        // Pollaj status sesije
        if (!mounted) return;
        await _pollSession(checkout['sessionId'], narudzba.id);
      } else {
        // Demo fallback: simuliraj plaćanje (vlasnik narudžbe)
        await Api.post("narudzbe/${narudzba.id}/simuliraj-placanje");
        await _goToPotvrda(narudzba.id);
      }
    } catch (e) {
      setState(() => _processing = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
    }
  }

  Future<void> _pollSession(String sessionId, int narudzbaId) async {
    if (!mounted) return;
    showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      content: const Padding(padding: EdgeInsets.all(16),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2.5)),
          SizedBox(width: 16),
          Expanded(child: Text("Čekam potvrdu plaćanja od Stripe-a...")),
        ])),
    ));
    for (var i = 0; i < 60; i++) {
      await Future.delayed(const Duration(seconds: 2));
      try {
        final status = await Api.get("stripe/session/$sessionId");
        if (status['paymentStatus'] == 'paid' || status['status'] == 'complete') {
          if (mounted) Navigator.pop(context);
          await _goToPotvrda(narudzbaId);
          return;
        }
      } catch (_) {}
    }
    if (mounted) {
      Navigator.pop(context);
      setState(() => _processing = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Plaćanje nije potvrđeno. Pokušajte ponovo.")));
    }
  }

  Future<void> _goToPotvrda(int narudzbaId) async {
    final placeno = await Api.get("narudzbe/$narudzbaId");
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => PotvrdaScreen(narudzba: Narudzba.fromJson(placeno))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark, title: const Text("Plaćanje", style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(children: [
        Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            PosterPlaceholder(width: 50, height: 50, color: AppColors.brandBlack, radius: BorderRadius.circular(10)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.dogadjaj.naziv, style: const TextStyle(fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text("${Formatters.dateShort(widget.dogadjaj.datum)}, ${widget.dogadjaj.mjesto?.grad ?? ""}", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              const SizedBox(height: 2),
              Text(widget.tipovi.where((t) => (widget.kolicine[t.id] ?? 0) > 0)
                .map((t) => "${widget.kolicine[t.id]} × ${t.naziv}").join(", "),
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12)),
            ])),
          ]),
        ),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text("Način plaćanja", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        const SizedBox(height: 12),
        _saved(),
        _newCard(),
        Padding(padding: const EdgeInsets.all(20),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _promo,
              decoration: InputDecoration(hintText: "Promo kod",
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary)),
              ),
            )),
            const SizedBox(width: 8),
            SizedBox(height: 50, child: OutlinedButton(
              onPressed: _promoValidating ? null : _primijeniPromo,
              style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: _promoValidating
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                : const Text("Primijeni"))),
          ])),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            _row("Međuzbir", Formatters.money(_medjuzbir)),
            const SizedBox(height: 6),
            _row("Naknada za uslugu", Formatters.money(_naknada)),
            if (_popust > 0) ...[
              const SizedBox(height: 6),
              _row("Promo popust", "-${Formatters.money(_popust)}"),
            ],
            const SizedBox(height: 8),
            const Divider(color: AppColors.border),
            const SizedBox(height: 4),
            _row("Ukupno", Formatters.money(_ukupno), bold: true, large: true),
          ]),
        ),
        const SizedBox(height: 20),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
          child: PrimaryBtn(label: "Platiti ${Formatters.money(_ukupno)}", loading: _processing, onTap: _placa, icon: Icons.lock_outline)),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _saved() => Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    child: InkWell(
      onTap: () => setState(() => _kartic = 0),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kartic == 0 ? AppColors.primary : AppColors.border, width: _kartic == 0 ? 1.5 : 1)),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.primaryLightBg, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.credit_card_rounded, color: AppColors.primary, size: 18)),
          const SizedBox(width: 10),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Visa •••• 4242", style: TextStyle(fontWeight: FontWeight.w700)),
            Text("Istek 04/28", style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ])),
          Container(width: 18, height: 18,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _kartic == 0 ? AppColors.primary : AppColors.border, width: 2)),
            child: _kartic == 0 ? const Center(child: Icon(Icons.check_rounded, size: 12, color: AppColors.primary)) : null),
        ]),
      ),
    ));

  Widget _newCard() => Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    child: InkWell(onTap: () => setState(() => _kartic = 1),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kartic == 1 ? AppColors.primary : AppColors.border, width: _kartic == 1 ? 1.5 : 1)),
        child: Column(children: [
          Row(children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.borderLight, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.add_card_outlined, size: 18)),
            const SizedBox(width: 10),
            const Expanded(child: Text("Nova kartica", style: TextStyle(fontWeight: FontWeight.w700))),
            Container(width: 18, height: 18,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _kartic == 1 ? AppColors.primary : AppColors.border, width: 2)),
              child: _kartic == 1 ? const Center(child: Icon(Icons.check_rounded, size: 12, color: AppColors.primary)) : null),
          ]),
          if (_kartic == 1) Padding(padding: const EdgeInsets.only(top: 12),
            child: Column(children: [
              TextField(controller: _kartica, decoration: const InputDecoration(hintText: "1234 5678 9012 3456", border: UnderlineInputBorder())),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(child: TextField(controller: _rok, decoration: const InputDecoration(hintText: "MM / GG", border: UnderlineInputBorder()))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: _cvv, decoration: const InputDecoration(hintText: "CVV", border: UnderlineInputBorder()))),
              ]),
            ])),
        ]),
      ),
    ));

  Widget _row(String l, String v, {bool bold = false, bool large = false}) => Row(children: [
    Expanded(child: Text(l, style: TextStyle(color: bold ? AppColors.textDark : AppColors.textMuted, fontSize: 14, fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
    Text(v, style: TextStyle(fontWeight: FontWeight.w800, fontSize: large ? 18 : 14, color: AppColors.textDark)),
  ]);
}
