import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/screens/karte_screen.dart';
import 'package:gdjeides_mobile/screens/pocetna_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class PotvrdaScreen extends StatelessWidget {
  final Narudzba narudzba;
  const PotvrdaScreen({super.key, required this.narudzba});

  @override
  Widget build(BuildContext context) {
    final karte = narudzba.stavke.expand((s) => s.karte).toList();
    final prviQr = karte.isNotEmpty ? karte.first.qrKod : "";
    final stavka = narudzba.stavke.isNotEmpty ? narudzba.stavke.first : null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () =>
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const PocetnaScreen()), (r) => false)),
      ),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(width: 80, height: 80,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: const BoxDecoration(color: AppColors.primaryLightBg, shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 56),
          ).animate(),
          const Center(child: Text("Karte rezervirane!", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22))),
          const SizedBox(height: 6),
          const Center(child: Text("Vidimo se na koncertu. Karte su poslane\nna Vaš email.", textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted))),
          const SizedBox(height: 24),
          Container(padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              PosterPlaceholder(width: 60, height: 60, color: AppColors.brandBlack, radius: BorderRadius.circular(10)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(stavka?.tipKarte?.dogadjajId != null ? (stavka!.tipKarte!.naziv) : "Karta", style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(Formatters.date(narudzba.datumNarudzbe), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ])),
            ]),
          ),
          const SizedBox(height: 20),
          Center(child: _qrFake(prviQr)),
          const SizedBox(height: 8),
          Center(child: Text("ID: ${narudzba.brojNarudzbe}", style: const TextStyle(fontFamily: 'monospace', color: AppColors.textMuted, fontSize: 12))),
          const SizedBox(height: 4),
          if (karte.length > 1) Center(child: Text("${karte.length} karata · skrolaj za sve", style: const TextStyle(color: AppColors.textFaint, fontSize: 11))),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const KarteScreen()), (r) => false),
              icon: const Icon(Icons.wallet_outlined), label: const Text("U Wallet"),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandBlack, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
            )),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(
              onPressed: () => Share.share(
                "Idem na ${stavka?.tipKarte?.naziv ?? "događaj"}! Narudžba ${narudzba.brojNarudzbe} · ${Formatters.money(narudzba.ukupanIznos)}. Gdje Ideš?",
              ),
              icon: const Icon(Icons.share_outlined), label: const Text("Podijeli"),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.textDark, side: const BorderSide(color: AppColors.border), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            )),
          ]),
        ]),
      )),
    );
  }

  Widget _qrFake(String code) {
    if (code.isEmpty) {
      return Container(
        width: 200, height: 200,
        decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(14)),
        alignment: Alignment.center,
        child: const Text("QR nedostupan", style: TextStyle(color: AppColors.textMuted)),
      );
    }
    return Container(
      width: 220, height: 220,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(14)),
      child: QrImageView(
        data: code,
        version: QrVersions.auto,
        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.brandBlack),
        dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.brandBlack),
      ),
    );
  }
}

extension _Anim on Widget {
  Widget animate() => TweenAnimationBuilder<double>(
    duration: const Duration(milliseconds: 380),
    tween: Tween(begin: 0.4, end: 1.0),
    curve: Curves.elasticOut,
    builder: (_, v, child) => Transform.scale(scale: v, child: child),
    child: this,
  );
}
