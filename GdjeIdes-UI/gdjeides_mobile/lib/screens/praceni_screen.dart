import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/event_card.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class PraceniScreen extends StatefulWidget {
  const PraceniScreen({super.key});
  @override
  State<PraceniScreen> createState() => _PraceniScreenState();
}

class _PraceniScreenState extends State<PraceniScreen> {
  List<Dogadjaj> _data = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final r = await Api.get("praceni/feed", {"page": 1, "pageSize": 50});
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
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark,
        title: const Text("Praćeno", style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [IconButton(icon: const Icon(Icons.sort_rounded), onPressed: () {})],
      ),
      body: _loading ? const AppLoading()
        : _data.isEmpty ? const EmptyHint(title: "Vaš feed je prazan", message: "Pratite izvođače i organizatore u njihovim profilima.", icon: Icons.bookmark_outline_rounded)
        : ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: _data.length,
          itemBuilder: (_, i) {
            final d = _data[i];
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.event_note_outlined, size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Expanded(child: Text("Novi događaj od ${d.organizator?.naziv ?? "praćenog"}",
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  Text(Formatters.dateShort(d.datum), style: const TextStyle(color: AppColors.textFaint, fontSize: 11)),
                ]),
                const SizedBox(height: 10),
                EventTallCard(d: d, colorIndex: i),
              ]),
            );
          },
        ),
    );
  }
}
