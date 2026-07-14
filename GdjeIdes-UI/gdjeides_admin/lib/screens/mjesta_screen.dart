import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/mjesto.dart';
import 'package:gdjeides_admin/providers/mjesto_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/custom_input.dart';
import 'package:gdjeides_admin/widgets/empty_state.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';
import 'package:gdjeides_admin/widgets/search_input.dart';

class MjestaScreen extends StatefulWidget {
  const MjestaScreen({super.key});
  @override
  State<MjestaScreen> createState() => _MjestaScreenState();
}

class _MjestaScreenState extends State<MjestaScreen> {
  List<Mjesto> _list = [];
  int _count = 0;
  bool _loading = true;
  String _search = "";

  static const List<Color> _placeholderBgs = [
    AppColors.brandBlack,
    AppColors.primaryLightBg,
    Color(0xFFFCD9D5),
    Color(0xFFCCFBF1),
    AppColors.brandBlack,
    Color(0xFFE5E7EB),
  ];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await context.read<MjestoProvider>().get(filter: {
        if (_search.isNotEmpty) "Naziv": _search,
        "PageSize": 100,
      });
      if (!mounted) return;
      setState(() { _list = r.result; _count = r.count; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      selectedIndex: 2,
      child: ContentScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: "Mjesta",
              subtitle: "$_count lokacija aktivno",
              actions: [
                SearchInput(width: 280, onChanged: (v) { _search = v; _load(); }),
                const NotificationBell(),
                PrimaryAction(label: "Novo mjesto", onTap: () async { await _openForm(null); _load(); }),
              ],
            ),
            if (_loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: LoadingSpinner()))
            else if (_list.isEmpty) const AppCard(child: EmptyState(title: "Nema mjesta"))
            else _grid(),
          ],
        ),
      ),
    );
  }

  Widget _grid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _list.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 320, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 1.0,
      ),
      itemBuilder: (_, i) {
        final m = _list[i];
        final bg = _placeholderBgs[i % _placeholderBgs.length];
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async { await _openForm(m); _load(); },
          child: AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      image: _mjestoImage(m.heroSlika),
                    ),
                    child: _mjestoImage(m.heroSlika) != null ? null : Center(
                      child: Text("VENUE PHOTO",
                          style: TextStyle(fontSize: 11, color: bg.computeLuminance() > 0.5 ? AppColors.textMuted : Colors.white.withValues(alpha: 0.7), fontWeight: FontWeight.w700, letterSpacing: 1)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.naziv, style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Row(children: [
                        const Icon(Icons.place_outlined, size: 12, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Expanded(child: Text("${m.adresa}, ${m.grad}", style: const TextStyle(fontSize: 12, color: AppColors.textMuted), overflow: TextOverflow.ellipsis)),
                      ]),
                      const SizedBox(height: 8),
                      Row(children: [
                        _stat("KAPACITET", Formatters.number(m.kapacitet)),
                        const SizedBox(width: 12),
                        _stat("PREDSTOJEĆI", Formatters.number(m.brojPredstojecihDogadjaja)),
                        const SizedBox(width: 12),
                        _stat("OCJENA", m.brojRecenzija > 0 ? m.prosjecnaOcjena.toStringAsFixed(2) : "—"),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _stat(String l, String v) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(l, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.5)),
      Text(v, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
    ],
  );

  DecorationImage? _mjestoImage(String? path) {
    if (path == null || path.isEmpty) return null;
    try {
      if (path.startsWith("data:")) return DecorationImage(image: MemoryImage(base64Decode(path.split(",").last)), fit: BoxFit.cover);
      if (path.startsWith("http")) return DecorationImage(image: NetworkImage(path), fit: BoxFit.cover);
    } catch (_) {}
    return null;
  }

  Future<void> _openForm(Mjesto? edit) async {
    await showDialog(context: context, builder: (_) => MjestoFormDialog(edit: edit));
  }
}

class MjestoFormDialog extends StatefulWidget {
  final Mjesto? edit;
  const MjestoFormDialog({super.key, this.edit});
  @override
  State<MjestoFormDialog> createState() => _MjestoFormDialogState();
}

class _MjestoFormDialogState extends State<MjestoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _naziv, _adresa, _grad, _kapacitet, _opis;
  bool _parking = false, _hrana = false, _bar = false, _pristup = false;
  String? _heroSlika;
  double? _latitude;
  double? _longitude;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _naziv = TextEditingController(text: e?.naziv ?? "");
    _adresa = TextEditingController(text: e?.adresa ?? "");
    _grad = TextEditingController(text: e?.grad ?? "");
    _kapacitet = TextEditingController(text: e?.kapacitet.toString() ?? "");
    _opis = TextEditingController(text: e?.opis ?? "");
    _parking = e?.imaParking ?? false;
    _hrana = e?.imaHranu ?? false;
    _bar = e?.imaBar ?? false;
    _pristup = e?.imaPristupZaInvalide ?? false;
    _heroSlika = e?.heroSlika;
    _latitude = e?.latitude;
    _longitude = e?.longitude;
  }

  Future<void> _openGeoPicker() async {
    final result = await showDialog<_GeoResult>(
      context: context,
      builder: (_) => _GeoPickerDialog(
        initialQuery: [_adresa.text.trim(), _grad.text.trim()].where((s) => s.isNotEmpty).join(", "),
      ),
    );
    if (result != null) {
      setState(() {
        _latitude = result.lat;
        _longitude = result.lon;
        if (_adresa.text.trim().isEmpty && result.adresa != null) _adresa.text = result.adresa!;
        if (_grad.text.trim().isEmpty && result.grad != null) _grad.text = result.grad!;
      });
    }
  }

  Future<void> _pickSlika() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    if (file == null) return;
    final bytes = await File(file.path).readAsBytes();
    setState(() => _heroSlika = "data:image/jpeg;base64,${base64Encode(bytes)}");
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    final body = {
      "naziv": _naziv.text.trim(),
      "adresa": _adresa.text.trim(),
      "grad": _grad.text.trim(),
      "kapacitet": int.tryParse(_kapacitet.text) ?? 0,
      "latitude": _latitude,
      "longitude": _longitude,
      "imaParking": _parking,
      "imaHranu": _hrana,
      "imaBar": _bar,
      "imaPristupZaInvalide": _pristup,
      "opis": _opis.text.trim().isEmpty ? null : _opis.text.trim(),
      "heroSlika": _heroSlika,
    };
    try {
      final p = context.read<MjestoProvider>();
      Mjesto saved;
      if (widget.edit == null) {
        saved = await p.insert(body);
      } else {
        saved = await p.update(widget.edit!.id, body);
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.edit == null
            ? "Mjesto \"${saved.naziv}\" je uspješno kreirano"
            : "Mjesto \"${saved.naziv}\" je uspješno ažurirano"),
        backgroundColor: AppColors.success,
      ));
    } catch (e) {
      setState(() { _error = e.toString().replaceAll("Exception: ", ""); _saving = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.edit == null ? "Novo mjesto" : "Uredi: ${widget.edit!.naziv}",
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 20),
                  if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 12),
                    child: Container(padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(8)),
                        child: Text(_error!, style: const TextStyle(color: AppColors.danger)))),
                  InkWell(
                    onTap: _pickSlika,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 130,
                      decoration: BoxDecoration(
                        color: AppColors.scaffoldBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                        image: _heroSlika != null && _heroSlika!.startsWith("data:")
                          ? DecorationImage(image: MemoryImage(base64Decode(_heroSlika!.split(",").last)), fit: BoxFit.cover)
                          : (_heroSlika != null && _heroSlika!.startsWith("http")
                              ? DecorationImage(image: NetworkImage(_heroSlika!), fit: BoxFit.cover) : null),
                      ),
                      alignment: Alignment.center,
                      child: _heroSlika == null ? const Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.add_photo_alternate_outlined, size: 30, color: AppColors.textMuted),
                        SizedBox(height: 6),
                        Text("Klikni za upload slike mjesta", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      ]) : Align(alignment: Alignment.topRight, child: Padding(padding: const EdgeInsets.all(8),
                          child: GestureDetector(onTap: () => setState(() => _heroSlika = null),
                            child: const CircleAvatar(radius: 12, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 14, color: Colors.white))))),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CustomInput(labelText: "Naziv mjesta", controller: _naziv, validator: (v) {
                    if (v == null || v.trim().isEmpty) return "Naziv je obavezan";
                    if (v.trim().length < 2) return "Naziv mora imati najmanje 2 karaktera";
                    if (v.length > 200) return "Naziv može imati najviše 200 karaktera";
                    return null;
                  }),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: CustomInput(labelText: "Adresa", controller: _adresa, validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Adresa je obavezna";
                      return null;
                    })),
                    const SizedBox(width: 12),
                    Expanded(child: CustomInput(labelText: "Grad", controller: _grad, validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Grad je obavezan";
                      return null;
                    })),
                  ]),
                  const SizedBox(height: 12),
                  CustomInput(labelText: "Kapacitet (broj osoba)", controller: _kapacitet, keyboardType: TextInputType.number, validator: (v) {
                    if (v == null || v.trim().isEmpty) return "Kapacitet je obavezan";
                    final n = int.tryParse(v);
                    if (n == null) return "Kapacitet mora biti cijeli broj";
                    if (n <= 0) return "Kapacitet mora biti veći od 0";
                    if (n > 500000) return "Kapacitet ne može biti veći od 500000";
                    return null;
                  }),
                  const SizedBox(height: 12),
                  // Geo koordinate — odabir preko OSM Nominatim (ne direktan unos)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(children: [
                      const Icon(Icons.place_outlined, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text("Geografske koordinate", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(
                          _latitude != null && _longitude != null
                              ? "Lat: ${_latitude!.toStringAsFixed(6)}, Lon: ${_longitude!.toStringAsFixed(6)}"
                              : "Nisu postavljene — odaberite lokaciju preko pretrage",
                          style: TextStyle(fontSize: 12, color: _latitude != null ? AppColors.textDark : AppColors.textMuted),
                        ),
                      ])),
                      OutlinedButton.icon(
                        onPressed: _openGeoPicker,
                        icon: const Icon(Icons.search, size: 16),
                        label: Text(_latitude == null ? "Odaberi lokaciju" : "Promijeni"),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary, side: const BorderSide(color: AppColors.primary)),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  CustomInput(labelText: "Opis", controller: _opis, maxLines: 3, validator: (v) {
                    if (v != null && v.length > 2000) return "Opis može imati najviše 2000 karaktera";
                    return null;
                  }),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    FilterChip(label: const Text("Parking"), selected: _parking, onSelected: (v) => setState(() => _parking = v)),
                    FilterChip(label: const Text("Hrana"), selected: _hrana, onSelected: (v) => setState(() => _hrana = v)),
                    FilterChip(label: const Text("Bar"), selected: _bar, onSelected: (v) => setState(() => _bar = v)),
                    FilterChip(label: const Text("Pristup za invalide"), selected: _pristup, onSelected: (v) => setState(() => _pristup = v)),
                  ]),
                  const SizedBox(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text("Otkaži")),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                      child: Text(_saving ? "Spremam..." : "Spremi"),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==== Geo picker dialog (OSM Nominatim) ====
class _GeoResult {
  final double lat;
  final double lon;
  final String? adresa;
  final String? grad;
  _GeoResult(this.lat, this.lon, this.adresa, this.grad);
}

class _GeoPickerDialog extends StatefulWidget {
  final String initialQuery;
  const _GeoPickerDialog({required this.initialQuery});
  @override
  State<_GeoPickerDialog> createState() => _GeoPickerDialogState();
}

class _GeoPickerDialogState extends State<_GeoPickerDialog> {
  late TextEditingController _q;
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _results = [];

  @override
  void initState() {
    super.initState();
    _q = TextEditingController(text: widget.initialQuery);
    if (widget.initialQuery.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _search());
    }
  }

  Future<void> _search() async {
    final q = _q.text.trim();
    if (q.isEmpty) {
      setState(() { _error = "Unesite grad, ulicu ili naziv lokacije"; _results = []; });
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final uri = Uri.parse(
        "https://nominatim.openstreetmap.org/search?q=${Uri.encodeQueryComponent(q)}&format=json&addressdetails=1&limit=8&accept-language=bs",
      );
      final resp = await http.get(uri, headers: {"User-Agent": "GdjeIdesAdmin/1.0"});
      if (resp.statusCode != 200) {
        setState(() { _error = "Nominatim greška (${resp.statusCode})"; _loading = false; });
        return;
      }
      final data = jsonDecode(resp.body) as List;
      setState(() {
        _results = data.cast<Map<String, dynamic>>();
        _loading = false;
        if (_results.isEmpty) _error = "Nema rezultata za \"$q\"";
      });
    } catch (e) {
      setState(() { _error = "Greška: $e"; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 600),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            const Text("Odaberi lokaciju na karti", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text(
              "Unesite grad, ulicu ili naziv lokacije. Koordinate se dohvaćaju sa OpenStreetMap Nominatim servisa.",
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: TextField(
                controller: _q,
                onSubmitted: (_) => _search(),
                decoration: const InputDecoration(
                  hintText: "npr. Zetra, Sarajevo",
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              )),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _loading ? null : _search,
                icon: const Icon(Icons.search, size: 16),
                label: const Text("Pretraži"),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              ),
            ]),
            const SizedBox(height: 12),
            if (_error != null) Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(8)),
              child: Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
            ),
            const SizedBox(height: 8),
            Flexible(child: _loading
                ? const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final r = _results[i];
                      final lat = double.tryParse(r["lat"]?.toString() ?? "");
                      final lon = double.tryParse(r["lon"]?.toString() ?? "");
                      final display = (r["display_name"] ?? "").toString();
                      final addr = (r["address"] as Map?) ?? {};
                      final city = addr["city"] ?? addr["town"] ?? addr["village"] ?? addr["municipality"];
                      final road = addr["road"];
                      final house = addr["house_number"];
                      final ulica = [road, house].where((e) => e != null && "$e".isNotEmpty).join(" ");
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.place_outlined, color: AppColors.primary),
                        title: Text(display, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        subtitle: lat != null && lon != null
                            ? Text("Lat: ${lat.toStringAsFixed(5)}, Lon: ${lon.toStringAsFixed(5)}", style: const TextStyle(fontSize: 11))
                            : null,
                        onTap: lat == null || lon == null ? null : () {
                          Navigator.pop(context, _GeoResult(
                            lat, lon,
                            ulica.isNotEmpty ? ulica : null,
                            city?.toString(),
                          ));
                        },
                      );
                    },
                  ),
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Otkaži")),
            ]),
          ]),
        ),
      ),
    );
  }
}
