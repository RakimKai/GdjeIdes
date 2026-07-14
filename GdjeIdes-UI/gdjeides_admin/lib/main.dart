import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/providers/auth_provider.dart';
import 'package:gdjeides_admin/providers/dogadjaj_provider.dart';
import 'package:gdjeides_admin/providers/izvodjac_provider.dart';
import 'package:gdjeides_admin/providers/korisnik_provider.dart';
import 'package:gdjeides_admin/providers/mjesto_provider.dart';
import 'package:gdjeides_admin/providers/narudzba_provider.dart';
import 'package:gdjeides_admin/providers/obavijest_provider.dart';
import 'package:gdjeides_admin/providers/organizator_provider.dart';
import 'package:gdjeides_admin/providers/prijava_provider.dart';
import 'package:gdjeides_admin/providers/reports_provider.dart';
import 'package:gdjeides_admin/providers/tip_karte_provider.dart';
import 'package:gdjeides_admin/providers/vijest_provider.dart';
import 'package:gdjeides_admin/screens/login_screen.dart';
import 'package:gdjeides_admin/utils/util.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('bs', null);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DogadjajProvider()),
        ChangeNotifierProvider(create: (_) => MjestoProvider()),
        ChangeNotifierProvider(create: (_) => IzvodjacProvider()),
        ChangeNotifierProvider(create: (_) => OrganizatorProvider()),
        ChangeNotifierProvider(create: (_) => KategorijaProvider()),
        ChangeNotifierProvider(create: (_) => KorisnikProvider()),
        ChangeNotifierProvider(create: (_) => VijestProvider()),
        ChangeNotifierProvider(create: (_) => NarudzbaProvider()),
        ChangeNotifierProvider(create: (_) => ObavijestProvider()),
        ChangeNotifierProvider(create: (_) => PrijavaProvider()),
        ChangeNotifierProvider(create: (_) => ReportsProvider()),
        ChangeNotifierProvider(create: (_) => TipKarteProvider()),
      ],
      child: const GdjeIdesAdminApp(),
    ),
  );
}

class GdjeIdesAdminApp extends StatelessWidget {
  const GdjeIdesAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gdje Ideš — Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: Brightness.light),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.scaffoldBg,
      ),
      home: const LoginScreen(),
    );
  }
}
