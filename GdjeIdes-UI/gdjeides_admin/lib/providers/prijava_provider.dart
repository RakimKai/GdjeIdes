import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:gdjeides_admin/models/prijava.dart';
import 'package:gdjeides_admin/providers/base_provider.dart';

class PrijavaProvider extends BaseProvider<Prijava> {
  PrijavaProvider() : super("prijave");

  @override
  Prijava fromJson(data) => Prijava.fromJson(data);

  Future<Prijava> odobri(int id) async {
    final r = await http.put(Uri.parse("${baseUrl}prijave/$id/odobri"), headers: createHeaders());
    if (r.statusCode < 299) return Prijava.fromJson(jsonDecode(r.body));
    throw Exception("Greška");
  }

  Future<Prijava> odbij(int id) async {
    final r = await http.put(Uri.parse("${baseUrl}prijave/$id/odbij"), headers: createHeaders());
    if (r.statusCode < 299) return Prijava.fromJson(jsonDecode(r.body));
    throw Exception("Greška");
  }
}
