import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/colors.dart';
import '../entities/game.dart';
import 'd20.dart';
import 'dice_roll.dart';
import 'roulette.dart';

enum StarterMethod { roulette, dice }

/// Sortea quién decide el orden: con ruleta o con dados de 20 caras.
/// Devuelve el índice de quien juega el primer turno, o null si se omite.
class StarterScreen extends StatefulWidget {
  final Game game;
  final math.Random? random;
  const StarterScreen({super.key, required this.game, this.random});
  @override
  State<StarterScreen> createState() => _StarterScreenState();
}

class _StarterScreenState extends State<StarterScreen> {
  late final math.Random rnd = widget.random ?? math.Random();
  late final List<String> names = [for (final p in widget.game.players) p.name];
  late final List<Color> colors = _distinctColors();
  StarterMethod? method;
  int? winner;

  /// El color de cada panel, cambiado si se confunde con el de otro jugador.
  List<Color> _distinctColors() {
    double gap(Color a, Color b) {
      final d = (HSVColor.fromColor(a).hue - HSVColor.fromColor(b).hue).abs();
      return math.min(d, 360 - d);
    }

    final out = <Color>[];
    for (var i = 0; i < names.length; i++) {
      final options = [...widget.game.pal(i), for (final c in kPalette) Color(c)];
      out.add(options.firstWhere((c) => out.every((o) => gap(c, o) > 18),
          orElse: () => options.first));
    }
    return out;
  }

  Widget _card(StarterMethod m, String title, String text, CustomPainter icon) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Material(
          color: kBg2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: kGold.withValues(alpha: .5)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => method = m),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                CustomPaint(size: const Size.square(84), painter: icon),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title,
                        style: GoogleFonts.cinzel(
                            fontSize: 19, fontWeight: FontWeight.w800, color: kGold)),
                    const SizedBox(height: 4),
                    Text(text, style: const TextStyle(fontSize: 14, color: kMute)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );

  Widget _methods() => Center(
        child: SingleChildScrollView(
          child: Column(children: [
            _card(StarterMethod.roulette, 'Ruleta', 'Una flecha gira y señala a un jugador.',
                RoulettePainter(names: const [], colors: colors)),
            _card(
                StarterMethod.dice,
                'Dado de 20 caras',
                'Cada jugador lanza el suyo. Gana el número más alto.',
                D20Painter(color: colors.first, number: 20)),
          ]),
        ),
      );

  Widget _btn(String t, int first, {bool gold = false}) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SizedBox(
            height: 52,
            child: TextButton(
              onPressed: () => Navigator.pop(context, first),
              style: TextButton.styleFrom(
                backgroundColor: gold ? kGold : kBg2,
                foregroundColor: gold ? kGoldDark : kInk,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ),
      );

  Widget _choice(int w) {
    // Para jugar segundo, empieza quien va justo antes en el orden de la mesa.
    final before = (w - 1 + names.length) % names.length;
    return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
      Text('${names[w]} elige',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.cinzel(fontSize: 22, fontWeight: FontWeight.w800, color: kGold)),
      const SizedBox(height: 2),
      Text('Si va segundo, empieza ${names[before]}.',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, color: kMute)),
      const SizedBox(height: 10),
      Row(children: [
        _btn('Ir primero', w, gold: true),
        _btn('Ir segundo', before),
      ]),
    ]);
  }

  void _won(int w) => setState(() => winner = w);

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(children: [
              Row(children: [
                Expanded(
                  child: Text('¿Quién empieza?',
                      style: GoogleFonts.cinzel(
                          fontSize: 22, fontWeight: FontWeight.w800, color: kGold)),
                ),
                if (winner == null)
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(foregroundColor: kMute),
                    child: const Text('Omitir'),
                  ),
              ]),
              const SizedBox(height: 8),
              Expanded(
                child: switch (method) {
                  null => _methods(),
                  StarterMethod.roulette =>
                    Roulette(names: names, colors: colors, random: rnd, onWinner: _won),
                  StarterMethod.dice =>
                    DiceRoll(names: names, colors: colors, random: rnd, onWinner: _won),
                },
              ),
              // Alto fijo para que la ruleta y los dados no salten al terminar.
              if (method != null)
                SizedBox(
                  height: 128,
                  child: winner != null
                      ? _choice(winner!)
                      : Align(
                          alignment: Alignment.bottomCenter,
                          child: TextButton(
                            onPressed: () => setState(() => method = null),
                            style: TextButton.styleFrom(foregroundColor: kMute),
                            child: const Text('Cambiar de método'),
                          ),
                        ),
                ),
            ]),
          ),
        ),
      );
}
