class Vijest {
  int id;
  String naslov;
  String? kratakOpis;
  String? sadrzaj;
  String? featuredSlika;
  String? slikaPath;
  String status;
  DateTime datumObjave;
  int autorId;

  Vijest({
    required this.id,
    required this.naslov,
    this.kratakOpis,
    this.sadrzaj,
    this.featuredSlika,
    this.slikaPath,
    this.status = "Objavljen",
    required this.datumObjave,
    this.autorId = 0,
  });

  factory Vijest.fromJson(Map<String, dynamic> j) => Vijest(
        id: j['id'] ?? 0,
        naslov: j['naslov'] ?? '',
        kratakOpis: j['kratakOpis'],
        sadrzaj: j['sadrzaj'],
        featuredSlika: j['featuredSlika'],
        slikaPath: j['slikaPath'],
        status: j['status'] ?? 'Objavljen',
        datumObjave: DateTime.tryParse(j['datumObjave'] ?? '') ?? DateTime.now(),
        autorId: j['autorId'] ?? 0,
      );
}
