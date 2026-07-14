import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/models/organizator.dart';
import 'package:gdjeides_admin/providers/organizator_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/app_card.dart';
import 'package:gdjeides_admin/widgets/custom_input.dart';
import 'package:gdjeides_admin/widgets/empty_state.dart';
import 'package:gdjeides_admin/widgets/loading_spinner.dart';
import 'package:gdjeides_admin/widgets/master_screen.dart';
import 'package:gdjeides_admin/widgets/page_header.dart';
import 'package:gdjeides_admin/widgets/search_input.dart';

class KategorijeScreen extends StatefulWidget {
  const KategorijeScreen({super.key});
  @override
  State<KategorijeScreen> createState() => _KategorijeScreenState();
}

class _KategorijeScreenState extends State<KategorijeScreen> {
  List<Kategorija> _list = [];
  int _count = 0;
  bool _loading = true;
  String _search = "";

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await context.read<KategorijaProvider>().get(filter: {
        if (_search.isNotEmpty) "Naziv": _search,
        "PageSize": 200,
      });
      if (!mounted) return;
      setState(() { _list = r.result; _count = r.count; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _openForm(Kategorija? edit) async {
    await showDialog(context: context, builder: (_) => KategorijaFormDialog(edit: edit, all: _list));
    _load();
  }

  Future<void> _delete(Kategorija k) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Brisanje kategorije"),
        content: Text("Obrisati kategoriju '${k.naziv}'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Otkaži")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Obriši"),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await context.read<KategorijaProvider>().delete(k.id);
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MasterScreen(
      selectedIndex: 9,
      child: ContentScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: "Kategorije",
              subtitle: "$_count kategorija",
              actions: [
                SearchInput(width: 280, onChanged: (v) { _search = v; _load(); }),
                const NotificationBell(),
                PrimaryAction(label: "Nova kategorija", onTap: () => _openForm(null)),
              ],
            ),
            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(40), child: LoadingSpinner()))
            else if (_list.isEmpty)
              const AppCard(child: EmptyState(title: "Nema kategorija"))
            else
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (int i = 0; i < _list.length; i++) ...[
                      if (i > 0) const Divider(height: 1, color: AppColors.borderLight),
                      _row(_list[i]),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(Kategorija k) {
    final parent = k.parentId == null ? null : _list.firstWhere(
      (x) => x.id == k.parentId,
      orElse: () => Kategorija(id: 0, naziv: "—"),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryLightBg,
            child: Text(
              (k.ikona ?? k.naziv).substring(0, 1).toUpperCase(),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(k.naziv, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (parent != null && parent.id != 0)
                  Text("Nadkategorija: ${parent.naziv}",
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted),
            tooltip: "Uredi",
            onPressed: () => _openForm(k),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
            tooltip: "Obriši",
            onPressed: () => _delete(k),
          ),
        ],
      ),
    );
  }
}

class KategorijaFormDialog extends StatefulWidget {
  final Kategorija? edit;
  final List<Kategorija> all;
  const KategorijaFormDialog({super.key, this.edit, required this.all});
  @override
  State<KategorijaFormDialog> createState() => _KategorijaFormDialogState();
}

class _KategorijaFormDialogState extends State<KategorijaFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _naziv, _ikona;
  int? _parentId;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _naziv = TextEditingController(text: e?.naziv ?? "");
    _ikona = TextEditingController(text: e?.ikona ?? "");
    _parentId = e?.parentId;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    final body = {
      "naziv": _naziv.text.trim(),
      "ikona": _ikona.text.trim().isEmpty ? null : _ikona.text.trim(),
      "parentId": _parentId,
    };
    try {
      final p = context.read<KategorijaProvider>();
      if (widget.edit == null) {
        await p.insert(body);
      } else {
        await p.update(widget.edit!.id, body);
      }
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() { _error = e.toString().replaceAll("Exception: ", ""); _saving = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final parentOptions = widget.all.where((k) => widget.edit == null || k.id != widget.edit!.id).toList();
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.edit == null ? "Nova kategorija" : "Uredi: ${widget.edit!.naziv}",
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 20),
                  if (_error != null) Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(8)),
                      child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
                    ),
                  ),
                  CustomInput(
                    labelText: "Naziv",
                    controller: _naziv,
                    validator: (v) => v == null || v.trim().length < 2 ? "Min. 2 karaktera" : null,
                  ),
                  const SizedBox(height: 12),
                  CustomInput(labelText: "Ikona (opcionalno)", controller: _ikona),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int?>(
                    value: _parentId,
                    decoration: InputDecoration(
                      labelText: "Nadkategorija (opcionalno)",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text("— Nema —")),
                      ...parentOptions.map((k) => DropdownMenuItem<int?>(value: k.id, child: Text(k.naziv))),
                    ],
                    onChanged: (v) => setState(() => _parentId = v),
                  ),
                  const SizedBox(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text("Otkaži")),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      ),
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
