import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:gdjeides_admin/models/korisnik.dart';
import 'package:gdjeides_admin/providers/base_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';

class AuthProvider extends BaseProvider<LoginResponse> {
  AuthProvider() : super("auth");

  @override
  LoginResponse fromJson(data) => LoginResponse.fromJson(data);

  Future<LoginResponse> login(String korisnickoIme, String lozinka) async {
    var url = "${baseUrl}auth/login";
    var response = await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"korisnickoIme": korisnickoIme, "lozinka": lozinka}),
    );

    if (response.statusCode >= 299) {
      try {
        var data = jsonDecode(response.body);
        if (data is Map) {
          if (data.containsKey('errors')) {
            var msgs = (data['errors'] as Map).values.expand((e) => e).join("\n");
            throw Exception(msgs);
          }
          if (data.containsKey('message')) throw Exception(data['message']);
        }
      } catch (e) {
        if (e is Exception) rethrow;
      }
      throw Exception("Neispravno korisničko ime ili lozinka");
    }

    var lr = LoginResponse.fromJson(jsonDecode(response.body));

    Authorization.token = lr.token;
    Authorization.expiresAt = lr.expiresAt;
    Authorization.id = lr.user.id;
    Authorization.username = lr.user.korisnickoIme;
    Authorization.fullName = lr.user.fullName;
    Authorization.email = lr.user.email;
    Authorization.roles = lr.user.uloge;

    notifyListeners();
    return lr;
  }

  void logout() {
    Authorization.clear();
    notifyListeners();
  }
}
