import 'package:gdjeides_admin/models/izvodjac.dart';
import 'package:gdjeides_admin/providers/base_provider.dart';

class IzvodjacProvider extends BaseProvider<Izvodjac> {
  IzvodjacProvider() : super("izvodjaci");
  @override
  Izvodjac fromJson(data) => Izvodjac.fromJson(data);
}
