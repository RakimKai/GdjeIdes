class DashboardStats {
  int ukupnoKorisnika;
  int ukupnoDogadjaja;
  int aktivnihDogadjaja;
  int ukupnoProdanihKarata;
  double ukupanPrihod;
  double prihodOvajMjesec;
  int prodanoOvajMjesec;
  int narudzbiOvajMjesec;
  int novihKorisnikaOvajMjesec;
  List<TopDogadjaj> topDogadjaji;
  List<TopDogadjaj> top5OveSedmice;
  List<ProdajaPoDanu> prodaja30;
  List<KategorijaStat> kategorije;
  List<ProdajaPoMjesecu> prodajaZadnjih6Mjeseci;
  List<SkorijaAktivnost> skorijeAktivnosti;

  DashboardStats({
    required this.ukupnoKorisnika,
    required this.ukupnoDogadjaja,
    required this.aktivnihDogadjaja,
    required this.ukupnoProdanihKarata,
    required this.ukupanPrihod,
    required this.prihodOvajMjesec,
    required this.prodanoOvajMjesec,
    required this.narudzbiOvajMjesec,
    required this.novihKorisnikaOvajMjesec,
    this.topDogadjaji = const [],
    this.top5OveSedmice = const [],
    this.prodaja30 = const [],
    this.kategorije = const [],
    this.prodajaZadnjih6Mjeseci = const [],
    this.skorijeAktivnosti = const [],
  });

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
        ukupnoKorisnika: j['ukupnoKorisnika'] ?? 0,
        ukupnoDogadjaja: j['ukupnoDogadjaja'] ?? 0,
        aktivnihDogadjaja: j['aktivnihDogadjaja'] ?? 0,
        ukupnoProdanihKarata: j['ukupnoProdanihKarata'] ?? 0,
        ukupanPrihod: (j['ukupanPrihod'] as num?)?.toDouble() ?? 0,
        prihodOvajMjesec: (j['prihodOvajMjesec'] as num?)?.toDouble() ?? 0,
        prodanoOvajMjesec: j['prodanoOvajMjesec'] ?? 0,
        narudzbiOvajMjesec: j['narudzbiOvajMjesec'] ?? 0,
        novihKorisnikaOvajMjesec: j['novihKorisnikaOvajMjesec'] ?? 0,
        topDogadjaji: ((j['topDogadjaji'] ?? []) as List).map((e) => TopDogadjaj.fromJson(e)).toList(),
        top5OveSedmice: ((j['top5OveSedmice'] ?? []) as List).map((e) => TopDogadjaj.fromJson(e)).toList(),
        prodaja30: ((j['prodajaZadnjih30Dana'] ?? []) as List).map((e) => ProdajaPoDanu.fromJson(e)).toList(),
        kategorije: ((j['prodajaPoKategoriji'] ?? []) as List).map((e) => KategorijaStat.fromJson(e)).toList(),
        prodajaZadnjih6Mjeseci: ((j['prodajaZadnjih6Mjeseci'] ?? []) as List).map((e) => ProdajaPoMjesecu.fromJson(e)).toList(),
        skorijeAktivnosti: ((j['skorijeAktivnosti'] ?? []) as List).map((e) => SkorijaAktivnost.fromJson(e)).toList(),
      );
}

class ProdajaPoMjesecu {
  String mjesec;
  double prihod;
  ProdajaPoMjesecu({required this.mjesec, required this.prihod});
  factory ProdajaPoMjesecu.fromJson(Map<String, dynamic> j) => ProdajaPoMjesecu(
        mjesec: j['mjesec']?.toString() ?? '',
        prihod: (j['prihod'] as num?)?.toDouble() ?? 0,
      );
}

class SkorijaAktivnost {
  String tip;
  String opis;
  DateTime? vrijeme;
  int? entitetId;
  SkorijaAktivnost({required this.tip, required this.opis, this.vrijeme, this.entitetId});
  factory SkorijaAktivnost.fromJson(Map<String, dynamic> j) => SkorijaAktivnost(
        tip: j['tip']?.toString() ?? '',
        opis: j['opis']?.toString() ?? '',
        vrijeme: j['vrijeme'] != null ? DateTime.tryParse(j['vrijeme'].toString()) : null,
        entitetId: j['entitetId'],
      );
}

class TopDogadjaj {
  int id;
  String naziv;
  int brojProdanih;
  double prihod;
  double ocjena;
  TopDogadjaj({required this.id, required this.naziv, required this.brojProdanih, required this.prihod, required this.ocjena});
  factory TopDogadjaj.fromJson(Map<String, dynamic> j) => TopDogadjaj(
        id: j['id'] ?? 0,
        naziv: j['naziv'] ?? '',
        brojProdanih: j['brojProdanih'] ?? 0,
        prihod: (j['prihod'] as num?)?.toDouble() ?? 0,
        ocjena: (j['ocjena'] as num?)?.toDouble() ?? 0,
      );
}

class ProdajaPoDanu {
  DateTime datum;
  int brojNarudzbi;
  double prihod;
  ProdajaPoDanu({required this.datum, required this.brojNarudzbi, required this.prihod});
  factory ProdajaPoDanu.fromJson(Map<String, dynamic> j) => ProdajaPoDanu(
        datum: DateTime.tryParse(j['datum'] ?? '') ?? DateTime.now(),
        brojNarudzbi: j['brojNarudzbi'] ?? 0,
        prihod: (j['prihod'] as num?)?.toDouble() ?? 0,
      );
}

class KategorijaStat {
  int kategorijaId;
  String naziv;
  int brojDogadjaja;
  int brojProdanih;
  double prihod;
  KategorijaStat({required this.kategorijaId, required this.naziv, required this.brojDogadjaja, required this.brojProdanih, required this.prihod});
  factory KategorijaStat.fromJson(Map<String, dynamic> j) => KategorijaStat(
        kategorijaId: j['kategorijaId'] ?? 0,
        naziv: j['naziv'] ?? '',
        brojDogadjaja: j['brojDogadjaja'] ?? 0,
        brojProdanih: j['brojProdanih'] ?? 0,
        prihod: (j['prihod'] as num?)?.toDouble() ?? 0,
      );
}

class ProdajaReport {
  DateTime datumOd;
  DateTime datumDo;
  int ukupnoNarudzbi;
  int ukupnoKarata;
  double ukupanPrihod;
  double prosjecnaNarudzba;
  List<ProdajaPoDanu> poDanu;
  List<TopDogadjaj> top;
  List<ProdajaPoMjesecu> poMjesecima;
  List<ProdajaPoMjesecu> poMjesecimaPrethodnaGodina;

  ProdajaReport({
    required this.datumOd, required this.datumDo,
    required this.ukupnoNarudzbi, required this.ukupnoKarata,
    required this.ukupanPrihod, required this.prosjecnaNarudzba,
    this.poDanu = const [], this.top = const [],
    this.poMjesecima = const [], this.poMjesecimaPrethodnaGodina = const [],
  });

  factory ProdajaReport.fromJson(Map<String, dynamic> j) => ProdajaReport(
        datumOd: DateTime.parse(j['datumOd']),
        datumDo: DateTime.parse(j['datumDo']),
        ukupnoNarudzbi: j['ukupnoNarudzbi'] ?? 0,
        ukupnoKarata: j['ukupnoKarata'] ?? 0,
        ukupanPrihod: (j['ukupanPrihod'] as num?)?.toDouble() ?? 0,
        prosjecnaNarudzba: (j['prosjecnaNarudzba'] as num?)?.toDouble() ?? 0,
        poDanu: ((j['poDanu'] ?? []) as List).map((e) => ProdajaPoDanu.fromJson(e)).toList(),
        top: ((j['topDogadjaji'] ?? []) as List).map((e) => TopDogadjaj.fromJson(e)).toList(),
        poMjesecima: ((j['poMjesecima'] ?? []) as List).map((e) => ProdajaPoMjesecu.fromJson(e)).toList(),
        poMjesecimaPrethodnaGodina: ((j['poMjesecimaPrethodnaGodina'] ?? []) as List).map((e) => ProdajaPoMjesecu.fromJson(e)).toList(),
      );
}

class KorisniciReport {
  int ukupnoKorisnika;
  int premium;
  int obrisani;
  List<Map<String, dynamic>> poLokaciji;
  List<Map<String, dynamic>> registracije;
  KorisniciReport({required this.ukupnoKorisnika, required this.premium, required this.obrisani, this.poLokaciji = const [], this.registracije = const []});
  factory KorisniciReport.fromJson(Map<String, dynamic> j) => KorisniciReport(
        ukupnoKorisnika: j['ukupnoKorisnika'] ?? 0,
        premium: j['premium'] ?? 0,
        obrisani: j['obrisani'] ?? 0,
        poLokaciji: ((j['poLokaciji'] ?? []) as List).cast<Map<String, dynamic>>(),
        registracije: ((j['registracijePoMjesecu'] ?? []) as List).cast<Map<String, dynamic>>(),
      );
}

class DogadjajiReport {
  int ukupnoDogadjaja;
  int aktivnih;
  int zavrsenih;
  List<TopDogadjaj> najprodavaniji;
  List<KategorijaStat> kategorije;
  DogadjajiReport({required this.ukupnoDogadjaja, required this.aktivnih, required this.zavrsenih, this.najprodavaniji = const [], this.kategorije = const []});
  factory DogadjajiReport.fromJson(Map<String, dynamic> j) => DogadjajiReport(
        ukupnoDogadjaja: j['ukupnoDogadjaja'] ?? 0,
        aktivnih: j['aktivnih'] ?? 0,
        zavrsenih: j['zavrsenih'] ?? 0,
        najprodavaniji: ((j['najprodavanijiDogadjaji'] ?? []) as List).map((e) => TopDogadjaj.fromJson(e)).toList(),
        kategorije: ((j['poKategoriji'] ?? []) as List).map((e) => KategorijaStat.fromJson(e)).toList(),
      );
}
