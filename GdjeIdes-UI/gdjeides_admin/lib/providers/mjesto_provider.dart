import 'package:gdjeides_admin/models/mjesto.dart';
import 'package:gdjeides_admin/providers/base_provider.dart';

class MjestoProvider extends BaseProvider<Mjesto> {
  MjestoProvider() : super("mjesta");
  @override
  Mjesto fromJson(data) => Mjesto.fromJson(data);
}
