class Organizator {
  int id;
  String naziv;
  String? opis;
  String? grad;
  bool isVerifikovan;
  bool isTopOrganizator;
  int brojDogadjaja;
  int brojPratitelja;
  String? kontaktEmail;
  String? kontaktTelefon;
  String? webStranica;

  Organizator({
    required this.id,
    required this.naziv,
    this.opis,
    this.grad,
    this.isVerifikovan = false,
    this.isTopOrganizator = false,
    this.brojDogadjaja = 0,
    this.brojPratitelja = 0,
    this.kontaktEmail,
    this.kontaktTelefon,
    this.webStranica,
  });

  factory Organizator.fromJson(Map<String, dynamic> j) => Organizator(
        id: j['id'] ?? 0,
        naziv: j['naziv'] ?? '',
        opis: j['opis'],
        grad: j['grad'],
        isVerifikovan: j['isVerifikovan'] ?? false,
        isTopOrganizator: j['isTopOrganizator'] ?? false,
        brojDogadjaja: j['brojDogadjaja'] ?? 0,
        brojPratitelja: j['brojPratitelja'] ?? 0,
        kontaktEmail: j['kontaktEmail'],
        kontaktTelefon: j['kontaktTelefon'],
        webStranica: j['webStranica'],
      );
}

class Kategorija {
  int id;
  String naziv;
  String? ikona;
  int? parentId;
  Kategorija({required this.id, required this.naziv, this.ikona, this.parentId});
  factory Kategorija.fromJson(Map<String, dynamic> j) => Kategorija(
        id: j['id'] ?? 0,
        naziv: j['naziv'] ?? '',
        ikona: j['ikona'],
        parentId: j['parentId'],
      );
}
