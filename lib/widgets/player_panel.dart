import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/colors.dart';
import '../entities/game.dart';
import '../entities/player.dart';
import 'card_frame.dart';
import 'turn_border.dart';

/// Panel de un jugador: nombre, marcador y campos de batalla.
class PlayerPanel extends StatelessWidget {
  final int index;
  final Game game;

  /// Suma o resta puntos a mano (+1 / −1).
  final ValueChanged<int> onAdjust;

  /// Puntúa el campo [k]; [hold] es true al mantener y false al conquistar.
  final void Function(int k, bool hold) onScore;

  const PlayerPanel({
    super.key,
    required this.index,
    required this.game,
    required this.onAdjust,
    required this.onScore,
  });

  @override
  Widget build(BuildContext context) {
    final i = index;
    final p = game.players[i];
    final on = i == game.active && !game.over;
    final cs = game.pal(i);
    final c1 = cs[0], c2 = cs[1];
    final ll = p.legLine;
    Widget body = Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: on
            ? [
                const BoxShadow(color: kGold, spreadRadius: 2),
                BoxShadow(color: kGold.withValues(alpha: .35), blurRadius: 24),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: CardFramePainter(c1, c2, on),
        child: Stack(fit: StackFit.expand, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 21),
            child: Column(children: [
        // Banda con el nombre, como la barra de título de una carta
        TurnBorder(
          active: on,
          child: ClipPath(
            clipper: const BannerClipper(),
            child: Container(
              margin: const EdgeInsets.only(left: 24),
              padding: const EdgeInsets.fromLTRB(22, 5, 18, 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.lerp(c1, Colors.black, .26)!,
                    Color.lerp(c2, Colors.black, .26)!,
                  ],
                  stops: const [.15, .85],
                ),
                border: const Border(top: BorderSide(color: Colors.white38)),
              ),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(p.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.15,
                              shadows: [Shadow(color: Colors.black54, blurRadius: 2, offset: Offset(0, 1))])),
                      if (ll.isNotEmpty)
                        Text(ll,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xD9FFFFFF),
                                height: 1.15,
                                shadows: [Shadow(color: Colors.black54, blurRadius: 2)])),
                    ],
                  ),
                ),
                if (on)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration:
                        BoxDecoration(color: kGold, borderRadius: BorderRadius.circular(4)),
                    child: const Text('Su turno',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w800, color: kGoldDark)),
                  ),
              ]),
            ),
          ),
        ),
        Expanded(
          child: Row(children: [
            // Con la partida terminada solo se corrige con «Deshacer».
            _round('−', game.over ? null : () => onAdjust(-1)),
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Flexible(
                  child: FittedBox(
                    child: Text('${p.score}',
                        style: GoogleFonts.cinzel(
                            fontSize: 110, fontWeight: FontWeight.w800, height: 1)),
                  ),
                ),
                Text('faltan ${math.max(0, game.target - p.score)}',
                    style: const TextStyle(fontSize: 13, color: kMute)),
              ]),
            ),
            _round('+', game.over ? null : () => onAdjust(1)),
          ]),
        ),
        const SizedBox(height: 6),
        if (on) _bfRow() else _pips(p, c1, c2),
            ]),
          ),
          // Rombo de la esquina, como el coste de una carta
          Positioned(left: 2, top: 2, child: _gem(i + 1)),
        ]),
      ),
    );
    if (game.flip && game.players.length == 2 && i == 0) {
      body = RotatedBox(quarterTurns: 2, child: body);
    }
    return body;
  }

  Widget _round(String t, VoidCallback? f) => SizedBox(
        width: 60,
        height: 60,
        child: TextButton(
          onPressed: f,
          style: TextButton.styleFrom(
            shape: const CircleBorder(),
            backgroundColor: Colors.black26,
            foregroundColor: kInk,
            disabledBackgroundColor: Colors.black12,
            disabledForegroundColor: Colors.white24,
            padding: EdgeInsets.zero,
          ),
          child: Text(t, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
        ),
      );

  Widget _gem(int n) => SizedBox(
        width: 44,
        height: 44,
        child: Stack(alignment: Alignment.center, children: [
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 27,
              height: 27,
              decoration: BoxDecoration(
                color: const Color(0xFFF4EFE2),
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: kGold, width: 2.5),
                boxShadow: const [BoxShadow(color: Color(0xFF0B0A14), spreadRadius: 1.5)],
              ),
            ),
          ),
          Text('$n',
              style: GoogleFonts.cinzel(
                  fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF14110F))),
        ]),
      );

  Widget _pips(Player p, Color c1, Color c2) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 7,
          runSpacing: 7,
          children: [
            for (var k = 0; k < game.target; k++)
              Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: k < p.score
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [c1, c1, c2, c2],
                            stops: const [0, .5, .5, 1],
                          )
                        : null,
                    border: Border.all(
                      width: 2,
                      color: k < p.score
                          ? c1
                          : (k == game.target - 1 ? kGold : Colors.white38),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );

  Widget _bfRow() => Row(children: [
        for (var k = 0; k < game.bf; k++)
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.all(5),
              decoration: ShapeDecoration(
                color: Colors.black38,
                shape: BeveledRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: kGold.withValues(alpha: .35)),
                ),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                FittedBox(
                  child: Text(
                    'Campo ${k + 1}${game.scored[k] ? ' · puntuado' : ''}',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: game.scored[k] ? kGold : kMute),
                  ),
                ),
                const SizedBox(height: 4),
                Row(children: [
                  _bfBtn('Mantener', game.scored[k] ? null : () => onScore(k, true)),
                  _bfBtn('Conquistar', game.scored[k] ? null : () => onScore(k, false),
                      gold: true),
                ]),
              ]),
            ),
          ),
      ]);

  Widget _bfBtn(String t, VoidCallback? f, {bool gold = false}) => Expanded(
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: SizedBox(
            height: 40,
            child: TextButton(
              onPressed: f,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                backgroundColor: gold ? kGold : Colors.white12,
                foregroundColor: gold ? kGoldDark : kInk,
                disabledBackgroundColor: Colors.white.withValues(alpha: .04),
                disabledForegroundColor: Colors.white30,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: FittedBox(
                child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ),
      );
}
