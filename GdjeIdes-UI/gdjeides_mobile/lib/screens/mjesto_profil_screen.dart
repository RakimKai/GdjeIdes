import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/event_card.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class MjestoProfilScreen extends StatefulWidget {
  final Mjesto mjesto;
  const MjestoProfilScreen({super.key, required this.mjesto});
  @override
  State<MjestoProfilScreen> createState() => _MjestoProfilScreenState();
}

class _MjestoProfilScreenState extends State<MjestoProfilScreen> {
  List<Dogadjaj> _dogadjaji = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final r = await Api.get("mjesta/${widget.mjesto.id}/dogadjaji");
      if (!mounted) return;
      setState(() { _dogadjaji = (r as List).map((e) => Dogadjaj.fromJson(e)).toList(); _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.mjesto;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark, title: Text(m.naziv, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(children: [
        PosterPlaceholder(height: 200, color: AppColors.brandBlack, radius: BorderRadius.zero),
        Padding(padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.naziv, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.place_outlined, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text("${m.adresa}, ${m.grad}", style: const TextStyle(color: AppColors.textMuted)),
            ]),
            if (m.prosjecnaOcjena > 0) Padding(padding: const EdgeInsets.only(top: 6),
              child: Row(children: [
                ...List.generate(5, (j) => Icon(j < m.prosjecnaOcjena.round() ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 16, color: AppColors.amber)),
                const SizedBox(width: 6),
                Text("★ ${m.prosjecnaOcjena.toStringAsFixed(1)}",
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textDark, fontSize: 13)),
              ])),
            const SizedBox(height: 16),
            _map(m),
            const SizedBox(height: 16),
            const Text("Sadržaji", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (m.imaParking) _amenity(Icons.local_parking, "Parking"),
              if (m.imaHranu) _amenity(Icons.restaurant_outlined, "Hrana"),
              if (m.imaBar) _amenity(Icons.local_bar_outlined, "Bar"),
              if (m.imaPristup) _amenity(Icons.accessible, "Pristup"),
              _amenity(Icons.groups_outlined, "Kapacitet ${m.kapacitet}"),
            ]),
            const SizedBox(height: 24),
            const Text("Predstojeći događaji", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 10),
            SizedBox(height: 260, child: _loading ? const AppLoading() : _dogadjaji.isEmpty
              ? const EmptyHint(title: "Nema predstojećih")
              : ListView.builder(scrollDirection: Axis.horizontal, itemCount: _dogadjaji.length,
                  itemBuilder: (_, i) => EventTallCard(d: _dogadjaji[i], colorIndex: i))),
          ])),
      ]),
    );
  }

  Widget _map(Mjesto m) {
    // Fallback na Sarajevo ako lat/lon nisu postavljeni
    final lat = m.latitude ?? 43.8563;
    final lon = m.longitude ?? 18.4131;
    final point = LatLng(lat, lon);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 200,
        child: Stack(children: [
          FlutterMap(
            options: MapOptions(initialCenter: point, initialZoom: 14, interactionOptions: const InteractionOptions(flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag)),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'ba.gdjeides.mobile',
              ),
              MarkerLayer(markers: [
                Marker(point: point, width: 40, height: 40,
                  child: const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 36)),
              ]),
            ],
          ),
          Positioned(right: 8, bottom: 8,
            child: ElevatedButton.icon(
              onPressed: () async {
                final uri = Uri.parse("https://www.google.com/maps/dir/?api=1&destination=$lat,$lon");
                if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              icon: const Icon(Icons.directions_rounded, size: 16),
              label: const Text("Navigacija"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.textDark, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 2),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _amenity(IconData ic, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: AppColors.scaffoldBg, borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(ic, size: 14, color: AppColors.textMuted), const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: AppColors.textDark, fontSize: 12, fontWeight: FontWeight.w600)),
    ]),
  );
}
