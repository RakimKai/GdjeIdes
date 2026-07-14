import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/prijava.dart';
import 'package:gdjeides_admin/providers/prijava_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/empty_state.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';
import 'package:gdjeides_admin/widgets/search_input.dart';
import 'package:gdjeides_admin/widgets/status_chip.dart';

class PrijaveScreen extends StatefulWidget {
  const PrijaveScreen({super.key});
  @override
  State<PrijaveScreen> createState() => _PrijaveScreenState();
}

class _PrijaveScreenState extends State<PrijaveScreen> {
  List<Prijava> _list = [];
  bool _loading = true;
  String _search = "";

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await context.read<PrijavaProvider>().get(filter: {
        "PageSize": 100,
        "IncludeDetalji": true,
      });
      if (!mounted) return;
      setState(() { _list = r.result; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final naCekanju = _list.where((p) => p.status == "NaCekanju").length;
    final obradeno = _list.length - naCekanju;
    var visible = _list;
    if (_search.isNotEmpty) {
      visible = _list.where((p) => p.razlogLabel.toLowerCase().contains(_search.toLowerCase()) || p.prijavioIme.toLowerCase().contains(_search.toLowerCase())).toList();
    }
    return MasterScreen(
      selectedIndex: 7,
      child: ContentScaffold(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(
            title: "Prijave",
            subtitle: "$naCekanju na čekanju · $obradeno obrađeno",
            actions: [
              SearchInput(width: 280, onChanged: (v) => setState(() => _search = v)),
              const NotificationBell(),
            ],
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: _loading ? const Padding(padding: EdgeInsets.all(40), child: LoadingSpinner())
              : visible.isEmpty ? const EmptyState(title: "Nema prijava")
                : DataTable(
                  headingRowColor: const WidgetStatePropertyAll(AppColors.scaffoldBg),
                  headingTextStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.5),
                  dataRowMinHeight: 56, dataRowMaxHeight: 64,
                  columnSpacing: 24,
                  dividerThickness: 0.5,
                  columns: const [
                    DataColumn(label: Text("PRIJAVIO")),
                    DataColumn(label: Text("SADRŽAJ")),
                    DataColumn(label: Text("RAZLOG")),
                    DataColumn(label: Text("DATUM")),
                    DataColumn(label: Text("STATUS")),
                    DataColumn(label: Text("AKCIJE")),
                  ],
                  rows: visible.map((p) => DataRow(cells: [
                    DataCell(Text(p.prijavioIme, style: const TextStyle(fontWeight: FontWeight.w700))),
                    DataCell(SizedBox(width: 320, child: Text(p.sadrzaj, overflow: TextOverflow.ellipsis, style: const TextStyle(fontStyle: FontStyle.italic, color: AppColors.textDark)))),
                    DataCell(Text(p.razlogLabel)),
                    DataCell(Text(Formatters.date(p.datumPrijave))),
                    DataCell(StatusChip.fromPrijava(PrijavaStatus.fromString(p.status))),
                    DataCell(p.status == "NaCekanju" ? Row(mainAxisSize: MainAxisSize.min, children: [
                      ElevatedButton(
                        onPressed: () => _odobri(p),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                        child: const Text("Sakrij", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 6),
                      OutlinedButton(
                        onPressed: () => _odbij(p),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.textDark, side: const BorderSide(color: AppColors.border), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                        child: const Text("Odbiti", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ]) : const Text("Obrađeno", style: TextStyle(color: AppColors.textMuted))),
                  ])).toList(),
                ),
          ),
        ]),
      ),
    );
  }

  Future<void> _odobri(Prijava p) async {
    try { await context.read<PrijavaProvider>().odobri(p.id); _load(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", "")))); }
  }
  Future<void> _odbij(Prijava p) async {
    try { await context.read<PrijavaProvider>().odbij(p.id); _load(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", "")))); }
  }
}
