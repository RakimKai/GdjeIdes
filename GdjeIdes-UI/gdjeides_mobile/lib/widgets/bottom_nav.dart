import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/screens/karte_screen.dart';
import 'package:gdjeides_mobile/screens/pocetna_screen.dart';
import 'package:gdjeides_mobile/screens/pretraga_screen.dart';
import 'package:gdjeides_mobile/screens/profil_screen.dart';
import 'package:gdjeides_mobile/screens/recenzije_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';

class MobileShell extends StatelessWidget {
  final int index;
  final Widget child;
  final Widget? floatingActionButton;
  const MobileShell({super.key, required this.index, required this.child, this.floatingActionButton});

  void _go(BuildContext context, int i) {
    if (i == index) return;
    final Widget target = switch (i) {
      0 => const PocetnaScreen(),
      1 => const PretragaScreen(),
      2 => const KarteScreen(),
      3 => const RecenzijeScreen(),
      _ => const ProfilScreen(),
    };
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => target,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(child: child),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: index,
        onTap: (i) => _go(context, i),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_rounded), label: "Početna"),
          BottomNavigationBarItem(icon: Icon(Icons.search_outlined), activeIcon: Icon(Icons.search_rounded), label: "Pretraga"),
          BottomNavigationBarItem(icon: Icon(Icons.confirmation_number_outlined), activeIcon: Icon(Icons.confirmation_number_rounded), label: "Karte"),
          BottomNavigationBarItem(icon: Icon(Icons.star_outline_rounded), activeIcon: Icon(Icons.star_rounded), label: "Recenzije"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), activeIcon: Icon(Icons.person_rounded), label: "Profil"),
        ],
      ),
    );
  }
}
