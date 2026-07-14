import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/detalji_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

Future<void> _toggleFavorit(BuildContext context, Dogadjaj d, VoidCallback onChanged) async {
  if (!Authorization.isAuthenticated) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Prijavite se za dodavanje u favorite")),
    );
    return;
  }
  try {
    final r = await Api.post("favoriti/toggle/${d.id}");
    d.jeFavorit = (r is Map && r['isFavorit'] == true);
    onChanged();
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}

class EventTallCard extends StatefulWidget {
  final Dogadjaj d;
  final int colorIndex;
  const EventTallCard({super.key, required this.d, this.colorIndex = 0});
  @override
  State<EventTallCard> createState() => _EventTallCardState();
}

class _EventTallCardState extends State<EventTallCard> {
  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final bg = AppColors.posterColors[widget.colorIndex % AppColors.posterColors.length];
    final dana = d.datum.difference(DateTime.now()).inDays;
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetaljiScreen(dogadjaj: d))),
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            PosterPlaceholder(height: 200, color: bg, radius: BorderRadius.circular(14), imageUrl: d.posterPath),
            Positioned(top: 10, left: 10, child: dana > 0 ? Pill.zaDana(dana) : Pill.danas()),
            Positioned(top: 6, right: 6, child: _FavoritBubble(
              jeFavorit: d.jeFavorit,
              onTap: () => _toggleFavorit(context, d, () { if (mounted) setState(() {}); }),
            )),
          ]),
          const SizedBox(height: 10),
          Text(d.naziv, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 2),
          Text("${d.mjesto?.naziv ?? ""}, ${d.mjesto?.grad ?? ""}", style: const TextStyle(color: AppColors.textMuted, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(Formatters.dateShort(d.datum), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          if (d.minCijena != null) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppColors.primaryLightBg, borderRadius: BorderRadius.circular(20)),
              child: Text("od ${d.minCijena!.toStringAsFixed(0)} KM",
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 11)),
            ),
          ],
        ]),
      ),
    );
  }
}

class EventListTile extends StatefulWidget {
  final Dogadjaj d;
  final int colorIndex;
  const EventListTile({super.key, required this.d, this.colorIndex = 0});
  @override
  State<EventListTile> createState() => _EventListTileState();
}

class _EventListTileState extends State<EventListTile> {
  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final bg = AppColors.posterColors[widget.colorIndex % AppColors.posterColors.length];
    final dana = d.datum.difference(DateTime.now()).inDays;
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetaljiScreen(dogadjaj: d))),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          PosterPlaceholder(width: 60, height: 60, color: bg, radius: BorderRadius.circular(10), imageUrl: d.posterPath),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(d.naziv, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text("${d.mjesto?.naziv ?? ""}", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            const SizedBox(height: 4),
            Row(children: [
              Text(Formatters.dateShort(d.datum), style: const TextStyle(fontSize: 11, color: AppColors.textFaint)),
              const SizedBox(width: 8),
              Text("· ${Formatters.time(d.vrijeme)}", style: const TextStyle(fontSize: 11, color: AppColors.textFaint)),
              if (d.minCijena != null) ...[
                const SizedBox(width: 8),
                Text("· od ${d.minCijena!.toStringAsFixed(0)} KM",
                  style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w800)),
              ],
            ]),
          ])),
          if (dana >= 0 && dana <= 7) Pill.zaDana(dana),
          IconButton(
            icon: Icon(
              d.jeFavorit ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: d.jeFavorit ? Colors.redAccent : AppColors.textMuted,
            ),
            onPressed: () => _toggleFavorit(context, d, () { if (mounted) setState(() {}); }),
          ),
        ]),
      ),
    );
  }
}

class _FavoritBubble extends StatelessWidget {
  final bool jeFavorit;
  final VoidCallback onTap;
  const _FavoritBubble({required this.jeFavorit, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.85),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            jeFavorit ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 18,
            color: jeFavorit ? Colors.redAccent : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
