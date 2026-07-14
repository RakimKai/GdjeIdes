import 'package:http/http.dart' as http;
import 'package:gdjeides_admin/models/obavijest.dart';
import 'package:gdjeides_admin/providers/base_provider.dart';

class ObavijestProvider extends BaseProvider<Obavijest> {
  ObavijestProvider() : super("obavijesti");
  @override
  Obavijest fromJson(data) => Obavijest.fromJson(data);

  Future<void> sveProcitano() async {
    await http.put(Uri.parse("${baseUrl}obavijesti/sve-procitano"), headers: createHeaders());
  }
}
