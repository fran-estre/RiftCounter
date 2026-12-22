import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/colors.dart';
import '../entities/game.dart';
import '../entities/player.dart';
import '../starter/starter_screen.dart';
import '../victory/victory_entities.dart';
import '../victory/victory_screen.dart';
import '../widgets/game_menu.dart';
import '../widgets/player_panel.dart';
import 'setup_dialog.dart';

/// Pasos de deshacer que se guardan, en memoria y en disco.
const kMaxUndo = 60;

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Game? g;
  final List<String> undo = [];
  List<GlobalKey> keys = [];
  SharedPreferences? prefs;
  bool celebrating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    prefs = await SharedPreferences.getInstance();
    final raw = prefs!.getString('rb');
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        g = Game.fromJson(Map<String, dynamic>.from(m['g'] as Map));
        undo
          ..clear()
          ..addAll((m['u'] as List).cast<String>());
      } catch (_) {
        g = null;
      }
    }
    if (!mounted) return;
    setState(() {});
    if (g == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _newGame());
    }
  }

  void _save() {
    prefs?.setString('rb', jsonEncode({'g': g!.toJson(), 'u': undo}));
  }

  void _push() {
    undo.add(jsonEncode(g!.toJson()));
    if (undo.length > kMaxUndo) undo.removeAt(0);
  }

  void _log(String m) => g!.log.insert(0, 'R${g!.round}  $m');

  void _commit() {
    setState(() {});
    _save();
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(m),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 2600),
      ));
  }

  // ── Acciones ──
  void _score(int i, int k, bool hold) {
    final game = g!;
    final p = game.players[i];
    _push();
    if (!hold && p.score == game.target - 1) {
      var others = true;
      for (var j = 0; j < game.bf; j++) {
        if (j != k && !game.scored[j]) others = false;
      }
      game.scored[k] = true;
      if (!others) {
        _log('${p.name} conquista el campo ${k + 1} en el punto final: roba 1 carta');
        HapticFeedback.mediumImpact();
        _toast('Regla del punto final: no puntuaste todos los campos este turno. '
            'Roba 1 carta en vez del punto.');
        _commit();
        return;
      }
    }
    game.scored[k] = true;
    p.score++;
    HapticFeedback.selectionClick();
    _log('${p.name} ${hold ? 'mantiene' : 'conquista'} el campo ${k + 1} → ${p.score}');
    _commit();
    _checkWin();
  }

  void _adj(int i, int d) {
    final p = g!.players[i];
    if (g!.over || p.score + d < 0) return;
    _push();
    p.score += d;
    HapticFeedback.selectionClick();
    _log('${p.name} ${d > 0 ? '+1 por efecto' : '−1 corrección'} → ${p.score}');
    _commit();
    if (d > 0) _checkWin();
  }

  void _checkWin() {
    final game = g!;
    final max = game.players.map((p) => p.score).reduce(math.max);
    final lead = [
      for (var i = 0; i < game.players.length; i++)
        if (game.players[i].score == max) i
    ];
    if (max >= game.target && lead.length == 1) {
      game.over = true;
      _log('${game.players[lead.first].name} gana con $max puntos');
      _commit();
      _celebrate(lead.first);
    } else if (max >= game.target) {
      _toast('Empate en $max: hay que ir estrictamente por delante para ganar');
    }
  }

  void _endTurn() {
    final game = g!;
    if (game.over) return;
    _push();
    _log('Fin del turno de ${game.players[game.active].name}');
    game.active = (game.active + 1) % game.players.length;
    if (game.active == game.first) game.round++;
    game.scored = List<bool>.filled(game.bf, false);
    _commit();
  }

  void _undo() {
    if (undo.isEmpty) return;
    g = Game.fromJson(jsonDecode(undo.removeLast()) as Map<String, dynamic>);
    _commit();
    _toast('Deshecho');
  }

  void _rematch() {
    g = g!.rematch();
    undo.clear();
    _log('Revancha · meta ${g!.target}');
    _commit();
    _decideStarter();
  }

  /// Sortea quién empieza. Si se omite, empieza el primer jugador.
  Future<void> _decideStarter() async {
    final game = g!;
    final first = await Navigator.of(context)
        .push<int>(MaterialPageRoute(builder: (_) => StarterScreen(game: game)));
    if (first == null || !mounted) return;
    game.first = first;
    game.active = first;
    _log('Empieza ${game.players[first].name}');
    _commit();
  }

  Future<void> _newGame() async {
    final res = await showDialog<Game>(
      context: context,
      barrierDismissible: g != null,
      builder: (_) => SetupDialog(previous: g),
    );
    if (res != null) {
      g = res;
      undo.clear();
      _log('Empieza la partida · meta ${res.target}');
      for (final p in res.players) {
        if (p.legLine.isNotEmpty) _log('${p.name} juega ${p.legLine}');
      }
      _commit();
      if (mounted) _decideStarter();
    } else if (g == null) {
      g = Game(
        mode: '1v1', target: 8, bf: 2, flip: true, team: false,
        players: [Player('Jugador 1', kPalette[0]), Player('Jugador 2', kPalette[1])],
      );
      _commit();
    }
  }

  // ── Victoria ──
  Future<void> _celebrate(int w, {bool preview = false}) async {
    if (celebrating) return;
    celebrating = true;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      celebrating = false;
      return;
    }
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final shots = <int, Shot>{};
    for (var i = 0; i < keys.length; i++) {
      final ro = keys[i].currentContext?.findRenderObject();
      if (ro is RenderRepaintBoundary && ro.hasSize) {
        final img = await ro.toImage(pixelRatio: dpr);
        final tl = ro.localToGlobal(Offset.zero);
        final flipped = g!.flip && g!.players.length == 2 && i == 0;
        shots[i] = Shot(img, tl & ro.size, flipped);
      }
    }
    if (!mounted || !shots.containsKey(w) || shots.length < 2) {
      celebrating = false;
      return;
    }
    final losers = [
      for (var i = 0; i < g!.players.length; i++)
        if (i != w) g!.players[i].name
    ];
    final res = await Navigator.of(context).push<String>(PageRouteBuilder(
      opaque: false,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, _, _) => VictoryScreen(
        winner: w,
        shots: shots,
        name: g!.players[w].displayName,
        losers: losers,
      ),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ));
    celebrating = false;
    if (preview) return;
    if (res == 'rematch') _rematch();
    if (res == 'undo') _undo();
  }

  // ── Interfaz ──
  @override
  Widget build(BuildContext context) {
    final game = g;
    if (game == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: kGold)));
    }
    if (keys.length != game.players.length) {
      keys = List.generate(game.players.length, (_) => GlobalKey());
    }
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 10, 4),
            child: Row(children: [
              Expanded(
                child: Text('Riftbound',
                    style: GoogleFonts.cinzel(
                        fontSize: 18, fontWeight: FontWeight.w800, color: kGold)),
              ),
              _chip('Ronda ${game.round}'),
              const SizedBox(width: 6),
              _chip('Meta ${game.target}'),
            ]),
          ),
          Expanded(child: _board(game)),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(children: [
              _footBtn('Deshacer', undo.isEmpty ? null : _undo),
              _footBtn('Fin de turno', game.over ? null : _endTurn, gold: true, flex: 2),
              _footBtn('Menú', _menu),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _chip(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: kBg2, borderRadius: BorderRadius.circular(99)),
        child: Text(t, style: const TextStyle(fontSize: 13, color: kMute)),
      );

  Widget _footBtn(String t, VoidCallback? f, {bool gold = false, int flex = 1}) => Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: SizedBox(
            height: 48,
            child: TextButton(
              onPressed: f,
              style: TextButton.styleFrom(
                backgroundColor: gold ? kGold : kBg2,
                foregroundColor: gold ? kGoldDark : kInk,
                disabledBackgroundColor: kBg2.withValues(alpha: .5),
                disabledForegroundColor: Colors.white30,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      );

  Widget _board(Game game) {
    final n = game.players.length;
    return LayoutBuilder(builder: (ctx, c) {
      if (n > 2 && c.maxWidth > 700) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(children: [
            Expanded(child: Row(children: [
              Expanded(child: _panel(0, game)),
              Expanded(child: _panel(1, game)),
            ])),
            Expanded(child: Row(children: [
              Expanded(child: _panel(2, game)),
              Expanded(child: n > 3 ? _panel(3, game) : const SizedBox()),
            ])),
          ]),
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(children: [for (var i = 0; i < n; i++) Expanded(child: _panel(i, game))]),
      );
    });
  }

  Widget _panel(int i, Game game) => RepaintBoundary(
        key: keys[i],
        child: PlayerPanel(
          index: i,
          game: game,
          onAdjust: (d) => _adj(i, d),
          onScore: (k, hold) => _score(i, k, hold),
        ),
      );

  void _menu() {
    final game = g!;
    showGameMenu(
      context,
      game,
      onNewGame: _newGame,
      onRematch: _rematch,
      // Solo antes de la primera jugada, para no alterar una partida en curso.
      onDecideStarter: undo.isEmpty ? _decideStarter : null,
      onFlip: () {
        game.flip = !game.flip;
        _commit();
      },
      onSwitchActive: () {
        _push();
        game.active = (game.active + 1) % game.players.length;
        game.scored = List<bool>.filled(game.bf, false);
        _commit();
      },
      onPreviewVictory: () {
        final max = game.players.map((p) => p.score).reduce(math.max);
        _celebrate(game.players.indexWhere((p) => p.score == max), preview: true);
      },
    );
  }
}
