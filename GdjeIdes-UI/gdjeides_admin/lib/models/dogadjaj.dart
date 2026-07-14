class Dogadjaj {
  int id;
  String naziv;
  String? kratakOpis;
  String? opis;
  DateTime datum;
  String vrijeme;
  int? trajanje;
  String? posterPath;
  int mjestoId;
  int organizatorId;
  String status;
  double? minCijena;
  double? maxCijena;
  int brojProdanihKarata;
  double prosjecnaOcjena;
  int brojOcjena;
  int brojPregleda;
  bool isFeatured;
  int? kategorijaId;
  String? kategorijaNaziv;
  String? mjestoNaziv;
  int? ukupanKapacitet;

  Dogadjaj({
    required this.id,
    required this.naziv,
    this.kratakOpis,
    this.opis,
    required this.datum,
    this.vrijeme = "20:00:00",
    this.trajanje,
    this.posterPath,
    required this.mjestoId,
    required this.organizatorId,
    this.status = "Aktivan",
    this.minCijena,
    this.maxCijena,
    this.brojProdanihKarata = 0,
    this.prosjecnaOcjena = 0,
    this.brojOcjena = 0,
    this.brojPregleda = 0,
    this.isFeatured = false,
    this.kategorijaId,
    this.kategorijaNaziv,
    this.mjestoNaziv,
    this.ukupanKapacitet,
  });

  factory Dogadjaj.fromJson(Map<String, dynamic> j) => Dogadjaj(
        id: j['id'] ?? 0,
        naziv: j['naziv'] ?? '',
        kratakOpis: j['kratakOpis'],
        opis: j['opis'],
        datum: DateTime.tryParse(j['datum'] ?? '') ?? DateTime.now(),
        vrijeme: j['vrijeme']?.toString() ?? "20:00:00",
        trajanje: j['trajanje'],
        posterPath: j['posterPath'],
        mjestoId: j['mjestoId'] ?? 0,
        organizatorId: j['organizatorId'] ?? 0,
        status: j['status'] ?? 'Aktivan',
        minCijena: (j['minCijena'] as num?)?.toDouble(),
        maxCijena: (j['maxCijena'] as num?)?.toDouble(),
        brojProdanihKarata: j['brojProdanihKarata'] ?? 0,
        prosjecnaOcjena: (j['prosjecnaOcjena'] as num?)?.toDouble() ?? 0,
        brojOcjena: j['brojOcjena'] ?? 0,
        brojPregleda: j['brojPregleda'] ?? 0,
        isFeatured: j['isFeatured'] ?? false,
        kategorijaId: j['kategorijaId'],
        kategorijaNaziv: j['kategorijaNaziv'],
        mjestoNaziv: j['mjestoNaziv'],
        ukupanKapacitet: j['ukupanKapacitet'],
      );
}
