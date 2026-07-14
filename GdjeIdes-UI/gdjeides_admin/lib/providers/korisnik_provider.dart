import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:gdjeides_admin/models/korisnik.dart';
import 'package:gdjeides_admin/providers/base_provider.dart';

class KorisnikProvider extends BaseProvider<Korisnik> {
  KorisnikProvider() : super("korisnici");
  @override
  Korisnik fromJson(data) => Korisnik.fromJson(data);

  Future<Korisnik> suspenduj(int id) async {
    final r = await http.delete(Uri.parse("${baseUrl}korisnici/$id"), headers: createHeaders());
    if (r.statusCode < 299) return Korisnik.fromJson(jsonDecode(r.body));
    throw Exception("Greška pri suspenziji");
  }

  Future<Korisnik> aktiviraj(int id) async {
    final r = await http.post(Uri.parse("${baseUrl}korisnici/$id/aktiviraj"), headers: createHeaders());
    if (r.statusCode < 299) return Korisnik.fromJson(jsonDecode(r.body));
    throw Exception("Greška pri aktivaciji");
  }
}
