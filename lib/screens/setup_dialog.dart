import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/colors.dart';
import '../data/legends.dart';
import '../entities/game.dart';
import '../entities/mode_info.dart';
import '../entities/player.dart';
import '../widgets/domain_dots.dart';
import 'legend_picker.dart';

class SetupDialog extends StatefulWidget {
  final Game? previous;
  const SetupDialog({super.key, this.previous});
  @override
  State<SetupDialog> createState() => _SetupDialogState();
}

class _SetupDialogState extends State<SetupDialog> {
  late String mode;
  late int target, bf;
  bool flip = true;
  final names = List.generate(4, (_) => TextEditingController());
  final colors = List<int>.from(kPalette.take(4));
  final legs = List.generate(4, (_) => <String?>[null, null]);

  @override
  void initState() {
    super.initState();
    final p = widget.previous;
    mode = p?.mode ?? '1v1';
    flip = p?.flip ?? true;
    _defaults();
    if (p != null) {
      for (var i = 0; i < p.players.length && i < 4; i++) {
        names[i].text = p.players[i].name;
        colors[i] = p.players[i].color;
        for (var k = 0; k < p.players[i].legs.length && k < 2; k++) {
          legs[i][k] = p.players[i].legs[k];
        }
      }
    }
  }

  void _defaults() {
    final m = kModes[mode]!;
    target = m.target;
    bf = m.bf;
    for (var i = 0; i < 4; i++) {
      final def = RegExp(r'^(Jugador|Equipo) \d$');
      if (names[i].text.isEmpty || def.hasMatch(names[i].text)) {
        names[i].text = '${m.team ? 'Equipo' : 'Jugador'} ${i + 1}';
      }
    }
  }

  @override
  void dispose() {
    for (final c in names) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _stepper(String label, int v, int min, int max, ValueChanged<int> on) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 13, color: kMute)),
          Row(children: [
            IconButton(
                onPressed: v > min ? () => setState(() => on(v - 1)) : null,
                icon: const Icon(Icons.remove)),
            Text('$v', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            IconButton(
                onPressed: v < max ? () => setState(() => on(v + 1)) : null,
                icon: const Icon(Icons.add)),
          ]),
        ]),
      );

  Future<void> _pickLegend(int i, int k) async {
    final res = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kBg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => LegendPicker(current: legs[i][k]),
    );
    if (res == null) return; // cerrado sin elegir
    setState(() => legs[i][k] = res.isEmpty ? null : res);
  }

  Widget _legBtn(int i, int k, bool team) {
    final l = Legends.byId[legs[i][k] ?? ''];
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 50),
      child: SizedBox(
        width: double.infinity,
        height: 44,
        child: OutlinedButton(
          onPressed: () => _pickLegend(i, k),
          style: OutlinedButton.styleFrom(
            foregroundColor: kInk,
            backgroundColor: kBg,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            side: BorderSide(color: l != null ? kGold.withValues(alpha: .5) : Colors.white24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: l == null
              ? Text('Elegir leyenda${team ? ' jugador ${k + 1}' : ''} (opcional)',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kMute, fontSize: 14))
              : Row(children: [
                  legendDots(l),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                            text: l.champion,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(
                            text: '  ${l.title}',
                            style: const TextStyle(color: kMute, fontSize: 12)),
                      ]),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = kModes[mode]!;
    return AlertDialog(
      backgroundColor: kBg2,
      title: Text('Nueva partida',
          style: GoogleFonts.cinzel(fontWeight: FontWeight.w800, color: kGold)),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          DropdownButtonFormField<String>(
            initialValue: mode,
            dropdownColor: kBg2,
            decoration: const InputDecoration(labelText: 'Modo'),
            items: [
              for (final e in kModes.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value.label)),
            ],
            onChanged: (v) => setState(() {
              mode = v!;
              _defaults();
            }),
          ),
          const SizedBox(height: 8),
          Row(children: [
            _stepper('Puntos para ganar', target, 1, 30, (v) => target = v),
            _stepper('Campos', bf, 1, 5, (v) => bf = v),
          ]),
          for (var i = 0; i < m.players; i++) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [
                GestureDetector(
                  onTap: () => setState(() {
                    final at = kPalette.indexOf(colors[i]);
                    colors[i] = kPalette[(at + 1) % kPalette.length];
                  }),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: Color(colors[i]),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white54, width: 2)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: names[i],
                    maxLength: 18,
                    decoration: InputDecoration(
                        counterText: '',
                        labelText: m.team ? 'Equipo ${i + 1}' : 'Jugador ${i + 1}'),
                  ),
                ),
              ]),
            ),
            for (var k = 0; k < (m.team ? 2 : 1); k++) _legBtn(i, k, m.team),
          ],
          if (m.players == 2)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: flip,
              activeThumbColor: kGold,
              title: const Text('Modo cara a cara'),
              subtitle: const Text('Gira el panel de arriba', style: TextStyle(color: kMute)),
              onChanged: (v) => setState(() => flip = v),
            ),
          const Text('Con leyenda, el panel usa los colores de sus dominios. '
              'Sin leyenda, toca el círculo para cambiar el color.',
              style: TextStyle(fontSize: 12, color: kMute)),
        ]),
      ),
      actions: [
        if (widget.previous != null)
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kGoldDark),
          onPressed: () {
            final players = [
              for (var i = 0; i < m.players; i++)
                Player(
                    names[i].text.trim().isEmpty
                        ? '${m.team ? 'Equipo' : 'Jugador'} ${i + 1}'
                        : names[i].text.trim(),
                    colors[i],
                    legs: legs[i].take(m.team ? 2 : 1).whereType<String>().toList())
            ];
            Navigator.pop(
                context,
                Game(
                    mode: mode,
                    target: target,
                    bf: bf,
                    flip: flip && m.players == 2,
                    team: m.team,
                    players: players));
          },
          child: const Text('Empezar', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
