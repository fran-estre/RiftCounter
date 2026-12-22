import 'package:material_ui/material_ui.dart';

import 'player.dart';

class Game {
  String mode;
  int target, bf, active, round;

  /// Quién jugó el primer turno: cada ronda empieza al volver a ese jugador.
  int first;
  bool flip, team, over;
  List<Player> players;
  List<bool> scored;
  List<String> log;

  Game({
    required this.mode,
    required this.target,
    required this.bf,
    required this.flip,
    required this.team,
    required this.players,
    this.active = 0,
    this.first = 0,
    this.round = 1,
    this.over = false,
    List<bool>? scored,
    List<String>? log,
  })  : scored = scored ?? List<bool>.filled(bf, false),
        log = log ?? <String>[];

  Map<String, dynamic> toJson() => {
        'mode': mode, 'target': target, 'bf': bf, 'flip': flip, 'team': team,
        'active': active, 'first': first, 'round': round, 'over': over,
        'players': players.map((p) => p.toJson()).toList(),
        'scored': scored, 'log': log,
      };

  factory Game.fromJson(Map<String, dynamic> j) => Game(
        mode: j['mode'] as String,
        target: j['target'] as int,
        bf: j['bf'] as int,
        flip: j['flip'] as bool,
        team: j['team'] as bool,
        active: j['active'] as int,
        first: j['first'] as int? ?? 0, // no existe en partidas antiguas
        round: j['round'] as int,
        over: j['over'] as bool,
        players: (j['players'] as List)
            .map((e) => Player.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        scored: (j['scored'] as List).cast<bool>().toList(),
        log: (j['log'] as List).cast<String>().toList(),
      );

  Game rematch() => Game(
        mode: mode, target: target, bf: bf, flip: flip, team: team,
        players: players.map((p) => Player(p.name, p.color, legs: [...p.legs])).toList(),
      );

  /// Los dos colores del panel: los dominios de la (primera) leyenda,
  /// o el color elegido a mano. Si un jugador anterior tiene la misma
  /// pareja de dominios, este se aclara para distinguirlos.
  List<Color> pal(int i) {
    final p = players[i];
    final l = p.legends;
    if (l.isEmpty) return [Color(p.color), Color(p.color)];
    var c = l.first.colors;
    var same = 0;
    for (var j = 0; j < i; j++) {
      final o = players[j].legends;
      if (o.isNotEmpty && o.first.key == l.first.key) same++;
    }
    if (same > 0) c = [for (final x in c) Color.lerp(x, Colors.white, .28 * same)!];
    return c;
  }
}
