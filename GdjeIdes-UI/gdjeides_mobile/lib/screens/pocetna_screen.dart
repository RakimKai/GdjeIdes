import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/obavijesti_screen.dart';
import 'package:gdjeides_mobile/screens/rezultati_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/bottom_nav.dart';
import 'package:gdjeides_mobile/widgets/event_card.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class PocetnaScreen extends StatefulWidget {
  const PocetnaScreen({super.key});
  @override
  State<PocetnaScreen> createState() => _PocetnaScreenState();
}

class _PocetnaScreenState extends State<PocetnaScreen> {
  List<Dogadjaj> _trending = [];
  List<Dogadjaj> _nearby = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final t = await Api.get("recommender/trending", {"count": 10});
      final n = await Api.get("dogadjaji", {"PageSize": 10, "DatumOd": DateTime.now().toIso8601String()});
      if (!mounted) return;
      setState(() {
        _trending = (t as List).map((e) => Dogadjaj.fromJson(e)).toList();
        _nearby = ((n['results'] ?? []) as List).map((e) => Dogadjaj.fromJson(e)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString().replaceAll("Exception: ", ""); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MobileShell(
      index: 0,
      child: _loading ? const AppLoading(message: "Učitavanje...")
        : _error != null ? AppError(message: _error!, onRetry: _load)
        : RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _load,
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text("Dobro došli, ${Authorization.fullName?.split(" ").first ?? ""}",
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    const Text("Šta se dešava?", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                  ])),
                  RoundIconBtn(icon: Icons.notifications_none_rounded, hasDot: true,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ObavijestiScreen()))),
                ]),
              ),
              SectionTitle(title: "U trendu ove sedmice", action: "Sve", onAction: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => RezultatiScreen(initialResults: _trending, query: "U trendu")));
              }),
              SizedBox(height: 280, child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _trending.length,
                itemBuilder: (_, i) => EventTallCard(d: _trending[i], colorIndex: i),
              )),
              const SectionTitle(title: "Događaji u blizini"),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(children: [
                  Icon(Icons.place_outlined, size: 14, color: AppColors.textMuted),
                  SizedBox(width: 4),
                  Text("Sarajevo", style: TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w600)),
                ]),
              ),
              const SizedBox(height: 4),
              ...List.generate(_nearby.length, (i) => EventListTile(d: _nearby[i], colorIndex: i + 2)),
              const SizedBox(height: 24),
            ],
          ),
        ),
    );
  }
}
