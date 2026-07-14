import 'package:gdjeides_admin/models/dogadjaj.dart';
import 'package:gdjeides_admin/providers/base_provider.dart';

class DogadjajProvider extends BaseProvider<Dogadjaj> {
  DogadjajProvider() : super("dogadjaji");
  @override
  Dogadjaj fromJson(data) => Dogadjaj.fromJson(data);
}
