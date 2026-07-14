import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/event_card.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class KalendarScreen extends StatefulWidget {
  const KalendarScreen({super.key});
  @override
  State<KalendarScreen> createState() => _KalendarScreenState();
}

class _KalendarScreenState extends State<KalendarScreen> {
  DateTime _focused = DateTime.now();
  DateTime? _selected;
  Map<DateTime, List<Dogadjaj>> _byDay = {};
  bool _loading = true;

  @override
  void initState() { super.initState(); _selected = DateTime.now(); _load(); }

  Future<void> _load() async {
    try {
      final od = DateTime(_focused.year, _focused.month, 1);
      final doD = DateTime(_focused.year, _focused.month + 1, 0);
      final r = await Api.get("dogadjaji", {"PageSize": 100, "DatumOd": od.toIso8601String(), "DatumDo": doD.toIso8601String()});
      final list = ((r['results'] ?? []) as List).map((e) => Dogadjaj.fromJson(e)).toList();
      final map = <DateTime, List<Dogadjaj>>{};
      for (final d in list) {
        final k = DateTime(d.datum.year, d.datum.month, d.datum.day);
        map.putIfAbsent(k, () => []).add(d);
      }
      if (!mounted) return;
      setState(() { _byDay = map; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final selectedKey = _selected == null ? null : DateTime(_selected!.year, _selected!.month, _selected!.day);
    final selectedEvents = selectedKey != null ? (_byDay[selectedKey] ?? []) : <Dogadjaj>[];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark, title: const Text("Kalendar", style: TextStyle(fontWeight: FontWeight.w800))),
      body: _loading ? const AppLoading() : Column(children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TableCalendar<Dogadjaj>(
            firstDay: DateTime.utc(2020),
            lastDay: DateTime.utc(2030),
            focusedDay: _focused,
            selectedDayPredicate: (d) => isSameDay(_selected, d),
            onDaySelected: (s, f) { setState(() { _selected = s; _focused = f; }); },
            onPageChanged: (f) { _focused = f; _load(); },
            eventLoader: (day) => _byDay[DateTime(day.year, day.month, day.day)] ?? [],
            calendarFormat: CalendarFormat.month,
            locale: 'bs',
            availableGestures: AvailableGestures.horizontalSwipe,
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true, titleTextStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(color: AppColors.primaryLightBg, shape: BoxShape.circle),
              todayTextStyle: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800),
              selectedDecoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              markerDecoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              outsideDaysVisible: false,
            ),
          ),
        ),
        if (_selected != null) Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(children: [
            const Icon(Icons.event_outlined, size: 16, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Expanded(child: Text(toBeginningOfSentenceCase(DateFormat('EEEE, d. MMMM', 'bs').format(_selected!)) ?? "",
              style: const TextStyle(fontWeight: FontWeight.w800))),
            Text("${selectedEvents.length} događaja", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ])),
        Expanded(child: selectedEvents.isEmpty ? const EmptyHint(title: "Nema događaja", icon: Icons.event_busy_rounded)
          : ListView.builder(itemCount: selectedEvents.length,
              itemBuilder: (_, i) => EventListTile(d: selectedEvents[i], colorIndex: i))),
      ]),
    );
  }
}
