import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/event_card.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class RezultatiScreen extends StatefulWidget {
  final String query;
  final int? kategorijaId;
  final List<Dogadjaj>? initialResults;
  const RezultatiScreen({super.key, required this.query, this.kategorijaId, this.initialResults});
  @override
  State<RezultatiScreen> createState() => _RezultatiScreenState();
}

class _RezultatiScreenState extends State<RezultatiScreen> {
  List<Dogadjaj> _data = [];
  bool _loading = true;
  RangeValues _cijene = const RangeValues(0, 500);
  final Set<String> _kategorije = {};
  DateTime? _datumOd;
  DateTime? _datumDo;
  String _sortBy = "datum-asc"; // datum-asc | cijena-asc | cijena-desc | popularnost

  static const _sortOpcije = <String, String>{
    "datum-asc": "Datum ↑",
    "cijena-asc": "Cijena ↑",
    "cijena-desc": "Cijena ↓",
    "popularnost": "Popularnost",
  };

  @override
  void initState() {
    super.initState();
    if (widget.initialResults != null) {
      _data = widget.initialResults!;
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final params = <String, dynamic>{
        "Naziv": widget.query,
        if (widget.kategorijaId != null) "KategorijaId": widget.kategorijaId,
        "PageSize": 50,
        "SortBy": _sortBy,
      };
      if (_cijene.start > 0) params["CijenaOd"] = _cijene.start.round();
      if (_cijene.end < 500) params["CijenaDo"] = _cijene.end.round();
      if (_kategorije.isNotEmpty) params["KategorijeIds"] = _kategorije.join(",");
      if (_datumOd != null) params["DatumOd"] = _datumOd!.toIso8601String();
      if (_datumDo != null) params["DatumDo"] = _datumDo!.toIso8601String();
      final r = await Api.get("dogadjaji", params);
      if (!mounted) return;
      setState(() {
        _data = ((r['results'] ?? []) as List).map((e) => Dogadjaj.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark,
        title: Text("\"${widget.query}\"", style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [IconButton(icon: const Icon(Icons.tune_rounded), onPressed: _filteri)],
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(children: [
            Expanded(child: Text("${_data.length} rezultata za \"${widget.query}\"", style: const TextStyle(color: AppColors.textMuted, fontSize: 13))),
            DropdownButton<String>(
              value: _sortBy,
              underline: const SizedBox.shrink(),
              icon: const Icon(Icons.sort, size: 16, color: AppColors.primary),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13),
              items: _sortOpcije.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() => _sortBy = v);
                _load();
              },
            ),
          ])),
        Expanded(child: _loading ? const AppLoading()
          : _data.isEmpty ? const EmptyHint(title: "Nema rezultata")
          : ListView.builder(
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: _data.length,
            itemBuilder: (_, i) => EventListTile(d: _data[i], colorIndex: i),
          )),
      ]),
    );
  }

  void _filteri() {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(builder: (_, setLocal) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Text("Filteri", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
            TextButton(onPressed: () { setLocal(() {
              _cijene = const RangeValues(0, 500);
              _kategorije.clear();
              _datumOd = null; _datumDo = null;
            }); }, child: const Text("Obrisati sve", style: TextStyle(color: AppColors.textMuted))),
          ]),
          const SizedBox(height: 16),
          const Text("CIJENA (KM)", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5)),
          RangeSlider(values: _cijene, min: 0, max: 500, divisions: 50,
            labels: RangeLabels("${_cijene.start.round()}", "${_cijene.end.round()}"),
            activeColor: AppColors.primary, inactiveColor: AppColors.borderLight,
            onChanged: (v) => setLocal(() => _cijene = v)),
          Row(children: [
            Text("${_cijene.start.round()} KM", style: const TextStyle(color: AppColors.textMuted)),
            const Spacer(),
            Text("${_cijene.end.round()} KM", style: const TextStyle(color: AppColors.textMuted)),
          ]),
          const SizedBox(height: 16),
          const Text("DATUM", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () async {
                final d = await showDatePicker(context: context,
                  initialDate: _datumOd ?? DateTime.now(),
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 730)));
                if (d != null) setLocal(() => _datumOd = d);
              },
              icon: const Icon(Icons.calendar_month_outlined, size: 16),
              label: Text(_datumOd == null ? "Od" : "${_datumOd!.day}.${_datumOd!.month}.${_datumOd!.year}"),
            )),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(
              onPressed: () async {
                final d = await showDatePicker(context: context,
                  initialDate: _datumDo ?? (_datumOd ?? DateTime.now()),
                  firstDate: _datumOd ?? DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 730)));
                if (d != null) setLocal(() => _datumDo = d);
              },
              icon: const Icon(Icons.calendar_month_outlined, size: 16),
              label: Text(_datumDo == null ? "Do" : "${_datumDo!.day}.${_datumDo!.month}.${_datumDo!.year}"),
            )),
          ]),
          const SizedBox(height: 16),
          const Text("KATEGORIJE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: ["Muzika", "Pozorište", "Sport", "Festival", "Komedija"].map((k) {
            final sel = _kategorije.contains(k);
            return GestureDetector(
              onTap: () => setLocal(() => sel ? _kategorije.remove(k) : _kategorije.add(k)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: sel ? AppColors.primary : Colors.white, borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: sel ? AppColors.primary : AppColors.border)),
                child: Text(k, style: TextStyle(color: sel ? Colors.white : AppColors.textDark, fontWeight: FontWeight.w600, fontSize: 12)),
              ),
            );
          }).toList()),
          const SizedBox(height: 24),
          PrimaryBtn(label: "Primijeniti", onTap: () { Navigator.pop(context); _load(); }),
        ]),
      )),
    );
  }
}
