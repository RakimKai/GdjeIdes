import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/vijest.dart';
import 'package:gdjeides_admin/providers/vijest_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/custom_input.dart';
import 'package:gdjeides_admin/widgets/empty_state.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';
import 'package:gdjeides_admin/widgets/search_input.dart';
import 'package:gdjeides_admin/widgets/status_chip.dart';

class VijestiScreen extends StatefulWidget {
  const VijestiScreen({super.key});
  @override
  State<VijestiScreen> createState() => _VijestiScreenState();
}

class _VijestiScreenState extends State<VijestiScreen> {
  List<Vijest> _list = [];
  bool _loading = true;
  String _search = "";

  static const _bgs = [Color(0xFFFCD9D5), AppColors.brandBlack, AppColors.primaryLightBg, Color(0xFFE5E7EB)];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await context.read<VijestProvider>().get(filter: {
        if (_search.isNotEmpty) "Naslov": _search,
        "PageSize": 100,
        "IncludeAutor": false,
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
    final objavljenih = _list.where((v) => v.status == "Objavljen").length;
    final nacrta = _list.where((v) => v.status == "Nacrt").length;
    return MasterScreen(
      selectedIndex: 6,
      child: ContentScaffold(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(
            title: "Vijesti",
            subtitle: "$objavljenih objavljeno · $nacrta nacrta",
            actions: [
              SearchInput(width: 280, onChanged: (v) { _search = v; _load(); }),
              const NotificationBell(),
              PrimaryAction(label: "Nova vijest", onTap: () async { await _openForm(null); _load(); }),
            ],
          ),
          if (_loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: LoadingSpinner()))
          else if (_list.isEmpty) const AppCard(child: EmptyState(title: "Nema vijesti"))
          else GridView.builder(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            itemCount: _list.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 380, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 2.2),
            itemBuilder: (_, i) => _vijestCard(_list[i], _bgs[i % _bgs.length]),
          ),
        ]),
      ),
    );
  }

  Widget _vijestCard(Vijest v, Color bg) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () async { await _openForm(v); _load(); },
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          width: 140,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
            image: _vijestImage(v.slikaPath),
          ),
          child: _vijestImage(v.slikaPath) != null ? null : Center(child: Text("FEATURED", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1, color: bg.computeLuminance() > 0.5 ? AppColors.textMuted : Colors.white.withValues(alpha: 0.7)))),
        ),
        Expanded(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              v.status == "Objavljen" ? StatusChip.objavljen() : StatusChip.nacrt(),
              const Spacer(),
              IconButton(icon: const Icon(Icons.more_vert, size: 16, color: AppColors.textMuted), onPressed: () => _delete(v), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
            ]),
            const SizedBox(height: 8),
            Text(v.naslov, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, height: 1.3)),
            const SizedBox(height: 4),
            Expanded(child: Text(v.kratakOpis ?? "", maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
            Text(Formatters.date(v.datumObjave), style: const TextStyle(fontSize: 11, color: AppColors.textFaint)),
          ]),
        )),
      ]),
    );
  }

  DecorationImage? _vijestImage(String? path) {
    if (path == null || path.isEmpty) return null;
    try {
      if (path.startsWith("data:")) {
        return DecorationImage(image: MemoryImage(base64Decode(path.split(",").last)), fit: BoxFit.cover);
      }
      if (path.startsWith("http")) {
        return DecorationImage(image: NetworkImage(path), fit: BoxFit.cover);
      }
    } catch (_) {}
    return null;
  }

  Future<void> _delete(Vijest v) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Obrisati vijest?"),
        content: Text(v.naslov),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Otkaži")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Obriši", style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (ok == true) {
      try { await context.read<VijestProvider>().delete(v.id); _load(); }
      catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", "")))); }
    }
  }

  Future<void> _openForm(Vijest? edit) async {
    await showDialog(context: context, builder: (_) => _VijestForm(edit: edit));
  }
}

class _VijestForm extends StatefulWidget {
  final Vijest? edit;
  const _VijestForm({this.edit});
  @override
  State<_VijestForm> createState() => _VijestFormState();
}

class _VijestFormState extends State<_VijestForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _naslov, _kratak, _sadrzaj;
  String _status = "Objavljen";
  String? _slikaPath;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _naslov = TextEditingController(text: widget.edit?.naslov ?? "");
    _kratak = TextEditingController(text: widget.edit?.kratakOpis ?? "");
    _sadrzaj = TextEditingController(text: widget.edit?.sadrzaj ?? "");
    _status = widget.edit?.status ?? "Objavljen";
    _slikaPath = widget.edit?.slikaPath;
  }

  Future<void> _pickSlika() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    if (file == null) return;
    final bytes = await File(file.path).readAsBytes();
    setState(() => _slikaPath = "data:image/jpeg;base64,${base64Encode(bytes)}");
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    final body = {
      "naslov": _naslov.text.trim(),
      "kratakOpis": _kratak.text.trim().isEmpty ? null : _kratak.text.trim(),
      "sadrzaj": _sadrzaj.text.trim().isEmpty ? null : _sadrzaj.text.trim(),
      "status": _status,
      "slikaPath": _slikaPath,
    };
    try {
      final p = context.read<VijestProvider>();
      Vijest saved;
      if (widget.edit == null) {
        saved = await p.insert(body);
      } else {
        saved = await p.update(widget.edit!.id, body);
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.edit == null
            ? "Vijest \"${saved.naslov}\" je uspješno kreirana"
            : "Vijest \"${saved.naslov}\" je uspješno ažurirana"),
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
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(key: _formKey, child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(widget.edit == null ? "Nova vijest" : "Uredi vijest", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            if (_error != null) Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(8)),
                child: Text(_error!, style: const TextStyle(color: AppColors.danger))),
            InkWell(
              onTap: _pickSlika,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                  image: _slikaPath != null && _slikaPath!.startsWith("data:")
                    ? DecorationImage(image: MemoryImage(base64Decode(_slikaPath!.split(",").last)), fit: BoxFit.cover)
                    : (_slikaPath != null && _slikaPath!.startsWith("http")
                        ? DecorationImage(image: NetworkImage(_slikaPath!), fit: BoxFit.cover) : null),
                ),
                alignment: Alignment.center,
                child: _slikaPath == null ? const Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 32, color: AppColors.textMuted),
                  SizedBox(height: 6),
                  Text("Klikni za upload featured slike", style: TextStyle(color: AppColors.textMuted)),
                ]) : Align(alignment: Alignment.topRight, child: Padding(padding: const EdgeInsets.all(8),
                    child: GestureDetector(onTap: () => setState(() => _slikaPath = null),
                      child: const CircleAvatar(radius: 12, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 14, color: Colors.white))))),
              ),
            ),
            const SizedBox(height: 12),
            CustomInput(labelText: "Naslov", controller: _naslov, validator: (v) {
              if (v == null || v.trim().isEmpty) return "Naslov je obavezan";
              if (v.trim().length < 5) return "Naslov mora imati najmanje 5 karaktera";
              if (v.length > 200) return "Naslov može imati najviše 200 karaktera";
              return null;
            }),
            const SizedBox(height: 12),
            CustomInput(labelText: "Kratak opis (do 300 karaktera)", controller: _kratak, validator: (v) {
              if (v != null && v.length > 300) return "Kratak opis može imati najviše 300 karaktera";
              return null;
            }),
            const SizedBox(height: 12),
            CustomInput(labelText: "Sadržaj vijesti", controller: _sadrzaj, maxLines: 5, validator: (v) {
              if (v == null || v.trim().isEmpty) return "Sadržaj je obavezan";
              if (v.trim().length < 10) return "Sadržaj mora imati najmanje 10 karaktera";
              return null;
            }),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: const InputDecoration(labelText: "Status", border: OutlineInputBorder()),
              items: const ["Objavljen", "Nacrt"].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _status = v ?? "Objavljen"),
            ),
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
          ]))),
        ),
      ),
    );
  }
}
