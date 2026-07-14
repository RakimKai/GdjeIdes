import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:gdjeides_mobile/screens/login_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('bs', null);
  runApp(const GdjeIdesMobile());
}

class GdjeIdesMobile extends StatelessWidget {
  const GdjeIdesMobile({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gdje Ideš',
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
