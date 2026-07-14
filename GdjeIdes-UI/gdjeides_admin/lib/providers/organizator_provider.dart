import 'package:gdjeides_admin/models/organizator.dart';
import 'package:gdjeides_admin/providers/base_provider.dart';

class OrganizatorProvider extends BaseProvider<Organizator> {
  OrganizatorProvider() : super("organizatori");
  @override
  Organizator fromJson(data) => Organizator.fromJson(data);
}

class KategorijaProvider extends BaseProvider<Kategorija> {
  KategorijaProvider() : super("kategorije");
  @override
  Kategorija fromJson(data) => Kategorija.fromJson(data);
}
