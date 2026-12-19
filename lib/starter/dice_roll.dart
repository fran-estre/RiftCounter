import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/colors.dart';
import 'd20.dart';

/// Cada jugador lanza su dado; gana el número más alto. Si hay empate,
/// vuelven a lanzar solo los empatados.
class DiceRoll extends StatefulWidget {
  final List<String> names;
  final List<Color> colors;
  final math.Random random;
  final ValueChanged<int> onWinner;
  const DiceRoll({
    super.key,
    required this.names,
    required this.colors,
    required this.random,
    required this.onWinner,
  });
  @override
  State<DiceRoll> createState() => _DiceRollState();
}

class _DiceRollState extends State<DiceRoll> {
  late Set<int> playing = {for (var i = 0; i < widget.names.length; i++) i};
  final Map<int, int> rolls = {}; // tirada actual
  final Map<int, int> shown = {}; // último número de cada jugador
  final Set<int> rolling = {};
  int? winner;
  String message = 'Cada jugador toca su dado';

  void _rolled(int i, int n) {
    setState(() {
      rolling.remove(i);
      rolls[i] = n;
      shown[i] = n;
      if (rolls.length < playing.length) return;
      final max = rolls.values.reduce(math.max);
      final best = playing.where((p) => rolls[p] == max).toSet();
      if (best.length == 1) {
        winner = best.first;
        message = '${widget.names[best.first]} gana con $max';
      } else {
        playing = best;
        rolls.clear();
        message =
            'Empate en $max: lanzan otra vez ${best.map((p) => widget.names[p]).join(' y ')}';
      }
    });
    if (winner != null) widget.onWinner(winner!);
  }

  Widget _cell(int i, double size) {
    final out = winner != null ? winner != i : !playing.contains(i);
    final can = winner == null && playing.contains(i) && !rolls.containsKey(i);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(widget.names[i],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w800, color: out ? kMute : kInk)),
      const SizedBox(height: 8),
      D20Die(
        color: widget.colors[i],
        size: size,
        enabled: can,
        dim: out,
        random: widget.random,
        onStart: () => setState(() => rolling.add(i)),
        onRolled: (n) => _rolled(i, n),
      ),
      const SizedBox(height: 4),
      SizedBox(
        height: 36,
        child: Center(
          child: can
              ? Text(rolling.contains(i) ? 'Lanzando…' : 'Toca para lanzar',
                  style: const TextStyle(fontSize: 13, color: kMute))
              : Text('${shown[i]}',
                  style: GoogleFonts.cinzel(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: winner == i ? kGold : kInk)),
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: kMute)),
        Expanded(
          child: LayoutBuilder(builder: (_, box) {
            final n = widget.names.length;
            final rows = (n / 2).ceil();
            final size =
                math.min(box.maxWidth / 2 - 20, box.maxHeight / rows - 90).clamp(40.0, 230.0);
            return Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              for (var r = 0; r < rows; r++)
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  for (var i = r * 2; i < math.min(n, r * 2 + 2); i++)
                    SizedBox(width: box.maxWidth / 2 - 8, child: Center(child: _cell(i, size))),
                ]),
            ]);
          }),
        ),
      ]);
}
