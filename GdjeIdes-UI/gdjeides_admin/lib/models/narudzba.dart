class Narudzba {
  int id;
  String brojNarudzbe;
  int korisnikId;
  DateTime datumNarudzbe;
  double medjuzbir;
  double naknadaZaUslugu;
  double ukupanIznos;
  String status;
  String? promoKod;
  Map<String, dynamic>? korisnik;
  List<dynamic> stavke;

  Narudzba({
    required this.id,
    required this.brojNarudzbe,
    required this.korisnikId,
    required this.datumNarudzbe,
    required this.medjuzbir,
    required this.naknadaZaUslugu,
    required this.ukupanIznos,
    required this.status,
    this.promoKod,
    this.korisnik,
    this.stavke = const [],
  });

  factory Narudzba.fromJson(Map<String, dynamic> j) => Narudzba(
        id: j['id'] ?? 0,
        brojNarudzbe: j['brojNarudzbe'] ?? '',
        korisnikId: j['korisnikId'] ?? 0,
        datumNarudzbe: DateTime.tryParse(j['datumNarudzbe'] ?? '') ?? DateTime.now(),
        medjuzbir: (j['medjuzbir'] as num?)?.toDouble() ?? 0,
        naknadaZaUslugu: (j['naknadaZaUslugu'] as num?)?.toDouble() ?? 0,
        ukupanIznos: (j['ukupanIznos'] as num?)?.toDouble() ?? 0,
        status: j['status'] ?? 'Pending',
        promoKod: j['promoKod'],
        korisnik: j['korisnik'] as Map<String, dynamic>?,
        stavke: j['stavke'] ?? [],
      );

  String get kupacIme {
    if (korisnik == null) return "—";
    return "${korisnik!['ime'] ?? ''} ${korisnik!['prezime'] ?? ''}".trim();
  }

  int get brojKarata => stavke.fold<int>(0, (sum, s) => sum + ((s['kolicina'] ?? 0) as int));

  String get dogadjajiSummary {
    if (stavke.isEmpty) return "—";
    final naslovi = stavke
        .map((s) => s['tipKarte']?['dogadjaj']?['naziv'] ?? "")
        .where((n) => n.toString().isNotEmpty)
        .toSet()
        .join(", ");
    return naslovi.isEmpty ? "—" : naslovi;
  }

  String get karteSummary {
    if (stavke.isEmpty) return "—";
    return stavke.map((s) => "${s['kolicina']} × ${s['tipKarte']?['naziv'] ?? ''}").join(", ");
  }
}
