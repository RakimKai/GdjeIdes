import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:gdjeides_admin/models/dogadjaj.dart';
import 'package:gdjeides_admin/models/organizator.dart';
import 'package:gdjeides_admin/providers/dogadjaj_provider.dart';
import 'package:gdjeides_admin/providers/organizator_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/empty_state.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';
import 'package:gdjeides_admin/widgets/search_input.dart';
import 'package:gdjeides_admin/widgets/status_chip.dart';
import 'package:gdjeides_admin/widgets/dogadjaj_form.dart';

class DogadjajiScreen extends StatefulWidget {
  const DogadjajiScreen({super.key});
  @override
  State<DogadjajiScreen> createState() => _DogadjajiScreenState();
}

class _DogadjajiScreenState extends State<DogadjajiScreen> {
  List<Dogadjaj> _list = [];
  List<Kategorija> _kategorije = [];
  int _count = 0;
  bool _loading = true;
  String _search = "";
  int? _kategorijaFilter;
  String? _statusFilter;
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _loadKategorije();
    _load();
  }

  Future<void> _loadKategorije() async {
    try {
      final r = await context.read<KategorijaProvider>().get(filter: {"PageSize": 200});
      if (!mounted) return;
      setState(() => _kategorije = r.result);
    } catch (_) {}
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await context.read<DogadjajProvider>().get(filter: {
        if (_search.isNotEmpty) "Naziv": _search,
        if (_kategorijaFilter != null) "KategorijaId": _kategorijaFilter!,
        if (_statusFilter != null) "Status": _statusFilter!,
        if (_dateRange != null) "DatumOd": _dateRange!.start.toIso8601String(),
        if (_dateRange != null) "DatumDo": _dateRange!.end.toIso8601String(),
        "Page": 1,
        "PageSize": 50,
      });
      if (!mounted) return;
      setState(() {
        _list = r.result;
        _count = r.count;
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
      selectedIndex: 1,
      child: ContentScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: "Događaji",
              subtitle: "$_count registrovanih događaja",
              actions: [
                SearchInput(width: 280, onChanged: (v) {
                  _search = v;
                  _load();
                }),
                const NotificationBell(),
                PrimaryAction(
                  label: "Novi događaj",
                  onTap: () async {
                    await _openForm(null);
                    _load();
                  },
                ),
              ],
            ),
            _filtersRow(),
            const SizedBox(height: 12),
            AppCard(
              padding: const EdgeInsets.all(0),
              child: _loading
                  ? const Padding(padding: EdgeInsets.all(40), child: LoadingSpinner())
                  : _list.isEmpty
                      ? const EmptyState(title: "Nema događaja", message: "Dodajte prvi događaj klikom na 'Novi događaj'.")
                      : _table(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filtersRow() {
    return Row(children: [
      SizedBox(width: 220, child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: DropdownButton<int?>(
          value: _kategorijaFilter, isExpanded: true, underline: const SizedBox(),
          hint: const Text("Sve kategorije", style: TextStyle(fontSize: 14)),
          items: [
            const DropdownMenuItem<int?>(value: null, child: Text("Sve kategorije")),
            ..._kategorije.map((k) => DropdownMenuItem<int?>(value: k.id, child: Text(k.naziv))),
          ],
          onChanged: (v) { setState(() => _kategorijaFilter = v); _load(); },
        ),
      )),
      const SizedBox(width: 12),
      SizedBox(width: 200, child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: DropdownButton<String?>(
          value: _statusFilter, isExpanded: true, underline: const SizedBox(),
          hint: const Text("Svi statusi", style: TextStyle(fontSize: 14)),
          items: const [
            DropdownMenuItem<String?>(value: null, child: Text("Svi statusi")),
            DropdownMenuItem<String?>(value: "Aktivan", child: Text("Aktivan")),
            DropdownMenuItem<String?>(value: "Nacrt", child: Text("Nacrt")),
            DropdownMenuItem<String?>(value: "Završen", child: Text("Završen")),
            DropdownMenuItem<String?>(value: "Otkazan", child: Text("Otkazan")),
          ],
          onChanged: (v) { setState(() => _statusFilter = v); _load(); },
        ),
      )),
      const SizedBox(width: 12),
      Expanded(child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: InkWell(
          onTap: () async {
            final now = DateTime.now();
            final r = await showDateRangePicker(
              context: context,
              firstDate: DateTime(now.year - 2),
              lastDate: DateTime(now.year + 3),
              initialDateRange: _dateRange,
            );
            if (r != null) { setState(() => _dateRange = r); _load(); }
          },
          child: Row(children: [
            const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textMuted),
            const SizedBox(width: 8),
            Expanded(child: Text(
              _dateRange == null ? "Odaberi period..." : "${Formatters.date(_dateRange!.start)} — ${Formatters.date(_dateRange!.end)}",
              style: const TextStyle(fontSize: 14),
            )),
            if (_dateRange != null) IconButton(
              icon: const Icon(Icons.close, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () { setState(() => _dateRange = null); _load(); },
            ),
          ]),
        ),
      )),
    ]);
  }

  Widget _posterThumb(Dogadjaj d) {
    final p = d.posterPath;
    if (p == null || p.isEmpty) {
      return Container(width: 40, height: 40,
        decoration: BoxDecoration(color: AppColors.borderLight, borderRadius: BorderRadius.circular(6)),
        child: const Icon(Icons.image_outlined, size: 18, color: AppColors.textMuted));
    }
    ImageProvider? img;
    try {
      if (p.startsWith("data:")) img = MemoryImage(base64Decode(p.split(",").last));
      else if (p.startsWith("http")) img = NetworkImage(p);
    } catch (_) {}
    return Container(width: 40, height: 40,
      decoration: BoxDecoration(
        color: AppColors.borderLight,
        borderRadius: BorderRadius.circular(6),
        image: img != null ? DecorationImage(image: img, fit: BoxFit.cover) : null,
      ),
      child: img == null ? const Icon(Icons.image_outlined, size: 18, color: AppColors.textMuted) : null,
    );
  }

  Widget _table() {
    return DataTable(
      headingRowColor: WidgetStatePropertyAll(AppColors.scaffoldBg),
      headingTextStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.5),
      dataRowMinHeight: 56, dataRowMaxHeight: 64,
      columnSpacing: 24,
      dividerThickness: 0.5,
      columns: const [
        DataColumn(label: Text("POSTER")),
        DataColumn(label: Text("NAZIV")),
        DataColumn(label: Text("DATUM")),
        DataColumn(label: Text("MJESTO")),
        DataColumn(label: Text("KATEGORIJA")),
        DataColumn(label: Text("PRODANO / KAPACITET")),
        DataColumn(label: Text("STATUS")),
        DataColumn(label: Text("AKCIJE")),
      ],
      rows: _list.map((d) => DataRow(cells: [
        DataCell(_posterThumb(d)),
        DataCell(Text(d.naziv, style: const TextStyle(fontWeight: FontWeight.w600))),
        DataCell(Text(Formatters.date(d.datum))),
        DataCell(Text(d.mjestoNaziv ?? "—", style: const TextStyle(color: AppColors.textMuted))),
        DataCell(Text(d.kategorijaNaziv ?? "—", style: const TextStyle(color: AppColors.textMuted))),
        DataCell(Text(d.ukupanKapacitet != null
          ? "${d.brojProdanihKarata} / ${d.ukupanKapacitet}"
          : d.brojProdanihKarata.toString())),
        DataCell(_statusChip(d.status)),
        DataCell(Row(children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted),
            onPressed: () async { await _openForm(d); _load(); },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
            onPressed: () => _delete(d),
          ),
        ])),
      ])).toList(),
    );
  }

  Widget _statusChip(String status) {
    switch (status) {
      case "Aktivan": return StatusChip.aktivan();
      case "Nacrt": return StatusChip.nacrt();
      case "Završen": return const StatusChip(label: "Završen", color: AppColors.textMuted, bg: AppColors.borderLight);
      case "Otkazan": return const StatusChip(label: "Otkazan", color: AppColors.danger, bg: AppColors.dangerBg);
      default: return StatusChip(label: status, color: AppColors.textMuted, bg: AppColors.borderLight);
    }
  }

  Future<void> _delete(Dogadjaj d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Obrisati događaj?"),
        content: Text("Stvarno obrisati '${d.naziv}'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Otkaži")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Obriši", style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (ok == true) {
      try {
        await context.read<DogadjajProvider>().delete(d.id);
        _load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
      }
    }
  }

  Future<void> _openForm(Dogadjaj? edit) async {
    await showDialog(
      context: context,
      builder: (_) => DogadjajFormDialog(edit: edit),
    );
  }
}
