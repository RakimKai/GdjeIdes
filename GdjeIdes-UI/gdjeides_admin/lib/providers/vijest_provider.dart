import 'package:gdjeides_admin/models/vijest.dart';
import 'package:gdjeides_admin/providers/base_provider.dart';

class VijestProvider extends BaseProvider<Vijest> {
  VijestProvider() : super("vijesti");
  @override
  Vijest fromJson(data) => Vijest.fromJson(data);
}
