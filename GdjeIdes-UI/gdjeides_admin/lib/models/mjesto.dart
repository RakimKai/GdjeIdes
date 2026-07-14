class Mjesto {
  int id;
  String naziv;
  String adresa;
  String grad;
  int kapacitet;
  double? latitude;
  double? longitude;
  String? heroSlika;
  bool imaPristupZaInvalide;
  bool imaParking;
  bool imaHranu;
  bool imaBar;
  String? opis;
  double prosjecnaOcjena;
  int brojRecenzija;
  int brojPredstojecihDogadjaja;

  Mjesto({
    required this.id,
    required this.naziv,
    required this.adresa,
    required this.grad,
    required this.kapacitet,
    this.latitude,
    this.longitude,
    this.heroSlika,
    this.imaPristupZaInvalide = false,
    this.imaParking = false,
    this.imaHranu = false,
    this.imaBar = false,
    this.opis,
    this.prosjecnaOcjena = 0,
    this.brojRecenzija = 0,
    this.brojPredstojecihDogadjaja = 0,
  });

  factory Mjesto.fromJson(Map<String, dynamic> j) => Mjesto(
        id: j['id'] ?? 0,
        naziv: j['naziv'] ?? '',
        adresa: j['adresa'] ?? '',
        grad: j['grad'] ?? '',
        kapacitet: j['kapacitet'] ?? 0,
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
        heroSlika: j['heroSlika'],
        imaPristupZaInvalide: j['imaPristupZaInvalide'] ?? false,
        imaParking: j['imaParking'] ?? false,
        imaHranu: j['imaHranu'] ?? false,
        imaBar: j['imaBar'] ?? false,
        opis: j['opis'],
        prosjecnaOcjena: (j['prosjecnaOcjena'] as num?)?.toDouble() ?? 0,
        brojRecenzija: j['brojRecenzija'] ?? 0,
        brojPredstojecihDogadjaja: j['brojPredstojecihDogadjaja'] ?? 0,
      );
}
