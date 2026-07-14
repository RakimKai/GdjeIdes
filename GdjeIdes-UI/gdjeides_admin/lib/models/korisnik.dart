class Korisnik {
  int id;
  String ime;
  String prezime;
  String email;
  String korisnickoIme;
  String? telefon;
  DateTime? datumRegistracije;
  bool isPremium;
  bool isDeleted;
  String? lokacija;
  int brojKupovina;
  List<String> uloge;

  Korisnik({
    required this.id,
    required this.ime,
    required this.prezime,
    required this.email,
    required this.korisnickoIme,
    this.telefon,
    this.datumRegistracije,
    this.isPremium = false,
    this.isDeleted = false,
    this.lokacija,
    this.brojKupovina = 0,
    this.uloge = const [],
  });

  factory Korisnik.fromJson(Map<String, dynamic> json) => Korisnik(
        id: json['id'] ?? 0,
        ime: json['ime'] ?? '',
        prezime: json['prezime'] ?? '',
        email: json['email'] ?? '',
        korisnickoIme: json['korisnickoIme'] ?? '',
        telefon: json['telefon'],
        datumRegistracije: json['datumRegistracije'] != null
            ? DateTime.tryParse(json['datumRegistracije'])
            : null,
        isPremium: json['isPremium'] ?? false,
        isDeleted: json['isDeleted'] ?? false,
        lokacija: json['lokacija'],
        brojKupovina: json['brojKupovina'] ?? 0,
        uloge: (json['uloge'] as List?)?.map((e) => e.toString()).toList() ?? [],
      );

  String get fullName => "$ime $prezime".trim();
}

class LoginResponse {
  String token;
  DateTime expiresAt;
  Korisnik user;

  LoginResponse({required this.token, required this.expiresAt, required this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        token: json['token'],
        expiresAt: DateTime.parse(json['expiresAt']),
        user: Korisnik.fromJson(json['user']),
      );
}
