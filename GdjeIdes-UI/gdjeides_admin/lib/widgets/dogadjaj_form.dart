// Forma za kreiranje/uređivanje događaja sa 3 taba: Osnovno / Karte / Preview.
// Pokriva live preview (proposal 4.1.4), TipoviKarata management, image picker.
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/dogadjaj.dart';
import 'package:gdjeides_admin/models/izvodjac.dart';
import 'package:gdjeides_admin/models/mjesto.dart';
import 'package:gdjeides_admin/models/organizator.dart';
import 'package:gdjeides_admin/providers/dogadjaj_provider.dart';
import 'package:gdjeides_admin/providers/izvodjac_provider.dart';
import 'package:gdjeides_admin/providers/mjesto_provider.dart';
import 'package:gdjeides_admin/providers/organizator_provider.dart' show OrganizatorProvider, KategorijaProvider;
import 'package:gdjeides_admin/providers/tip_karte_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/custom_input.dart';

class DogadjajFormDialog extends StatefulWidget {
  final Dogadjaj? edit;
  const DogadjajFormDialog({super.key, this.edit});
  @override
  State<DogadjajFormDialog> createState() => _DogadjajFormDialogState();
}

class _DogadjajFormDialogState extends State<DogadjajFormDialog> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TabController _tab;
  late TextEditingController _naziv, _kratakOpis, _opis, _vrijeme;
  DateTime _datum = DateTime.now().add(const Duration(days: 7));
  String _status = "Aktivan";
  int? _mjestoId;
  int? _organizatorId;
  int? _kategorijaId;
  List<Kategorija> _kategorije = [];
  String? _posterDataUrl;
  List<Mjesto> _mjesta = [];
  List<Organizator> _organizatori = [];
  List<Izvodjac> _sviIzvodjaci = [];
  final Set<int> _selectedIzvodjaci = {};
  final List<String> _dodatneSlike = [];
  List<TipKarteForm> _tipovi = [];
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    final e = widget.edit;
    _naziv = TextEditingController(text: e?.naziv ?? "");
    _kratakOpis = TextEditingController(text: e?.kratakOpis ?? "");
    _opis = TextEditingController(text: e?.opis ?? "");
    _vrijeme = TextEditingController(text: e?.vrijeme.substring(0, 5) ?? "20:00");
    _datum = e?.datum ?? DateTime.now().add(const Duration(days: 7));
    _status = e?.status ?? "Aktivan";
    _mjestoId = e?.mjestoId;
    _organizatorId = e?.organizatorId;
    _kategorijaId = e?.kategorijaId;
    _posterDataUrl = e?.posterPath;
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final m = await context.read<MjestoProvider>().get(filter: {"PageSize": 200});
    final o = await context.read<OrganizatorProvider>().get(filter: {"PageSize": 200});
    final iz = await context.read<IzvodjacProvider>().get(filter: {"PageSize": 500});
    final k = await context.read<KategorijaProvider>().get(filter: {"PageSize": 200});
    if (!mounted) return;
    setState(() {
      _mjesta = m.result;
      _organizatori = o.result;
      _sviIzvodjaci = iz.result;
      _kategorije = k.result;
    });

    if (widget.edit != null) {
      try {
        final list = await context.read<TipKarteProvider>().getByDogadjaj(widget.edit!.id);
        if (!mounted) return;
        setState(() {
          _tipovi = list.map((t) => TipKarteForm.fromTip(t)).toList();
        });
      } catch (_) {}
    }
  }

  Future<void> _pickPoster() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    if (file == null) return;
    final bytes = await File(file.path).readAsBytes();
    setState(() => _posterDataUrl = "data:image/jpeg;base64,${base64Encode(bytes)}");
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_mjestoId == null || _organizatorId == null || _kategorijaId == null) {
      setState(() { _error = "Odaberite kategoriju, mjesto i organizatora"; _tab.animateTo(0); });
      return;
    }
    setState(() { _saving = true; _error = null; });
    final body = {
      "naziv": _naziv.text.trim(),
      "kratakOpis": _kratakOpis.text.trim().isEmpty ? null : _kratakOpis.text.trim(),
      "opis": _opis.text.trim().isEmpty ? null : _opis.text.trim(),
      "datum": _datum.toIso8601String(),
      "vrijeme": "${_vrijeme.text}:00",
      "mjestoId": _mjestoId,
      "organizatorId": _organizatorId,
      "kategorijaId": _kategorijaId,
      "status": _status,
      "posterPath": _posterDataUrl,
      "isFeatured": false,
      "lineupIzvodjaci": _selectedIzvodjaci.toList(),
      "dodatneSlike": _dodatneSlike,
    };
    try {
      final p = context.read<DogadjajProvider>();
      final tp = context.read<TipKarteProvider>();
      Dogadjaj saved;
      if (widget.edit == null) {
        saved = await p.insert(body);
      } else {
        saved = await p.update(widget.edit!.id, body);
      }

      // Sinkronizacija tipova karata
      for (final t in _tipovi) {
        final payload = {
          "dogadjajId": saved.id,
          "naziv": t.naziv.text.trim(),
          "opis": t.opis.text.trim().isEmpty ? null : t.opis.text.trim(),
          "cijena": double.tryParse(t.cijena.text) ?? 0,
          "ukupnoKarata": int.tryParse(t.kapacitet.text) ?? 0,
          "boja": t.boja,
        };
        if (t.existingId == null) {
          await tp.insert(payload);
        } else {
          await tp.update(t.existingId!, payload);
        }
      }
      for (final removedId in _obrisaniTipoviIds) {
        try { await tp.delete(removedId); } catch (_) {}
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.edit == null
            ? "Događaj \"${saved.naziv}\" je uspješno kreiran"
            : "Događaj \"${saved.naziv}\" je uspješno ažuriran"),
        backgroundColor: AppColors.success,
      ));
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll("Exception: ", "");
        _saving = false;
      });
    }
  }

  final List<int> _obrisaniTipoviIds = [];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(widget.edit == null ? "Novi događaj" : "Uredi: ${widget.edit!.naziv}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 12),
            TabBar(
              controller: _tab,
              isScrollable: true, tabAlignment: TabAlignment.start,
              indicatorColor: AppColors.primary, indicatorWeight: 2.5,
              labelColor: AppColors.textDark, unselectedLabelColor: AppColors.textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.w800),
              tabs: const [Tab(text: "Osnovno"), Tab(text: "Tipovi karata"), Tab(text: "Preview")],
            ),
            if (_error != null) Padding(padding: const EdgeInsets.only(top: 8),
              child: Container(padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(8)),
                child: Text(_error!, style: const TextStyle(color: AppColors.danger)))),
            Expanded(child: Form(key: _formKey, child: TabBarView(controller: _tab, children: [
              _osnovnoTab(), _karteTab(), _previewTab(),
            ]))),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Otkaži")),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                child: Text(_saving ? "Spremam..." : "Spremi"),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _osnovnoTab() {
    return SingleChildScrollView(padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(children: [
        // Poster picker
        InkWell(
          onTap: _pickPoster,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 140,
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
              image: _posterDataUrl != null && _posterDataUrl!.startsWith("data:")
                ? DecorationImage(image: MemoryImage(base64Decode(_posterDataUrl!.split(",").last)), fit: BoxFit.cover)
                : null,
            ),
            alignment: Alignment.center,
            child: _posterDataUrl == null ? const Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.add_photo_alternate_outlined, size: 32, color: AppColors.textMuted),
              SizedBox(height: 6),
              Text("Klikni za upload postera", style: TextStyle(color: AppColors.textMuted)),
            ]) : Align(alignment: Alignment.topRight, child: Padding(padding: const EdgeInsets.all(8),
                child: GestureDetector(onTap: () => setState(() => _posterDataUrl = null),
                  child: const CircleAvatar(radius: 12, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 14, color: Colors.white))))),
          ),
        ),
        const SizedBox(height: 12),
        CustomInput(labelText: "Naziv događaja", controller: _naziv, validator: (v) {
          if (v == null || v.trim().isEmpty) return "Naziv je obavezan";
          if (v.trim().length < 3) return "Naziv mora imati najmanje 3 karaktera";
          if (v.length > 200) return "Naziv može imati najviše 200 karaktera";
          return null;
        }),
        const SizedBox(height: 12),
        CustomInput(labelText: "Kratak opis (do 250 karaktera)", controller: _kratakOpis, validator: (v) {
          if (v != null && v.length > 250) return "Kratak opis može imati najviše 250 karaktera";
          return null;
        }),
        const SizedBox(height: 12),
        CustomInput(labelText: "Opis", controller: _opis, maxLines: 3, validator: (v) {
          if (v != null && v.length > 4000) return "Opis može imati najviše 4000 karaktera";
          return null;
        }),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: InkWell(
            onTap: () async {
              final picked = await showDatePicker(context: context, initialDate: _datum,
                firstDate: DateTime.now().subtract(const Duration(days: 30)),
                lastDate: DateTime.now().add(const Duration(days: 365 * 3)));
              if (picked != null) setState(() => _datum = picked);
            },
            child: InputDecorator(
              decoration: const InputDecoration(labelText: "Datum", border: OutlineInputBorder()),
              child: Text(Formatters.date(_datum)),
            ))),
          const SizedBox(width: 12),
          Expanded(child: CustomInput(labelText: "Vrijeme (format HH:mm, npr. 20:00)", controller: _vrijeme, validator: (v) {
            if (v == null || v.trim().isEmpty) return "Vrijeme je obavezno";
            final re = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
            if (!re.hasMatch(v.trim())) return "Format mora biti HH:mm (00:00 - 23:59)";
            return null;
          })),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: DropdownButtonFormField<int>(
            value: _mjestoId,
            decoration: const InputDecoration(labelText: "Mjesto", border: OutlineInputBorder()),
            items: _mjesta.map((m) => DropdownMenuItem(value: m.id, child: Text("${m.naziv}, ${m.grad}"))).toList(),
            onChanged: (v) => setState(() => _mjestoId = v),
          )),
          const SizedBox(width: 12),
          Expanded(child: DropdownButtonFormField<int>(
            value: _organizatorId,
            decoration: const InputDecoration(labelText: "Organizator", border: OutlineInputBorder()),
            items: _organizatori.map((o) => DropdownMenuItem(value: o.id, child: Text(o.naziv))).toList(),
            onChanged: (v) => setState(() => _organizatorId = v),
          )),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: DropdownButtonFormField<int>(
            value: _kategorijaId,
            decoration: const InputDecoration(labelText: "Kategorija", border: OutlineInputBorder()),
            items: _kategorije.map((k) => DropdownMenuItem(value: k.id, child: Text(k.naziv))).toList(),
            onChanged: (v) => setState(() => _kategorijaId = v),
          )),
          const SizedBox(width: 12),
          Expanded(child: DropdownButtonFormField<String>(
            value: _status,
            decoration: const InputDecoration(labelText: "Status", border: OutlineInputBorder()),
            items: const ["Aktivan", "Nacrt", "Završen", "Otkazan"].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _status = v ?? "Aktivan"),
          )),
        ]),
        const SizedBox(height: 20),
        // Lineup izvođača
        Align(alignment: Alignment.centerLeft, child: Text("Lineup izvođača", style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
        const SizedBox(height: 8),
        if (_sviIzvodjaci.isEmpty)
          const Text("Nema izvođača u sistemu.", style: TextStyle(color: AppColors.textMuted, fontSize: 12))
        else Wrap(spacing: 8, runSpacing: 8, children: _sviIzvodjaci.map((iz) {
          final sel = _selectedIzvodjaci.contains(iz.id);
          return FilterChip(
            label: Text(iz.ime),
            selected: sel,
            onSelected: (v) => setState(() {
              if (v) { _selectedIzvodjaci.add(iz.id); } else { _selectedIzvodjaci.remove(iz.id); }
            }),
            selectedColor: AppColors.primaryLightBg,
            checkmarkColor: AppColors.primary,
          );
        }).toList()),
        const SizedBox(height: 20),
        // Galerija slika
        Align(alignment: Alignment.centerLeft, child: Text("Galerija slika", style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: Text(
            _dodatneSlike.isEmpty ? "Nema dodatnih slika." : "${_dodatneSlike.length} slika u galeriji",
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          )),
          OutlinedButton.icon(
            onPressed: _pickDodatnaSlika,
            icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
            label: const Text("Dodaj sliku"),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary), foregroundColor: AppColors.primary),
          ),
        ]),
        if (_dodatneSlike.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8),
          child: Wrap(spacing: 8, runSpacing: 8, children: _dodatneSlike.asMap().entries.map((e) {
            final url = e.value;
            ImageProvider? img;
            try {
              if (url.startsWith("data:")) img = MemoryImage(base64Decode(url.split(",").last));
            } catch (_) {}
            return Stack(children: [
              Container(width: 72, height: 72,
                decoration: BoxDecoration(color: AppColors.borderLight, borderRadius: BorderRadius.circular(8),
                  image: img != null ? DecorationImage(image: img, fit: BoxFit.cover) : null),
              ),
              Positioned(top: 2, right: 2, child: GestureDetector(
                onTap: () => setState(() => _dodatneSlike.removeAt(e.key)),
                child: const CircleAvatar(radius: 10, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 12, color: Colors.white)),
              )),
            ]);
          }).toList())),
      ]));
  }

  Future<void> _pickDodatnaSlika() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    if (file == null) return;
    final bytes = await File(file.path).readAsBytes();
    setState(() => _dodatneSlike.add("data:image/jpeg;base64,${base64Encode(bytes)}"));
  }

  Widget _karteTab() {
    return SingleChildScrollView(padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("Konfiguriraj tipove karata (VIP, Parter, Tribine...) sa cijenama i kapacitetima.",
          style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
        const SizedBox(height: 12),
        ..._tipovi.asMap().entries.map((e) {
          final i = e.key;
          final t = e.value;
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
            child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
              Container(width: 36, height: 36, decoration: BoxDecoration(color: Color(int.parse((t.boja ?? "FF6E54FF").replaceFirst("#", ""), radix: 16) | 0xFF000000), borderRadius: BorderRadius.circular(8))),
              const SizedBox(width: 10),
              Expanded(child: CustomInput(labelText: "Naziv (VIP, Parter…)", controller: t.naziv, validator: (v) {
                if (v == null || v.trim().isEmpty) return "Naziv tipa karte je obavezan";
                return null;
              })),
              const SizedBox(width: 8),
              SizedBox(width: 110, child: CustomInput(labelText: "Cijena (KM)", controller: t.cijena, keyboardType: TextInputType.number, validator: (v) {
                if (v == null || v.trim().isEmpty) return "Obavezno";
                final d = double.tryParse(v.replaceAll(",", "."));
                if (d == null) return "Broj";
                if (d <= 0) return "> 0";
                return null;
              })),
              const SizedBox(width: 8),
              SizedBox(width: 110, child: CustomInput(labelText: "Kapacitet", controller: t.kapacitet, keyboardType: TextInputType.number, validator: (v) {
                if (v == null || v.trim().isEmpty) return "Obavezno";
                final n = int.tryParse(v);
                if (n == null) return "Cijeli broj";
                if (n <= 0) return "> 0";
                return null;
              })),
              IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.danger), onPressed: () => setState(() {
                if (t.existingId != null) _obrisaniTipoviIds.add(t.existingId!);
                _tipovi.removeAt(i);
              })),
            ])),
          );
        }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => setState(() => _tipovi.add(TipKarteForm.blank(_defaultBoja(_tipovi.length)))),
          icon: const Icon(Icons.add_rounded),
          label: const Text("Dodaj tip karte"),
          style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary), foregroundColor: AppColors.primary),
        ),
      ]));
  }

  String _defaultBoja(int i) => ["#6E54FF", "#EC4899", "#14B8A6", "#F59E0B", "#22C55E"][i % 5];

  Widget _previewTab() {
    final mjesto = _mjesta.firstWhere((m) => m.id == _mjestoId, orElse: () => Mjesto(id: 0, naziv: "—", adresa: "", grad: "", kapacitet: 0));
    final dana = _datum.difference(DateTime.now()).inDays;
    final minP = _tipovi.isEmpty ? null : _tipovi.map((t) => double.tryParse(t.cijena.text) ?? 0).reduce((a, b) => a < b ? a : b);
    final maxP = _tipovi.isEmpty ? null : _tipovi.map((t) => double.tryParse(t.cijena.text) ?? 0).reduce((a, b) => a > b ? a : b);
    return SingleChildScrollView(padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          width: 320,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 24, offset: const Offset(0, 6))]),
          padding: const EdgeInsets.all(8),
          child: Column(children: [
            // Status bar emulator
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text("9:41", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                Row(children: [
                  Icon(Icons.signal_cellular_alt, size: 12), const SizedBox(width: 4),
                  Icon(Icons.wifi, size: 12), const SizedBox(width: 4),
                  Icon(Icons.battery_full, size: 12),
                ]),
              ])),
            const SizedBox(height: 4),
            // Poster
            Container(
              height: 200, width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.brandBlack, borderRadius: BorderRadius.circular(14),
                image: _posterDataUrl != null && _posterDataUrl!.startsWith("data:")
                  ? DecorationImage(image: MemoryImage(base64Decode(_posterDataUrl!.split(",").last)), fit: BoxFit.cover) : null,
              ),
              alignment: Alignment.topLeft,
              child: Padding(padding: const EdgeInsets.all(10),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.primaryLightBg, borderRadius: BorderRadius.circular(20)),
                  child: Text(dana > 0 ? "ZA $dana DANA" : "DANAS", style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 0.5)))),
            ),
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_naziv.text.isEmpty ? "Naziv događaja" : _naziv.text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 2),
                Text("${mjesto.naziv}, ${mjesto.grad}", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                Text("${Formatters.date(_datum)} · ${_vrijeme.text}", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                if (minP != null && maxP != null) ...[
                  const SizedBox(height: 8),
                  Container(padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(8)),
                    child: Text("Cijene: ${minP.toStringAsFixed(0)} — ${maxP.toStringAsFixed(0)} KM", style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
                ],
                const SizedBox(height: 10),
                Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                  alignment: Alignment.center,
                  child: const Text("Kupiti karte", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
              ]))),
          ]),
        ),
      ));
  }
}

class TipKarteForm {
  int? existingId;
  final TextEditingController naziv;
  final TextEditingController opis;
  final TextEditingController cijena;
  final TextEditingController kapacitet;
  String? boja;
  TipKarteForm({this.existingId, required this.naziv, required this.opis, required this.cijena, required this.kapacitet, this.boja});
  factory TipKarteForm.blank(String boja) => TipKarteForm(
    naziv: TextEditingController(), opis: TextEditingController(),
    cijena: TextEditingController(), kapacitet: TextEditingController(text: "100"), boja: boja);
  factory TipKarteForm.fromTip(TipKarte t) => TipKarteForm(
    existingId: t.id,
    naziv: TextEditingController(text: t.naziv),
    opis: TextEditingController(text: t.opis ?? ""),
    cijena: TextEditingController(text: t.cijena.toStringAsFixed(0)),
    kapacitet: TextEditingController(text: t.ukupnoKarata.toString()),
    boja: t.boja);
}
