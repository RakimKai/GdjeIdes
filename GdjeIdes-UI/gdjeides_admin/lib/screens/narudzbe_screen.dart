import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/narudzba.dart';
import 'package:gdjeides_admin/providers/narudzba_provider.dart';
import 'package:gdjeides_admin/providers/reports_provider.dart';
import 'package:gdjeides_admin/utils/file_export.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/empty_state.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';
import 'package:gdjeides_admin/widgets/search_input.dart';
import 'package:gdjeides_admin/widgets/status_chip.dart';

class NarudzbeScreen extends StatefulWidget {
  const NarudzbeScreen({super.key});
  @override
  State<NarudzbeScreen> createState() => _NarudzbeScreenState();
}

class _NarudzbeScreenState extends State<NarudzbeScreen> {
  List<Narudzba> _list = [];
  bool _loading = true;
  String _search = "";
  String? _status;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await context.read<NarudzbaProvider>().get(filter: {
        if (_search.isNotEmpty) "BrojNarudzbe": _search,
        if (_status != null) "Status": _status!,
        "PageSize": 100,
        "IncludeStavke": true,
      });
      if (!mounted) return;
      setState(() { _list = r.result; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  double _sum(bool Function(Narudzba) f) => _list.where(f).fold(0.0, (s, n) => s + n.ukupanIznos);

  @override
  Widget build(BuildContext context) {
    final prihod = _sum((n) => n.status == "Paid");

    return MasterScreen(
      selectedIndex: 5,
      child: ContentScaffold(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(
            title: "Narudžbe",
            subtitle: "${_list.length} narudžbi · ${Formatters.moneyShort(prihod)} prihoda",
            actions: [
              SearchInput(width: 280, onChanged: (v) { _search = v; _load(); }),
              const NotificationBell(),
              SecondaryAction(label: "Izvoz CSV", icon: Icons.file_download_outlined,
                onTap: () => FileExport.download(context, context.read<ReportsProvider>().csvProdajaUrl(),
                  "narudzbe-${DateTime.now().toIso8601String().substring(0, 10)}.csv")),
            ],
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: TextField(
                onChanged: (v) { _search = v; _load(); },
                decoration: const InputDecoration(border: InputBorder.none, hintText: "ID narudžbe...", icon: Icon(Icons.search, size: 18, color: AppColors.textMuted)),
              ),
            )),
            const SizedBox(width: 12),
            SizedBox(width: 200, child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: DropdownButton<String?>(
                value: _status, isExpanded: true, underline: const SizedBox(),
                hint: const Text("Svi statusi", style: TextStyle(fontSize: 14)),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text("Svi statusi")),
                  ...NarudzbaStatus.values.map((s) => DropdownMenuItem<String?>(value: s.key, child: Text(s.label))),
                ],
                onChanged: (v) { setState(() => _status = v); _load(); },
              ),
            )),
          ]),
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            child: _loading ? const Padding(padding: EdgeInsets.all(40), child: LoadingSpinner())
              : _list.isEmpty ? const EmptyState(title: "Nema narudžbi")
                : DataTable(
                  headingRowColor: const WidgetStatePropertyAll(AppColors.scaffoldBg),
                  headingTextStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.5),
                  dataRowMinHeight: 56, dataRowMaxHeight: 64,
                  columnSpacing: 24,
                  dividerThickness: 0.5,
                  columns: const [
                    DataColumn(label: Text("ID NARUDŽBE")),
                    DataColumn(label: Text("KUPAC")),
                    DataColumn(label: Text("DOGAĐAJ")),
                    DataColumn(label: Text("KARTE")),
                    DataColumn(label: Text("IZNOS"), numeric: true),
                    DataColumn(label: Text("STATUS")),
                    DataColumn(label: Text("DATUM")),
                    DataColumn(label: Text("")),
                  ],
                  rows: _list.map((n) => DataRow(cells: [
                    DataCell(Text(n.brojNarudzbe, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontFamily: 'monospace'))),
                    DataCell(Text(n.kupacIme, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(SizedBox(width: 220, child: Text(n.dogadjajiSummary, overflow: TextOverflow.ellipsis))),
                    DataCell(Text(n.karteSummary, style: const TextStyle(color: AppColors.textMuted))),
                    DataCell(Text(Formatters.money(n.ukupanIznos), style: const TextStyle(fontWeight: FontWeight.w700))),
                    DataCell(StatusChip.fromNarudzba(NarudzbaStatus.fromString(n.status))),
                    DataCell(Text(Formatters.date(n.datumNarudzbe))),
                    DataCell(PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textMuted),
                      onSelected: (action) => _action(n, action),
                      itemBuilder: (_) => [
                        if (n.status == "Pending") const PopupMenuItem(value: "paid", child: Text("Označi plaćenom")),
                        if (n.status == "Pending") const PopupMenuItem(value: "cancel", child: Text("Otkaži", style: TextStyle(color: AppColors.danger))),
                        if (n.status == "Paid") const PopupMenuItem(value: "refund", child: Text("Refundiraj")),
                      ],
                    )),
                  ])).toList(),
                ),
          ),
        ]),
      ),
    );
  }

  Future<void> _action(Narudzba n, String action) async {
    // Sve akcije nad narudžbama su nepovratne — traži potvrdu.
    String naslov, poruka, cta;
    Color ctaColor;
    switch (action) {
      case "paid":
        naslov = "Označiti narudžbu kao plaćenu?";
        poruka = "Narudžba ${n.brojNarudzbe} će biti označena kao PLAĆENA. Ova akcija se ne može poništiti.";
        cta = "Označi plaćeno";
        ctaColor = AppColors.success;
        break;
      case "refund":
        naslov = "Refundirati narudžbu?";
        poruka = "Narudžba ${n.brojNarudzbe} (${Formatters.money(n.ukupanIznos)}) će biti REFUNDIRANA. Ova akcija je nepovratna i sredstva će biti vraćena kupcu.";
        cta = "Refundiraj";
        ctaColor = AppColors.danger;
        break;
      case "cancel":
        naslov = "Otkazati narudžbu?";
        poruka = "Narudžba ${n.brojNarudzbe} će biti OTKAZANA. Ova akcija je nepovratna.";
        cta = "Otkaži narudžbu";
        ctaColor = AppColors.danger;
        break;
      default:
        return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        icon: Icon(action == "paid" ? Icons.check_circle_outline : Icons.warning_amber_rounded, color: ctaColor, size: 40),
        title: Text(naslov),
        content: Text(poruka),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Nazad")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(cta, style: TextStyle(color: ctaColor, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (ok != true) return;

    final p = context.read<NarudzbaProvider>();
    try {
      switch (action) {
        case "paid": await p.oznaciPlaceno(n.id); break;
        case "refund": await p.refundiraj(n.id); break;
        case "cancel": await p.otkazi(n.id); break;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(action == "paid"
              ? "Narudžba ${n.brojNarudzbe} označena kao plaćena"
              : action == "refund"
                  ? "Narudžba ${n.brojNarudzbe} je refundirana"
                  : "Narudžba ${n.brojNarudzbe} je otkazana"),
          backgroundColor: AppColors.success,
        ));
      }
      _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
    }
  }
}
