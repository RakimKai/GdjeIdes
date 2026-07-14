import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';
import 'package:image_picker/image_picker.dart';

class NovaRecenzijaScreen extends StatefulWidget {
  final Dogadjaj? dogadjaj;
  const NovaRecenzijaScreen({super.key, this.dogadjaj});
  @override
  State<NovaRecenzijaScreen> createState() => _NovaRecenzijaScreenState();
}

class _NovaRecenzijaScreenState extends State<NovaRecenzijaScreen> {
  int _ocjena = 0;
  final _tekst = TextEditingController();
  bool _preporucuje = true;
  bool _saving = false;
  String? _error;
  final List<XFile> _fotografije = [];
  final _picker = ImagePicker();

  Dogadjaj? _selectedDogadjaj;
  List<Dogadjaj> _posjeceni = [];
  bool _loadingPosjeceni = false;

  Dogadjaj? get _effDogadjaj => widget.dogadjaj ?? _selectedDogadjaj;

  @override
  void initState() {
    super.initState();
    if (widget.dogadjaj == null) _loadPosjeceni();
  }

  Future<void> _loadPosjeceni() async {
    setState(() => _loadingPosjeceni = true);
    try {
      final r = await Api.get("dogadjaji/moji-posjeceni", {"PageSize": 100});
      if (!mounted) return;
      setState(() {
        _posjeceni = ((r['results'] ?? r) as List).map((e) => Dogadjaj.fromJson(e)).toList();
        _loadingPosjeceni = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingPosjeceni = false);
    }
  }

  Future<void> _pickPhoto() async {
    if (_fotografije.length >= 4) return;
    final XFile? f = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    if (f != null && mounted) setState(() => _fotografije.add(f));
  }

  Future<void> _send() async {
    final dog = _effDogadjaj;
    if (dog == null) { setState(() => _error = "Odaberite događaj"); return; }
    if (_ocjena < 1) { setState(() => _error = "Odaberite ocjenu"); return; }
    setState(() { _saving = true; _error = null; });
    try {
      String? fotografijeJson;
      if (_fotografije.isNotEmpty) {
        final base64s = <String>[];
        for (final f in _fotografije) {
          final bytes = await File(f.path).readAsBytes();
          base64s.add("data:image/jpeg;base64,${base64Encode(bytes)}");
        }
        fotografijeJson = jsonEncode(base64s);
      }
      await Api.post("recenzije", {
        "dogadjajId": dog.id,
        "ocjena": _ocjena,
        "tekst": _tekst.text.trim().isEmpty ? null : _tekst.text.trim(),
        "preporucuje": _preporucuje,
        "fotografijeUrls": fotografijeJson,
      });
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() { _error = e.toString().replaceAll("Exception: ", ""); _saving = false; });
    }
  }

  Widget _dogadjajPicker() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("DOGAĐAJ", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5)),
        const SizedBox(height: 6),
        if (_loadingPosjeceni) const Padding(padding: EdgeInsets.symmetric(vertical: 8),
          child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)))
        else if (_posjeceni.isEmpty) const Text("Nemate posjećenih događaja.", style: TextStyle(color: AppColors.textMuted, fontSize: 13))
        else DropdownButton<Dogadjaj>(
          isExpanded: true,
          value: _selectedDogadjaj,
          hint: const Text("Odaberi događaj"),
          items: _posjeceni.map((d) => DropdownMenuItem(value: d, child: Text(d.naziv, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: (v) => setState(() => _selectedDogadjaj = v),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark,
        title: const Text("Nova recenzija", style: TextStyle(fontWeight: FontWeight.w800)),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (widget.dogadjaj != null) Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            PosterPlaceholder(width: 44, height: 44, color: AppColors.brandBlack, radius: BorderRadius.circular(8)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("DOGAĐAJ", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5)),
              Text(widget.dogadjaj!.naziv, style: const TextStyle(fontWeight: FontWeight.w800)),
            ])),
          ]),
        )
        else _dogadjajPicker(),
        const SizedBox(height: 20),
        if (_effDogadjaj == null) ...[
          const Padding(padding: EdgeInsets.all(20),
            child: Text("Odaberite događaj koji ste posjetili da biste ostavili recenziju.",
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted))),
        ] else ...[
        const Text("VAŠA OCJENA", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        Row(children: List.generate(5, (i) => GestureDetector(
          onTap: () => setState(() => _ocjena = i + 1),
          child: Padding(padding: const EdgeInsets.only(right: 6),
            child: Icon(i < _ocjena ? Icons.star_rounded : Icons.star_border_rounded, color: AppColors.amber, size: 36)),
        ))),
        const SizedBox(height: 20),
        const Text("VAŠ DOJAM", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        TextField(controller: _tekst, maxLines: 5, maxLength: 2000,
          decoration: InputDecoration(hintText: "Atmosfera je bila fenomenalna, zvuk perfektan...",
            filled: true, fillColor: AppColors.scaffoldBg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 20),
        Row(children: [
          const Text("FOTOGRAFIJE (MAX 4)", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textMuted, letterSpacing: 0.5)),
          const Spacer(),
          Text("${_fotografije.length} / 4", style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        ]),
        const SizedBox(height: 8),
        SizedBox(
          height: 80,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (int i = 0; i < _fotografije.length; i++)
                Padding(padding: const EdgeInsets.only(right: 8),
                  child: Stack(children: [
                    ClipRRect(borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(_fotografije[i].path), width: 80, height: 80, fit: BoxFit.cover)),
                    Positioned(top: -4, right: -4,
                      child: GestureDetector(onTap: () => setState(() => _fotografije.removeAt(i)),
                        child: const CircleAvatar(radius: 10, backgroundColor: AppColors.brandBlack, child: Icon(Icons.close, size: 14, color: Colors.white)))),
                  ])),
              if (_fotografije.length < 4) GestureDetector(
                onTap: _pickPhoto,
                child: Container(width: 80, height: 80,
                  decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border, style: BorderStyle.solid)),
                  alignment: Alignment.center,
                  child: const Icon(Icons.add_a_photo_outlined, color: AppColors.textMuted)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Expanded(child: Text("Preporučujete li?", style: TextStyle(fontWeight: FontWeight.w700))),
            Switch(value: _preporucuje, onChanged: (v) => setState(() => _preporucuje = v), activeThumbColor: AppColors.primary),
          ])),
        const SizedBox(height: 20),
        if (_error != null) Container(padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(10)),
          child: Text(_error!, style: const TextStyle(color: AppColors.danger))),
        const SizedBox(height: 12),
        PrimaryBtn(label: "Objaviti recenziju", loading: _saving, onTap: _send),
        ],
      ]),
    );
  }
}
