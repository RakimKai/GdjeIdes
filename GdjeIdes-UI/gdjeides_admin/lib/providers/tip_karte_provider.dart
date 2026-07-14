import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:gdjeides_admin/providers/base_provider.dart';

class TipKarte {
  int id;
  int dogadjajId;
  String naziv;
  String? opis;
  double cijena;
  int ukupnoKarata;
  int prodanoKarata;
  String? boja;
  TipKarte({required this.id, required this.dogadjajId, required this.naziv,
    this.opis, required this.cijena, required this.ukupnoKarata,
    this.prodanoKarata = 0, this.boja});
  factory TipKarte.fromJson(Map<String, dynamic> j) => TipKarte(
    id: j['id'] ?? 0, dogadjajId: j['dogadjajId'] ?? 0,
    naziv: j['naziv'] ?? '', opis: j['opis'],
    cijena: (j['cijena'] as num?)?.toDouble() ?? 0,
    ukupnoKarata: j['ukupnoKarata'] ?? 0, prodanoKarata: j['prodanoKarata'] ?? 0, boja: j['boja']);
}

class TipKarteProvider extends BaseProvider<TipKarte> {
  TipKarteProvider() : super("tipovikarata");
  @override
  TipKarte fromJson(data) => TipKarte.fromJson(data);

  Future<List<TipKarte>> getByDogadjaj(int dogadjajId) async {
    final r = await http.get(Uri.parse("${baseUrl}tipovikarata/po-dogadjaju/$dogadjajId"), headers: createHeaders());
    if (r.statusCode < 299) {
      return (jsonDecode(r.body) as List).map((e) => TipKarte.fromJson(e)).toList();
    }
    return [];
  }
}
