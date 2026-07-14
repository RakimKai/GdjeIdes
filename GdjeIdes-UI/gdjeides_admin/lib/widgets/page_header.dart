import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/providers/obavijest_provider.dart';
import 'package:gdjeides_admin/utils/util.dart';

class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  const PageHeader({super.key, required this.title, this.subtitle, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textDark, height: 1.1)),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
                ],
              ],
            ),
          ),
          for (int i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            actions[i],
          ],
        ],
      ),
    );
  }
}

class PrimaryAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const PrimaryAction({super.key, required this.label, this.icon = Icons.add_rounded, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 0,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class SecondaryAction extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  const SecondaryAction({super.key, required this.label, this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final child = icon != null
        ? Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 16, color: AppColors.textDark), const SizedBox(width: 8), Text(label)])
        : Text(label);
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textDark,
        side: const BorderSide(color: AppColors.border),
        backgroundColor: AppColors.cardBg,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      child: child,
    );
  }
}

class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});
  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  int _neprocitanih = 0;

  @override
  void initState() { super.initState(); _refresh(); }

  Future<void> _refresh() async {
    try {
      final r = await context.read<ObavijestProvider>().get(filter: {"SamoNeprocitane": true, "PageSize": 1});
      if (!mounted) return;
      setState(() { _neprocitanih = r.count; });
    } catch (_) {}
  }

  Future<void> _open() async {
    List list = [];
    try {
      final r = await context.read<ObavijestProvider>().get(filter: {"PageSize": 20});
      list = r.result;
    } catch (_) {}
    if (!mounted) return;
    await showDialog(context: context, builder: (dCtx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: SizedBox(width: 460, child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
          child: Row(children: [
            const Expanded(child: Text("Obavijesti", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
            if (list.isNotEmpty) TextButton(
              onPressed: () async {
                try { await context.read<ObavijestProvider>().sveProcitano(); } catch (_) {}
                if (dCtx.mounted) Navigator.pop(dCtx);
              },
              child: const Text("Označi sve pročitanim"),
            ),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(dCtx)),
          ]),
        ),
        const Divider(height: 1),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: list.isEmpty
              ? const Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Text("Nema obavijesti", style: TextStyle(color: AppColors.textMuted)))
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final o = list[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: o.procitano ? AppColors.scaffoldBg : AppColors.primaryLightBg,
                        child: Icon(Icons.notifications_none_rounded, size: 18, color: o.procitano ? AppColors.textMuted : AppColors.primary),
                      ),
                      title: Text(o.naslov, style: TextStyle(fontWeight: o.procitano ? FontWeight.w500 : FontWeight.w700)),
                      subtitle: (o.poruka ?? "").isEmpty ? null : Text(o.poruka!, maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: Text("${o.datum.day}.${o.datum.month}.", style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    );
                  },
                ),
        ),
      ])),
    ));
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = _neprocitanih > 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: _open,
          icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textDark),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.cardBg,
            side: const BorderSide(color: AppColors.border),
            padding: const EdgeInsets.all(12),
          ),
        ),
        if (hasUnread)
          Positioned(
            right: 4, top: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(10)),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(_neprocitanih > 99 ? "99+" : "$_neprocitanih",
                textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
            ),
          ),
      ],
    );
  }
}
