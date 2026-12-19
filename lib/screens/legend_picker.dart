import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/colors.dart';
import '../data/legends.dart';
import '../entities/domain.dart';
import '../entities/legend.dart';
import '../widgets/domain_dots.dart';

/// Devuelve el id elegido, '' para «Sin leyenda», o null si se cierra.
class LegendPicker extends StatefulWidget {
  final String? current;
  const LegendPicker({super.key, this.current});
  @override
  State<LegendPicker> createState() => _LegendPickerState();
}

class _LegendPickerState extends State<LegendPicker> {
  final q = TextEditingController();
  final fil = <String>[];

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  bool _ok(Legend l) {
    final t = q.text.trim().toLowerCase();
    return fil.every(l.domains.contains) &&
        (t.isEmpty || '${l.champion} ${l.title}'.toLowerCase().contains(t));
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (final s in kSets) {
      final list = Legends.all.where((l) => l.set == s[0] && _ok(l)).toList()
        ..sort((a, b) => a.champion.compareTo(b.champion));
      if (list.isEmpty) continue;
      rows.add(Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
        child: Text(s[1],
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kGold)),
      ));
      for (final l in list) {
        final sel = l.id == widget.current;
        rows.add(Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Material(
            color: Colors.white.withValues(alpha: .04),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: sel ? const BorderSide(color: kGold, width: 2) : BorderSide.none,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.pop(context, l.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(children: [
                  legendDots(l),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.champion,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      Text('${l.title} · ${l.domTxt}',
                          style: const TextStyle(fontSize: 12, color: kMute)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ));
      }
    }
    if (rows.isEmpty) {
      rows.add(const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Ninguna leyenda coincide con la búsqueda.', style: TextStyle(color: kMute)),
      ));
    }
    final h = MediaQuery.of(context).size.height;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: h * .85,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Elegir leyenda',
                style: GoogleFonts.cinzel(
                    fontSize: 22, fontWeight: FontWeight.w800, color: kGold)),
            const SizedBox(height: 10),
            TextField(
              controller: q,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Buscar campeón o título',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final e in kDomains.entries)
                FilterChip(
                  showCheckmark: false,
                  selected: fil.contains(e.key),
                  avatar: domDot(e.value.color),
                  label: Text(e.value.es),
                  selectedColor: kGold.withValues(alpha: .25),
                  side: BorderSide(color: fil.contains(e.key) ? kGold : Colors.white24),
                  onSelected: (on) => setState(() {
                    if (on) {
                      if (fil.length == 2) fil.removeAt(0);
                      fil.add(e.key);
                    } else {
                      fil.remove(e.key);
                    }
                  }),
                ),
            ]),
            const SizedBox(height: 4),
            Expanded(child: ListView(children: rows)),
            Row(children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context, ''),
                  child: const Text('Sin leyenda'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: kGold, foregroundColor: kGoldDark),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cerrar', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
