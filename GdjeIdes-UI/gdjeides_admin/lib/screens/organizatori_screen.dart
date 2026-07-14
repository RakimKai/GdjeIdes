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

class OrganizatoriScreen extends StatefulWidget {
  const OrganizatoriScreen({super.key});
  @override
  State<OrganizatoriScreen> createState() => _OrganizatoriScreenState();
}

class _OrganizatoriScreenState extends State<OrganizatoriScreen> {
  List<Organizator> _list = [];
  int _count = 0;
  bool _loading = true;
  String _search = "";

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await context.read<OrganizatorProvider>().get(filter: {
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

  Future<void> _openForm(Organizator? edit) async {
    await showDialog(context: context, builder: (_) => OrganizatorFormDialog(edit: edit));
    _load();
  }

  Future<void> _delete(Organizator o) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Brisanje organizatora"),
        content: Text("Obrisati organizatora '${o.naziv}'?"),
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
      await context.read<OrganizatorProvider>().delete(o.id);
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
      selectedIndex: 10,
      child: ContentScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: "Organizatori",
              subtitle: "$_count organizatora",
              actions: [
                SearchInput(width: 280, onChanged: (v) { _search = v; _load(); }),
                const NotificationBell(),
                PrimaryAction(label: "Novi organizator", onTap: () => _openForm(null)),
              ],
            ),
            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(40), child: LoadingSpinner()))
            else if (_list.isEmpty)
              const AppCard(child: EmptyState(title: "Nema organizatora"))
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

  Widget _row(Organizator o) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryLightBg,
            child: Text(
              o.naziv.substring(0, 1).toUpperCase(),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(o.naziv, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(width: 8),
                  if (o.isVerifikovan)
                    const Icon(Icons.verified, size: 14, color: AppColors.primary),
                  if (o.isTopOrganizator)
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Icon(Icons.star, size: 14, color: Colors.amber),
                    ),
                ]),
                Text(
                  [o.grad, o.kontaktEmail].where((x) => x != null && x.isNotEmpty).join(" · "),
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          Text("${o.brojDogadjaja} događaja",
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted),
            tooltip: "Uredi",
            onPressed: () => _openForm(o),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
            tooltip: "Obriši",
            onPressed: () => _delete(o),
          ),
        ],
      ),
    );
  }
}

class OrganizatorFormDialog extends StatefulWidget {
  final Organizator? edit;
  const OrganizatorFormDialog({super.key, this.edit});
  @override
  State<OrganizatorFormDialog> createState() => _OrganizatorFormDialogState();
}

class _OrganizatorFormDialogState extends State<OrganizatorFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _naziv, _opis, _grad, _email, _telefon, _web, _korisnikId;
  bool _verifikovan = false, _top = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _naziv = TextEditingController(text: e?.naziv ?? "");
    _opis = TextEditingController(text: e?.opis ?? "");
    _grad = TextEditingController(text: e?.grad ?? "");
    _email = TextEditingController(text: e?.kontaktEmail ?? "");
    _telefon = TextEditingController(text: e?.kontaktTelefon ?? "");
    _web = TextEditingController(text: e?.webStranica ?? "");
    _korisnikId = TextEditingController();
    _verifikovan = e?.isVerifikovan ?? false;
    _top = e?.isTopOrganizator ?? false;
  }

  String? _emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final ok = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$").hasMatch(v.trim());
    return ok ? null : "Neispravan email";
  }

  String? _urlValidator(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final ok = RegExp(r"^https?://").hasMatch(v.trim());
    return ok ? null : "URL mora počinjati sa http:// ili https://";
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    final body = {
      "naziv": _naziv.text.trim(),
      "opis": _opis.text.trim().isEmpty ? null : _opis.text.trim(),
      "grad": _grad.text.trim().isEmpty ? null : _grad.text.trim(),
      "isVerifikovan": _verifikovan,
      "isTopOrganizator": _top,
      "kontaktEmail": _email.text.trim().isEmpty ? null : _email.text.trim(),
      "kontaktTelefon": _telefon.text.trim().isEmpty ? null : _telefon.text.trim(),
      "webStranica": _web.text.trim().isEmpty ? null : _web.text.trim(),
      "korisnikId": int.tryParse(_korisnikId.text.trim()),
    };
    try {
      final p = context.read<OrganizatorProvider>();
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
                  Text(widget.edit == null ? "Novi organizator" : "Uredi: ${widget.edit!.naziv}",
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
                  CustomInput(labelText: "Opis", controller: _opis, maxLines: 3),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: CustomInput(labelText: "Grad", controller: _grad)),
                    const SizedBox(width: 12),
                    Expanded(child: CustomInput(
                      labelText: "Kontakt email",
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      validator: _emailValidator,
                    )),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: CustomInput(
                      labelText: "Kontakt telefon",
                      controller: _telefon,
                      keyboardType: TextInputType.phone,
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: CustomInput(
                      labelText: "Web stranica",
                      controller: _web,
                      validator: _urlValidator,
                    )),
                  ]),
                  const SizedBox(height: 12),
                  CustomInput(
                    labelText: "KorisnikId (opcionalno)",
                    controller: _korisnikId,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    FilterChip(
                      label: const Text("Verifikovan"),
                      selected: _verifikovan,
                      onSelected: (v) => setState(() => _verifikovan = v),
                    ),
                    FilterChip(
                      label: const Text("Top organizator"),
                      selected: _top,
                      onSelected: (v) => setState(() => _top = v),
                    ),
                  ]),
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
