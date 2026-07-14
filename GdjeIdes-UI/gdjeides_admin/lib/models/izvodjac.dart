class Izvodjac {
  int id;
  String ime;
  String? biografija;
  String? zanr;
  String? heroSlika;
  int brojPratitelja;
  int brojPredstojecihDogadjaja;
  double prosjecnaOcjena;
  String? instagramUrl;
  String? youTubeUrl;
  String? spotifyUrl;

  Izvodjac({
    required this.id,
    required this.ime,
    this.biografija,
    this.zanr,
    this.heroSlika,
    this.brojPratitelja = 0,
    this.brojPredstojecihDogadjaja = 0,
    this.prosjecnaOcjena = 0,
    this.instagramUrl,
    this.youTubeUrl,
    this.spotifyUrl,
  });

  factory Izvodjac.fromJson(Map<String, dynamic> j) => Izvodjac(
        id: j['id'] ?? 0,
        ime: j['ime'] ?? '',
        biografija: j['biografija'],
        zanr: j['zanr'],
        heroSlika: j['heroSlika'],
        brojPratitelja: j['brojPratitelja'] ?? 0,
        brojPredstojecihDogadjaja: j['brojPredstojecihDogadjaja'] ?? 0,
        prosjecnaOcjena: (j['prosjecnaOcjena'] as num?)?.toDouble() ?? 0,
        instagramUrl: j['instagramUrl'],
        youTubeUrl: j['youTubeUrl'],
        spotifyUrl: j['spotifyUrl'],
      );
}
