// Cijeli set modela u jednom fajlu radi kompaktnosti.
import 'dart:convert';

class SearchResult<T> {
  int count = 0;
  List<T> result = [];
}

class Korisnik {
  int id; String ime; String prezime; String email; String korisnickoIme;
  String? telefon; String? lokacija; bool isPremium; List<String> uloge;
  Korisnik({required this.id, required this.ime, required this.prezime, required this.email,
    required this.korisnickoIme, this.telefon, this.lokacija, this.isPremium = false, this.uloge = const []});
  factory Korisnik.fromJson(Map<String, dynamic> j) => Korisnik(
    id: j['id'] ?? 0, ime: j['ime'] ?? '', prezime: j['prezime'] ?? '',
    email: j['email'] ?? '', korisnickoIme: j['korisnickoIme'] ?? '',
    telefon: j['telefon'], lokacija: j['lokacija'], isPremium: j['isPremium'] ?? false,
    uloge: (j['uloge'] as List?)?.map((e) => e.toString()).toList() ?? [],
  );
  String get fullName => "$ime $prezime".trim();
}

class LoginResponse {
  String token; DateTime expiresAt; Korisnik user;
  LoginResponse({required this.token, required this.expiresAt, required this.user});
  factory LoginResponse.fromJson(Map<String, dynamic> j) => LoginResponse(
    token: j['token'], expiresAt: DateTime.parse(j['expiresAt']),
    user: Korisnik.fromJson(j['user']));
}

class Dogadjaj {
  int id; String naziv; String? kratakOpis; String? opis;
  DateTime datum; String vrijeme;
  int mjestoId; int organizatorId; String status;
  double? minCijena; double? maxCijena;
  int brojProdanihKarata; double prosjecnaOcjena; int brojOcjena;
  String? posterPath;
  Mjesto? mjesto; Organizator? organizator;
  List<Kategorija> kategorije; List<Izvodjac> izvodjaci;
  bool jeFavorit;

  Dogadjaj({required this.id, required this.naziv, this.kratakOpis, this.opis,
    required this.datum, this.vrijeme = "20:00:00",
    required this.mjestoId, required this.organizatorId, this.status = "Aktivan",
    this.minCijena, this.maxCijena, this.brojProdanihKarata = 0,
    this.prosjecnaOcjena = 0, this.brojOcjena = 0, this.posterPath, this.mjesto, this.organizator,
    this.kategorije = const [], this.izvodjaci = const [], this.jeFavorit = false});

  factory Dogadjaj.fromJson(Map<String, dynamic> j) => Dogadjaj(
    id: j['id'] ?? 0, naziv: j['naziv'] ?? '',
    kratakOpis: j['kratakOpis'], opis: j['opis'],
    datum: DateTime.tryParse(j['datum'] ?? '') ?? DateTime.now(),
    vrijeme: j['vrijeme']?.toString() ?? "20:00:00",
    mjestoId: j['mjestoId'] ?? 0, organizatorId: j['organizatorId'] ?? 0,
    status: j['status'] ?? 'Aktivan',
    minCijena: (j['minCijena'] as num?)?.toDouble(),
    maxCijena: (j['maxCijena'] as num?)?.toDouble(),
    brojProdanihKarata: j['brojProdanihKarata'] ?? 0,
    prosjecnaOcjena: (j['prosjecnaOcjena'] as num?)?.toDouble() ?? 0,
    brojOcjena: j['brojOcjena'] ?? 0,
    posterPath: j['posterPath'],
    mjesto: j['mjesto'] != null ? Mjesto.fromJson(j['mjesto']) : null,
    organizator: j['organizator'] != null ? Organizator.fromJson(j['organizator']) : null,
    kategorije: ((j['kategorije'] ?? []) as List).map((e) => Kategorija.fromJson(e)).toList(),
    izvodjaci: ((j['izvodjaci'] ?? []) as List).map((e) => Izvodjac.fromJson(e)).toList(),
    jeFavorit: j['jeFavorit'] ?? false,
  );

  String get rasponCijena {
    if (minCijena == null || maxCijena == null) return "—";
    return "${minCijena!.toStringAsFixed(0)} — ${maxCijena!.toStringAsFixed(0)} KM";
  }
}

class Mjesto {
  int id; String naziv; String adresa; String grad; int kapacitet;
  double? latitude; double? longitude;
  bool imaParking; bool imaHranu; bool imaBar; bool imaPristup;
  String? opis; double prosjecnaOcjena;
  Mjesto({required this.id, required this.naziv, required this.adresa, required this.grad,
    required this.kapacitet, this.latitude, this.longitude,
    this.imaParking = false, this.imaHranu = false, this.imaBar = false, this.imaPristup = false,
    this.opis, this.prosjecnaOcjena = 0});
  factory Mjesto.fromJson(Map<String, dynamic> j) => Mjesto(
    id: j['id'] ?? 0, naziv: j['naziv'] ?? '',
    adresa: j['adresa'] ?? '', grad: j['grad'] ?? '',
    kapacitet: j['kapacitet'] ?? 0,
    latitude: (j['latitude'] as num?)?.toDouble(),
    longitude: (j['longitude'] as num?)?.toDouble(),
    imaParking: j['imaParking'] ?? false, imaHranu: j['imaHranu'] ?? false,
    imaBar: j['imaBar'] ?? false, imaPristup: j['imaPristupZaInvalide'] ?? false,
    opis: j['opis'], prosjecnaOcjena: (j['prosjecnaOcjena'] as num?)?.toDouble() ?? 0,
  );
}

class Izvodjac {
  int id; String ime; String? biografija; String? zanr;
  int brojPratitelja; double prosjecnaOcjena;
  String? instagramUrl; String? youTubeUrl; String? spotifyUrl;
  Izvodjac({required this.id, required this.ime, this.biografija, this.zanr,
    this.brojPratitelja = 0, this.prosjecnaOcjena = 0,
    this.instagramUrl, this.youTubeUrl, this.spotifyUrl});
  factory Izvodjac.fromJson(Map<String, dynamic> j) => Izvodjac(
    id: j['id'] ?? 0, ime: j['ime'] ?? '',
    biografija: j['biografija'], zanr: j['zanr'],
    brojPratitelja: j['brojPratitelja'] ?? 0,
    prosjecnaOcjena: (j['prosjecnaOcjena'] as num?)?.toDouble() ?? 0,
    instagramUrl: j['instagramUrl'], youTubeUrl: j['youTubeUrl'], spotifyUrl: j['spotifyUrl'],
  );
}

class Organizator {
  int id; String naziv; String? grad; bool isVerifikovan; int brojDogadjaja; int brojPratitelja;
  String? kontaktEmail; String? kontaktTelefon;
  bool isTopOrganizator; double prosjecnaOcjena;
  Organizator({required this.id, required this.naziv, this.grad,
    this.isVerifikovan = false, this.brojDogadjaja = 0, this.brojPratitelja = 0,
    this.kontaktEmail, this.kontaktTelefon,
    this.isTopOrganizator = false, this.prosjecnaOcjena = 0});
  factory Organizator.fromJson(Map<String, dynamic> j) => Organizator(
    id: j['id'] ?? 0, naziv: j['naziv'] ?? '', grad: j['grad'],
    isVerifikovan: j['isVerifikovan'] ?? false,
    brojDogadjaja: j['brojDogadjaja'] ?? 0, brojPratitelja: j['brojPratitelja'] ?? 0,
    kontaktEmail: j['kontaktEmail'],
    kontaktTelefon: j['kontaktTelefon'],
    isTopOrganizator: j['isTopOrganizator'] ?? false,
    prosjecnaOcjena: (j['prosjecnaOcjena'] as num?)?.toDouble() ?? 0,
  );
}

class Kategorija {
  int id; String naziv; int? parentId;
  Kategorija({required this.id, required this.naziv, this.parentId});
  factory Kategorija.fromJson(Map<String, dynamic> j) =>
    Kategorija(id: j['id'] ?? 0, naziv: j['naziv'] ?? '', parentId: j['parentId']);
}

class TipKarte {
  int id; int dogadjajId; String naziv; String? opis;
  double cijena; int ukupnoKarata; int prodanoKarata; String? boja;
  int get dostupno => ukupnoKarata - prodanoKarata;
  TipKarte({required this.id, required this.dogadjajId, required this.naziv, this.opis,
    required this.cijena, required this.ukupnoKarata, this.prodanoKarata = 0, this.boja});
  factory TipKarte.fromJson(Map<String, dynamic> j) => TipKarte(
    id: j['id'] ?? 0, dogadjajId: j['dogadjajId'] ?? 0,
    naziv: j['naziv'] ?? '', opis: j['opis'],
    cijena: (j['cijena'] as num?)?.toDouble() ?? 0,
    ukupnoKarata: j['ukupnoKarata'] ?? 0, prodanoKarata: j['prodanoKarata'] ?? 0,
    boja: j['boja'],
  );
}

class Karta {
  int id; int narudzbaStavkaId; String qrKod; bool isKoristena;
  DateTime? datumKoristenja;
  Karta({required this.id, required this.narudzbaStavkaId, required this.qrKod,
    this.isKoristena = false, this.datumKoristenja});
  factory Karta.fromJson(Map<String, dynamic> j) => Karta(
    id: j['id'] ?? 0, narudzbaStavkaId: j['narudzbaStavkaId'] ?? 0,
    qrKod: j['qrKod'] ?? '',
    isKoristena: j['isKoristena'] ?? false,
    datumKoristenja: j['datumKoristenja'] != null ? DateTime.tryParse(j['datumKoristenja']) : null,
  );
}

class NarudzbaStavka {
  int id; int tipKarteId; int kolicina; double cijenaPoKomadu; double ukupno;
  TipKarte? tipKarte; List<Karta> karte;
  NarudzbaStavka({required this.id, required this.tipKarteId, required this.kolicina,
    required this.cijenaPoKomadu, required this.ukupno, this.tipKarte, this.karte = const []});
  factory NarudzbaStavka.fromJson(Map<String, dynamic> j) => NarudzbaStavka(
    id: j['id'] ?? 0, tipKarteId: j['tipKarteId'] ?? 0,
    kolicina: j['kolicina'] ?? 0,
    cijenaPoKomadu: (j['cijenaPoKomadu'] as num?)?.toDouble() ?? 0,
    ukupno: (j['ukupno'] as num?)?.toDouble() ?? 0,
    tipKarte: j['tipKarte'] != null ? TipKarte.fromJson(j['tipKarte']) : null,
    karte: ((j['karte'] ?? []) as List).map((e) => Karta.fromJson(e)).toList(),
  );

  Dogadjaj? get dogadjaj => tipKarte != null && _dogadjajJson != null ? Dogadjaj.fromJson(_dogadjajJson!) : null;
  Map<String, dynamic>? _dogadjajJson;
}

class Narudzba {
  int id; String brojNarudzbe; int korisnikId; DateTime datumNarudzbe;
  double medjuzbir; double naknadaZaUslugu; double ukupanIznos;
  String status; String? promoKod;
  List<NarudzbaStavka> stavke;
  Narudzba({required this.id, required this.brojNarudzbe, required this.korisnikId,
    required this.datumNarudzbe, required this.medjuzbir, required this.naknadaZaUslugu,
    required this.ukupanIznos, required this.status, this.promoKod, this.stavke = const []});
  factory Narudzba.fromJson(Map<String, dynamic> j) => Narudzba(
    id: j['id'] ?? 0, brojNarudzbe: j['brojNarudzbe'] ?? '',
    korisnikId: j['korisnikId'] ?? 0,
    datumNarudzbe: DateTime.tryParse(j['datumNarudzbe'] ?? '') ?? DateTime.now(),
    medjuzbir: (j['medjuzbir'] as num?)?.toDouble() ?? 0,
    naknadaZaUslugu: (j['naknadaZaUslugu'] as num?)?.toDouble() ?? 0,
    ukupanIznos: (j['ukupanIznos'] as num?)?.toDouble() ?? 0,
    status: j['status'] ?? 'Pending', promoKod: j['promoKod'],
    stavke: ((j['stavke'] ?? []) as List).map((e) => NarudzbaStavka.fromJson(e)).toList(),
  );
}

class Recenzija {
  int id; int korisnikId; int dogadjajId; int ocjena; String? tekst;
  bool preporucuje; DateTime datumKreiranja; int brojLajkova; int brojKomentara;
  bool jeLajkovana;
  List<String> fotografijeUrls;
  Korisnik? korisnik; Dogadjaj? dogadjaj;
  Recenzija({required this.id, required this.korisnikId, required this.dogadjajId,
    required this.ocjena, this.tekst, this.preporucuje = false,
    required this.datumKreiranja, this.brojLajkova = 0, this.brojKomentara = 0,
    this.jeLajkovana = false,
    this.fotografijeUrls = const [],
    this.korisnik, this.dogadjaj});
  factory Recenzija.fromJson(Map<String, dynamic> j) {
    List<String> fotos = const [];
    final raw = j['fotografijeUrls'];
    if (raw is List) {
      fotos = raw.map((e) => e.toString()).toList();
    } else if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) fotos = decoded.map((e) => e.toString()).toList();
      } catch (_) {}
    }
    return Recenzija(
      id: j['id'] ?? 0, korisnikId: j['korisnikId'] ?? 0, dogadjajId: j['dogadjajId'] ?? 0,
      ocjena: j['ocjena'] ?? 0, tekst: j['tekst'],
      preporucuje: j['preporucuje'] ?? false,
      datumKreiranja: DateTime.tryParse(j['datumKreiranja'] ?? '') ?? DateTime.now(),
      brojLajkova: j['brojLajkova'] ?? 0,
      brojKomentara: j['brojKomentara'] ?? 0,
      jeLajkovana: j['jeLajkovana'] ?? false,
      fotografijeUrls: fotos,
      korisnik: j['korisnik'] != null ? Korisnik.fromJson(j['korisnik']) : null,
      dogadjaj: j['dogadjaj'] != null ? Dogadjaj.fromJson(j['dogadjaj']) : null,
    );
  }
}

class RecenzijaKomentar {
  int id; String tekst; String korisnikIme; DateTime datum; int? korisnikId;
  RecenzijaKomentar({required this.id, required this.tekst, required this.korisnikIme,
    required this.datum, this.korisnikId});
  factory RecenzijaKomentar.fromJson(Map<String, dynamic> j) {
    final raw = (j['datum'] ?? '').toString();
    final dt = raw.isEmpty ? null : DateTime.tryParse(raw.endsWith('Z') ? raw : '${raw}Z');
    return RecenzijaKomentar(
      id: j['id'] ?? 0,
      tekst: j['tekst'] ?? '',
      korisnikIme: j['korisnikIme'] ?? '',
      datum: dt?.toLocal() ?? DateTime.now(),
      korisnikId: j['korisnikId'],
    );
  }
}

class Obavijest {
  int id; int primateljId; String tip; String naslov; String? poruka;
  String? actionUrl; int? relatedEntityId; DateTime datumKreiranja; bool isRead;
  Obavijest({required this.id, required this.primateljId, required this.tip,
    required this.naslov, this.poruka, this.actionUrl, this.relatedEntityId,
    required this.datumKreiranja, this.isRead = false});
  factory Obavijest.fromJson(Map<String, dynamic> j) => Obavijest(
    id: j['id'] ?? 0, primateljId: j['primateljId'] ?? 0,
    tip: j['tip'] ?? '', naslov: j['naslov'] ?? '', poruka: j['poruka'],
    actionUrl: j['actionUrl'], relatedEntityId: j['relatedEntityId'],
    datumKreiranja: DateTime.tryParse(j['datumKreiranja'] ?? '') ?? DateTime.now(),
    isRead: j['isRead'] ?? false,
  );
}
