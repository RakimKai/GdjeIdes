import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/korisnik.dart';
import 'package:gdjeides_admin/providers/korisnik_provider.dart';
import 'package:gdjeides_admin/providers/reports_provider.dart';
import 'package:gdjeides_admin/utils/file_export.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/empty_state.dart';
import 'package:gdjeides_admin/widgets/kpi_card.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';
import 'package:gdjeides_admin/widgets/search_input.dart';
import 'package:gdjeides_admin/widgets/status_chip.dart';

class KorisniciScreen extends StatefulWidget {
  const KorisniciScreen({super.key});
  @override
  State<KorisniciScreen> createState() => _KorisniciScreenState();
}

class _KorisniciScreenState extends State<KorisniciScreen> {
  List<Korisnik> _list = [];
  bool _loading = true;
  String _search = "";
  String? _statusFilter; // null | "Aktivan" | "Suspendovan"
  int _ukupno = 0;
  int _premium = 0;
  int _obrisani = 0;
  int _noviMjesec = 0;

  static const _avatarColors = [AppColors.primaryLightBg, Color(0xFFCCFBF1), Color(0xFFFCD9D5), AppColors.brandBlack, Color(0xFFE5E7EB)];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await context.read<KorisnikProvider>().get(filter: {
        if (_search.isNotEmpty) "Ime": _search,
        "PageSize": 100,
        "IncludeUloge": true,
      });
      final rep = await context.read<ReportsProvider>().getKorisnici();
      final now = DateTime.now();
      final novi = r.result.where((k) => k.datumRegistracije != null && now.difference(k.datumRegistracije!).inDays <= 7).length;
      if (!mounted) return;
      setState(() {
        _list = r.result;
        _ukupno = rep.ukupnoKorisnika;
        _premium = rep.premium;
        _obrisani = rep.obrisani;
        _noviMjesec = novi;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      selectedIndex: 4,
      child: ContentScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: "Korisnici",
              subtitle: "$_ukupno ukupno · $_noviMjesec novih u zadnjih 7 dana",
              actions: [
                SearchInput(width: 280, onChanged: (v) { _search = v; _load(); }),
                const NotificationBell(),
                SecondaryAction(label: "Izvezi CSV", icon: Icons.file_download_outlined,
                  onTap: () => FileExport.download(context, context.read<ReportsProvider>().csvKorisniciUrl(),
                    "korisnici-${DateTime.now().toIso8601String().substring(0, 10)}.csv")),
              ],
            ),
            GridView.count(
              crossAxisCount: 4, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 2.4,
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              children: [
                KpiCard(label: "Aktivni", value: Formatters.number(_ukupno - _obrisani), trendPercent: 2.3),
                KpiCard(label: "Novi (7 dana)", value: Formatters.number(_noviMjesec), trendPercent: 14, sparklineColor: AppColors.pink),
                KpiCard(label: "Premium", value: Formatters.number(_premium), trendPercent: 8, sparklineColor: AppColors.amber),
                KpiCard(label: "Suspendovani", value: Formatters.number(_obrisani), trendPercent: -4.2),
              ],
            ),
            const SizedBox(height: 16),
            Row(children: [
              SizedBox(width: 220, child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: DropdownButton<String?>(
                  value: _statusFilter, isExpanded: true, underline: const SizedBox(),
                  hint: const Text("Svi statusi", style: TextStyle(fontSize: 14)),
                  items: const [
                    DropdownMenuItem<String?>(value: null, child: Text("Svi statusi")),
                    DropdownMenuItem<String?>(value: "Aktivan", child: Text("Aktivan")),
                    DropdownMenuItem<String?>(value: "Suspendovan", child: Text("Suspendovan")),
                  ],
                  onChanged: (v) => setState(() => _statusFilter = v),
                ),
              )),
            ]),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              child: _loading
                  ? const Padding(padding: EdgeInsets.all(40), child: LoadingSpinner())
                  : _filtered().isEmpty ? const EmptyState(title: "Nema korisnika")
                      : DataTable(
                        headingRowColor: const WidgetStatePropertyAll(AppColors.scaffoldBg),
                        headingTextStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.5),
                        dataRowMinHeight: 60, dataRowMaxHeight: 70,
                        columnSpacing: 32,
                        dividerThickness: 0.5,
                        columns: const [
                          DataColumn(label: Text("")),
                          DataColumn(label: Text("IME I PREZIME")),
                          DataColumn(label: Text("EMAIL")),
                          DataColumn(label: Text("REGISTROVAN")),
                          DataColumn(label: Text("BROJ KUPOVINA"), numeric: true),
                          DataColumn(label: Text("STATUS")),
                          DataColumn(label: Text("")),
                        ],
                        rows: List.generate(_filtered().length, (i) {
                          final k = _filtered()[i];
                          final c = _avatarColors[i % _avatarColors.length];
                          return DataRow(cells: [
                            DataCell(CircleAvatar(radius: 18, backgroundColor: c,
                                child: c == AppColors.brandBlack
                                    ? const Icon(Icons.person, color: Colors.white, size: 16)
                                    : Text(k.ime.isEmpty ? "?" : k.ime[0], style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800)))),
                            DataCell(Text(k.fullName, style: const TextStyle(fontWeight: FontWeight.w700))),
                            DataCell(Text(k.email, style: const TextStyle(color: AppColors.textMuted))),
                            DataCell(Text(Formatters.date(k.datumRegistracije))),
                            DataCell(Text(Formatters.number(k.brojKupovina), style: const TextStyle(fontWeight: FontWeight.w700))),
                            DataCell(k.isDeleted ? StatusChip.suspendovan()
                                : k.isPremium ? StatusChip.premium() : StatusChip.aktivan()),
                            DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                              IconButton(tooltip: "Detalji", icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.textMuted), onPressed: () => _detail(k)),
                              IconButton(
                                tooltip: k.isDeleted ? "Aktiviraj" : "Suspenduj",
                                icon: Icon(k.isDeleted ? Icons.lock_open_rounded : Icons.lock_outline_rounded, size: 18, color: k.isDeleted ? AppColors.success : AppColors.danger),
                                onPressed: () => _toggle(k),
                              ),
                            ])),
                          ]);
                        }),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  List<Korisnik> _filtered() {
    if (_statusFilter == null) return _list;
    if (_statusFilter == "Suspendovan") return _list.where((k) => k.isDeleted).toList();
    return _list.where((k) => !k.isDeleted).toList();
  }

  Future<void> _toggle(Korisnik k) async {
    final akcija = k.isDeleted ? "aktivirati" : "suspendovati";
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: Text("Stvarno $akcija ${k.fullName}?"),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Otkaži")),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(akcija, style: TextStyle(color: k.isDeleted ? AppColors.success : AppColors.danger))),
      ],
    ));
    if (ok != true) return;
    try {
      final p = context.read<KorisnikProvider>();
      if (k.isDeleted) {
        await p.aktiviraj(k.id);
      } else {
        await p.suspenduj(k.id);
      }
      _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
    }
  }

  void _detail(Korisnik k) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(k.fullName),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            _row("Email", k.email),
            _row("Username", k.korisnickoIme),
            _row("Telefon", k.telefon ?? "—"),
            _row("Lokacija", k.lokacija ?? "—"),
            _row("Premium", k.isPremium ? "Da" : "Ne"),
            _row("Status", k.isDeleted ? "Suspendovan" : "Aktivan"),
            _row("Registrovan", Formatters.date(k.datumRegistracije)),
            _row("Uloge", k.uloge.join(", ")),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Zatvori"))],
      ),
    );
  }

  Widget _row(String l, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 100, child: Text(l, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))),
      Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600))),
    ]));
}
