class ModeInfo {
  final String label;
  final int players, target, bf;
  final bool team;
  const ModeInfo(this.label, this.players, this.target, this.bf, this.team);
}

const kModes = <String, ModeInfo>{
  '1v1': ModeInfo('1 vs 1 · 8 puntos', 2, 8, 2, false),
  '2v2': ModeInfo('2 vs 2 por equipos · 11 puntos', 2, 11, 3, true),
  'ffa3': ModeInfo('Todos contra todos · 3 jugadores', 3, 8, 3, false),
  'ffa4': ModeInfo('Todos contra todos · 4 jugadores', 4, 8, 3, false),
};
