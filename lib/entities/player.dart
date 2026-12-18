import '../data/legends.dart';
import 'legend.dart';

class Player {
  String name;
  int color;
  int score;
  List<String> legs;
  Player(this.name, this.color, {this.score = 0, List<String>? legs}) : legs = legs ?? [];
  Map<String, dynamic> toJson() => {'n': name, 'c': color, 's': score, 'l': legs};
  factory Player.fromJson(Map<String, dynamic> j) => Player(
        j['n'] as String,
        j['c'] as int,
        score: j['s'] as int,
        legs: (j['l'] as List?)?.cast<String>().toList(),
      );
  List<Legend> get legends => [
        for (final id in legs)
          if (Legends.byId[id] != null) Legends.byId[id]!
      ];
  String get legLine {
    final l = legends;
    if (l.isEmpty) return '';
    return '${l.map((x) => x.champion).join(' y ')} · ${l.first.domTxt}';
  }

  String get displayName {
    final l = legends;
    return l.isEmpty ? name : '$name (${l.map((x) => x.champion).join(' y ')})';
  }
}
