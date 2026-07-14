import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

/// Otvara modal bottom sheet sa listom komentara za recenziju.
/// Vraća ažuriran broj komentara (koji recenzije_screen koristi za lokalni counter).
Future<int?> showKomentariSheet(BuildContext context, int recenzijaId, int inicijalniBroj) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _KomentariSheet(recenzijaId: recenzijaId, inicijalniBroj: inicijalniBroj),
  );
}

class _KomentariSheet extends StatefulWidget {
  final int recenzijaId;
  final int inicijalniBroj;
  const _KomentariSheet({required this.recenzijaId, required this.inicijalniBroj});
  @override
  State<_KomentariSheet> createState() => _KomentariSheetState();
}

class _KomentariSheetState extends State<_KomentariSheet> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  List<RecenzijaKomentar> _data = [];
  bool _loading = true;
  bool _sending = false;
  late int _brojKomentara;

  @override
  void initState() {
    super.initState();
    _brojKomentara = widget.inicijalniBroj;
    _load();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await Api.get("recenzije/${widget.recenzijaId}/komentari");
      if (!mounted) return;
      final list = (r as List).map((e) => RecenzijaKomentar.fromJson(e as Map<String, dynamic>)).toList();
      setState(() {
        _data = list;
        _brojKomentara = list.length;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _send() async {
    final tekst = _ctrl.text.trim();
    if (tekst.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final r = await Api.post("recenzije/${widget.recenzijaId}/komentari", {"tekst": tekst});
      if (!mounted) return;
      final k = RecenzijaKomentar.fromJson(r as Map<String, dynamic>);
      setState(() {
        _data.add(k);
        _brojKomentara = _data.length;
        _ctrl.clear();
        _sending = false;
      });
      await Future.delayed(const Duration(milliseconds: 50));
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _delete(RecenzijaKomentar k) async {
    try {
      await Api.delete("recenzije/komentari/${k.id}");
      if (!mounted) return;
      setState(() {
        _data.removeWhere((x) => x.id == k.id);
        _brojKomentara = _data.length;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SizedBox(
      height: size.height * 0.8,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(children: [
          const SizedBox(height: 8),
          Container(width: 40, height: 4,
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
            child: Row(children: [
              Expanded(child: Text("Komentari ($_brojKomentara)",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop(_brojKomentara)),
            ]),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(child: _loading
            ? const AppLoading()
            : _data.isEmpty
              ? const EmptyHint(title: "Nema komentara", message: "Budi prvi/a koji/a komentira.")
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: _data.length,
                  itemBuilder: (_, i) => _tile(_data[i], i),
                )),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
            child: Row(children: [
              Expanded(child: TextField(
                controller: _ctrl,
                minLines: 1, maxLines: 3,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: "Napiši komentar...",
                  filled: true, fillColor: AppColors.scaffoldBg,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
              )),
              const SizedBox(width: 6),
              Material(
                color: AppColors.primary,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _sending ? null : _send,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: _sending
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _tile(RecenzijaKomentar k, int i) {
    final c = AppColors.posterColors[(i + 1) % AppColors.posterColors.length];
    final me = Authorization.id != null && k.korisnikId == Authorization.id;
    final initial = k.korisnikIme.isNotEmpty ? k.korisnikIme.substring(0, 1).toUpperCase() : "?";
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(radius: 18, backgroundColor: c,
          child: c.computeLuminance() < 0.5
            ? const Icon(Icons.person, color: Colors.white, size: 14)
            : Text(initial, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
        const SizedBox(width: 10),
        Expanded(child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(k.korisnikIme,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
              Text(Formatters.fromNow(k.datum),
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ]),
            const SizedBox(height: 2),
            Text(k.tekst, style: const TextStyle(fontSize: 13, height: 1.35, color: AppColors.textDark)),
          ]),
        )),
        if (me) IconButton(
          icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.textMuted),
          onPressed: () => _delete(k),
          tooltip: "Obriši",
        ),
      ]),
    );
  }
}
