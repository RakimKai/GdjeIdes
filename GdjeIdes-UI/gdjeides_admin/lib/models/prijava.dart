class Prijava {
  int id;
  int prijavioId;
  int recenzijaId;
  String razlog;
  String? opis;
  String status;
  DateTime datumPrijave;
  int? obradioId;
  DateTime? datumObrade;
  Map<String, dynamic>? prijavio;
  Map<String, dynamic>? recenzija;

  Prijava({
    required this.id,
    required this.prijavioId,
    required this.recenzijaId,
    required this.razlog,
    this.opis,
    this.status = "NaCekanju",
    required this.datumPrijave,
    this.obradioId,
    this.datumObrade,
    this.prijavio,
    this.recenzija,
  });

  factory Prijava.fromJson(Map<String, dynamic> j) => Prijava(
        id: j['id'] ?? 0,
        prijavioId: j['prijavioId'] ?? 0,
        recenzijaId: j['recenzijaId'] ?? 0,
        razlog: j['razlog'] ?? '',
        opis: j['opis'],
        status: j['status'] ?? 'NaCekanju',
        datumPrijave: DateTime.tryParse(j['datumPrijave'] ?? '') ?? DateTime.now(),
        obradioId: j['obradioId'],
        datumObrade: j['datumObrade'] != null ? DateTime.tryParse(j['datumObrade']) : null,
        prijavio: j['prijavio'] as Map<String, dynamic>?,
        recenzija: j['recenzija'] as Map<String, dynamic>?,
      );

  String get prijavioIme {
    if (prijavio == null) return "Anonim";
    final ime = "${prijavio!['ime'] ?? ''} ${prijavio!['prezime'] ?? ''}".trim();
    if (ime.isEmpty) return "Anonim";
    final parts = ime.split(" ");
    if (parts.length == 1) return ime;
    return "${parts[0]} ${parts[1][0]}.";
  }

  String get sadrzaj {
    if (recenzija == null) return "—";
    final t = recenzija!['tekst']?.toString();
    if (t == null || t.isEmpty) return "—";
    return t.length > 80 ? "\"${t.substring(0, 80)}...\"" : "\"$t\"";
  }

  String get razlogLabel {
    switch (razlog) {
      case "UvredljivSadrzaj": return "Uvredljiv sadržaj";
      case "Spam": return "Spam / promocija";
      case "Klevete": return "Klevete";
      case "LazneInformacije": return "Lažne informacije";
      case "Privatnost": return "Privatnost";
      default: return razlog;
    }
  }
}
