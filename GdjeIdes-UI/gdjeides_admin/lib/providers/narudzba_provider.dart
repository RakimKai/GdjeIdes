import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:gdjeides_admin/models/narudzba.dart';
import 'package:gdjeides_admin/providers/base_provider.dart';

class NarudzbaProvider extends BaseProvider<Narudzba> {
  NarudzbaProvider() : super("narudzbe");

  @override
  Narudzba fromJson(data) => Narudzba.fromJson(data);

  Future<Narudzba> refundiraj(int id) async {
    final url = "${baseUrl}narudzbe/$id/refundiraj";
    final response = await http.post(Uri.parse(url), headers: createHeaders());
    if (response.statusCode < 299) return Narudzba.fromJson(jsonDecode(response.body));
    throw Exception("Neuspješno refundiranje");
  }

  Future<Narudzba> otkazi(int id) async {
    final url = "${baseUrl}narudzbe/$id/otkazi";
    final response = await http.post(Uri.parse(url), headers: createHeaders());
    if (response.statusCode < 299) return Narudzba.fromJson(jsonDecode(response.body));
    throw Exception("Neuspješno otkazivanje");
  }

  Future<Narudzba> oznaciPlaceno(int id) async {
    final url = "${baseUrl}narudzbe/$id/oznaci-placeno";
    final response = await http.post(Uri.parse(url), headers: createHeaders());
    if (response.statusCode < 299) return Narudzba.fromJson(jsonDecode(response.body));
    throw Exception("Neuspješna izmjena");
  }
}
