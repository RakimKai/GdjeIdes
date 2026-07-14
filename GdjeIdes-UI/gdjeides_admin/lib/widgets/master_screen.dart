import 'package:flutter/material.dart';
import 'package:gdjeides_admin/screens/login_screen.dart';
import 'package:gdjeides_admin/screens/home_screen.dart';
import 'package:gdjeides_admin/screens/dogadjaji_screen.dart';
import 'package:gdjeides_admin/screens/mjesta_screen.dart';
import 'package:gdjeides_admin/screens/izvodjaci_screen.dart';
import 'package:gdjeides_admin/screens/korisnici_screen.dart';
import 'package:gdjeides_admin/screens/vijesti_screen.dart';
import 'package:gdjeides_admin/screens/narudzbe_screen.dart';
import 'package:gdjeides_admin/screens/prijave_screen.dart';
import 'package:gdjeides_admin/screens/analitika_screen.dart';
import 'package:gdjeides_admin/screens/kategorije_screen.dart';
import 'package:gdjeides_admin/screens/organizatori_screen.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/brand_mark.dart';

class MasterScreen extends StatelessWidget {
  final Widget child;
  final int selectedIndex;
  const MasterScreen({super.key, required this.child, required this.selectedIndex});

  static final List<_MenuItem> menu = [
    _MenuItem("Komandna tabla", Icons.home_outlined, (_) => const HomeScreen()),
    _MenuItem("Događaji", Icons.calendar_today_outlined, (_) => const DogadjajiScreen()),
    _MenuItem("Mjesta", Icons.place_outlined, (_) => const MjestaScreen()),
    _MenuItem("Izvođači", Icons.music_note_outlined, (_) => const IzvodjaciScreen()),
    _MenuItem("Korisnici", Icons.people_outline, (_) => const KorisniciScreen()),
    _MenuItem("Narudžbe", Icons.receipt_long_outlined, (_) => const NarudzbeScreen()),
    _MenuItem("Vijesti", Icons.feed_outlined, (_) => const VijestiScreen()),
    _MenuItem("Prijave", Icons.flag_outlined, (_) => const PrijaveScreen()),
    _MenuItem("Analitika", Icons.bar_chart_outlined, (_) => const AnalitikaScreen()),
    _MenuItem("Kategorije", Icons.category_outlined, (_) => const KategorijeScreen()),
    _MenuItem("Organizatori", Icons.business_outlined, (_) => const OrganizatoriScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Sidebar(selectedIndex: selectedIndex),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  final Widget Function(BuildContext) build;
  const _MenuItem(this.title, this.icon, this.build);
}

class _Sidebar extends StatelessWidget {
  final int selectedIndex;
  const _Sidebar({required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: PageWidths.sidebar,
      color: AppColors.sidebarBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Brand
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            child: Row(
              children: [
                const BrandMark(size: 40),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Gdje Ideš?",
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.textDark, height: 1.0)),
                    const SizedBox(height: 4),
                    Text("ADMIN PANEL",
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: AppColors.textMuted)),
                  ],
                ),
              ],
            ),
          ),
          // Menu items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: List.generate(MasterScreen.menu.length, (i) {
                final item = MasterScreen.menu[i];
                final selected = i == selectedIndex;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      if (selected) return;
                      Navigator.of(context).pushReplacement(
                        PageRouteBuilder(
                          pageBuilder: (ctx, __, ___) => item.build(ctx),
                          transitionDuration: const Duration(milliseconds: 180),
                          transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primaryLightBg : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(item.icon, size: 20, color: selected ? AppColors.primary : AppColors.textMuted),
                          const SizedBox(width: 12),
                          Text(item.title, style: TextStyle(
                            fontSize: 14,
                            color: selected ? AppColors.primary : AppColors.textDark,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          )),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          // User footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderLight)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primaryLightBg,
                  child: Text(
                    (Authorization.fullName ?? "A").substring(0, 1).toUpperCase(),
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Authorization.fullName ?? "Admin",
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textDark, fontSize: 13),
                          overflow: TextOverflow.ellipsis),
                      Text(Authorization.roles.contains("Administrator") ? "Super Admin" : (Authorization.roles.isEmpty ? "" : Authorization.roles.first),
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: "Odjava",
                  icon: const Icon(Icons.logout_rounded, size: 18, color: AppColors.textMuted),
                  onPressed: () {
                    Authorization.clear();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (r) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ContentScaffold extends StatelessWidget {
  final Widget child;
  const ContentScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: PageWidths.maxContent),
        child: child,
      ),
    );
  }
}
