import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/izvodjac.dart';
import 'package:gdjeides_admin/providers/izvodjac_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/custom_input.dart';
import 'package:gdjeides_admin/widgets/empty_state.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';
import 'package:gdjeides_admin/widgets/search_input.dart';

class IzvodjaciScreen extends StatefulWidget {
  const IzvodjaciScreen({super.key});
  @override
  State<IzvodjaciScreen> createState() => _IzvodjaciScreenState();
}

class _IzvodjaciScreenState extends State<IzvodjaciScreen> {
  List<Izvodjac> _list = [];
  int _count = 0;
  bool _loading = true;
  String _search = "";
  String? _zanr;

  static const _zanrovi = ["Pop-rock", "Folk", "Hip-hop", "Rock", "Tribute", "Jazz", "Singer-songwriter", "Klasika"];
  static const _avatarColors = [AppColors.brandBlack, AppColors.primaryLightBg, Color(0xFFFCD9D5), Color(0xFFCCFBF1), AppColors.brandBlack];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await context.read<IzvodjacProvider>().get(filter: {
        if (_search.isNotEmpty) "Ime": _search,
        if (_zanr != null) "Zanr": _zanr!,
        "PageSize": 100,
      });
      if (!mounted) return;
      setState(() { _list = r.result; _count = r.count; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  String _kFormat(int n) {
    if (n >= 1000) return "${(n / 1000).toStringAsFixed(n >= 10000 ? 0 : 0)}K";
    return n.toString();
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      selectedIndex: 3,
      child: ContentScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: "Izvođači",
              subtitle: "$_count registrovan${_count == 1 ? "" : "a"} izvođač${_count == 1 ? "" : "a"}",
              actions: [
                SearchInput(width: 280, onChanged: (v) { _search = v; _load(); }),
                const NotificationBell(),
                PrimaryAction(label: "Novi izvođač", onTap: () async { await _openForm(null); _load(); }),
              ],
            ),
            Row(children: [
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: TextField(
                    onChanged: (v) { _search = v; _load(); },
                    decoration: const InputDecoration(
                      hintText: "Pretraga izvođača...",
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: AppColors.textMuted, size: 18),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 200,
                child: AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: DropdownButton<String?>(
                    value: _zanr,
                    isExpanded: true,
                    underline: const SizedBox(),
                    hint: const Text("Sve žanrove", style: TextStyle(fontSize: 14)),
                    items: [
                      const DropdownMenuItem<String?>(value: null, child: Text("Sve žanrove")),
                      ..._zanrovi.map((z) => DropdownMenuItem<String?>(value: z, child: Text(z))),
                    ],
                    onChanged: (v) { setState(() => _zanr = v); _load(); },
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            AppCard(
              padding: EdgeInsets.zero,
              child: _loading
                  ? const Padding(padding: EdgeInsets.all(40), child: LoadingSpinner())
                  : _list.isEmpty
                      ? const EmptyState(title: "Nema izvođača")
                      : DataTable(
                          headingRowColor: const WidgetStatePropertyAll(AppColors.scaffoldBg),
                          headingTextStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.5),
                          dataRowMinHeight: 60, dataRowMaxHeight: 70,
                          columnSpacing: 32,
                          dividerThickness: 0.5,
                          columns: const [
                            DataColumn(label: Text("")),
                            DataColumn(label: Text("IME")),
                            DataColumn(label: Text("ŽANR")),
                            DataColumn(label: Text("PRATITELJI")),
                            DataColumn(label: Text("PREDSTOJEĆI DOGAĐAJI"), numeric: true),
                            DataColumn(label: Text("AKCIJE")),
                          ],
                          rows: List.generate(_list.length, (i) {
                            final iz = _list[i];
                            final c = _avatarColors[i % _avatarColors.length];
                            return DataRow(cells: [
                              DataCell(CircleAvatar(radius: 18, backgroundColor: c, child: c == AppColors.brandBlack
                                  ? const Icon(Icons.music_note, color: Colors.white, size: 16)
                                  : Text(iz.ime.isEmpty ? "?" : iz.ime[0].toUpperCase(), style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w800)))),
                              DataCell(Text(iz.ime, style: const TextStyle(fontWeight: FontWeight.w700))),
                              DataCell(Text(iz.zanr ?? "—")),
                              DataCell(Text(_kFormat(iz.brojPratitelja), style: const TextStyle(fontWeight: FontWeight.w600))),
                              DataCell(Text(iz.brojPredstojecihDogadjaja.toString(), style: const TextStyle(fontWeight: FontWeight.w700))),
                              DataCell(Row(children: [
                                IconButton(icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted), onPressed: () async { await _openForm(iz); _load(); }),
                                IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger), onPressed: () => _delete(iz)),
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

  Future<void> _delete(Izvodjac iz) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Obrisati izvođača?"),
        content: Text("Stvarno obrisati '${iz.ime}'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Otkaži")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Obriši", style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (ok == true) {
      try {
        await context.read<IzvodjacProvider>().delete(iz.id);
        _load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
      }
    }
  }

  Future<void> _openForm(Izvodjac? edit) async {
    await showDialog(context: context, builder: (_) => _IzvodjacForm(edit: edit));
  }
}

class _IzvodjacForm extends StatefulWidget {
  final Izvodjac? edit;
  const _IzvodjacForm({this.edit});
  @override
  State<_IzvodjacForm> createState() => _IzvodjacFormState();
}

class _IzvodjacFormState extends State<_IzvodjacForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ime, _zanr, _bio, _ig, _yt, _sp;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _ime = TextEditingController(text: e?.ime ?? "");
    _zanr = TextEditingController(text: e?.zanr ?? "");
    _bio = TextEditingController(text: e?.biografija ?? "");
    _ig = TextEditingController(text: e?.instagramUrl ?? "");
    _yt = TextEditingController(text: e?.youTubeUrl ?? "");
    _sp = TextEditingController(text: e?.spotifyUrl ?? "");
  }

  String? _urlValidator(String? v) {
    if (v == null || v.trim().isEmpty) return null; // optional
    final s = v.trim();
    final re = RegExp(r'^https?:\/\/[^\s]+\.[^\s]+$');
    if (!re.hasMatch(s)) return "URL mora počinjati sa http:// ili https://";
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    final body = {
      "ime": _ime.text.trim(),
      "zanr": _zanr.text.trim().isEmpty ? null : _zanr.text.trim(),
      "biografija": _bio.text.trim().isEmpty ? null : _bio.text.trim(),
      "instagramUrl": _ig.text.trim().isEmpty ? null : _ig.text.trim(),
      "youTubeUrl": _yt.text.trim().isEmpty ? null : _yt.text.trim(),
      "spotifyUrl": _sp.text.trim().isEmpty ? null : _sp.text.trim(),
    };
    try {
      final p = context.read<IzvodjacProvider>();
      Izvodjac saved;
      if (widget.edit == null) {
        saved = await p.insert(body);
      } else {
        saved = await p.update(widget.edit!.id, body);
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.edit == null
            ? "Izvođač \"${saved.ime}\" je uspješno kreiran"
            : "Izvođač \"${saved.ime}\" je uspješno ažuriran"),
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
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.edit == null ? "Novi izvođač" : "Uredi: ${widget.edit!.ime}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 20),
                  if (_error != null) Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(8)),
                      child: Text(_error!, style: const TextStyle(color: AppColors.danger))),
                  CustomInput(labelText: "Ime izvođača", controller: _ime, validator: (v) {
                    if (v == null || v.trim().isEmpty) return "Ime je obavezno";
                    if (v.trim().length < 2) return "Ime mora imati najmanje 2 karaktera";
                    if (v.length > 150) return "Ime može imati najviše 150 karaktera";
                    return null;
                  }),
                  const SizedBox(height: 12),
                  CustomInput(labelText: "Žanr (npr. Pop-rock, Folk...)", controller: _zanr, validator: (v) {
                    if (v != null && v.length > 60) return "Žanr može imati najviše 60 karaktera";
                    return null;
                  }),
                  const SizedBox(height: 12),
                  CustomInput(labelText: "Biografija", controller: _bio, maxLines: 3, validator: (v) {
                    if (v != null && v.length > 2000) return "Biografija može imati najviše 2000 karaktera";
                    return null;
                  }),
                  const SizedBox(height: 12),
                  CustomInput(labelText: "Instagram URL (https://...)", controller: _ig, prefixIcon: Icons.camera_alt_outlined, validator: _urlValidator),
                  const SizedBox(height: 12),
                  CustomInput(labelText: "YouTube URL (https://...)", controller: _yt, prefixIcon: Icons.play_circle_outline, validator: _urlValidator),
                  const SizedBox(height: 12),
                  CustomInput(labelText: "Spotify URL (https://...)", controller: _sp, prefixIcon: Icons.music_note_outlined, validator: _urlValidator),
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
