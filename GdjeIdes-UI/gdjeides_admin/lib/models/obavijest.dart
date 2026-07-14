class Obavijest {
  final int id;
  final String tip;
  final String naslov;
  final String? poruka;
  final DateTime datum;
  final bool procitano;

  Obavijest({required this.id, required this.tip, required this.naslov, this.poruka, required this.datum, required this.procitano});

  factory Obavijest.fromJson(Map<String, dynamic> j) => Obavijest(
    id: j['id'],
    tip: j['tip'] ?? '',
    naslov: j['naslov'] ?? '',
    poruka: j['poruka'],
    datum: DateTime.tryParse(j['datum'] ?? j['datumKreiranja'] ?? '') ?? DateTime.now(),
    procitano: j['procitano'] ?? false,
  );
}
