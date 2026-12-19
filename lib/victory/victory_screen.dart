import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/colors.dart';
import 'victory_entities.dart';
import 'victory_painter.dart';

class VictoryScreen extends StatefulWidget {
  final int winner;
  final Map<int, Shot> shots;
  final String name;
  final List<String> losers;
  const VictoryScreen({
    super.key,
    required this.winner,
    required this.shots,
    required this.name,
    required this.losers,
  });
  @override
  State<VictoryScreen> createState() => _VictoryScreenState();
}

class _VictoryScreenState extends State<VictoryScreen> with SingleTickerProviderStateMixin {
  // Línea de tiempo (0‒1 sobre 3,6 s)
  static const total = 3600.0; // ms
  static const tCharge = .10; // se carga y brilla
  static const tImpact = .28; // choca
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));
  final rnd = math.Random();
  late final Shot win = widget.shots[widget.winner]!;
  late final List<MapEntry<int, Shot>> losers =
      widget.shots.entries.where((e) => e.key != widget.winner).toList();
  late final Rect target;
  late final Offset dashEnd, dashDir;
  final Map<int, List<Shard>> shards = {};
  final List<Spark> sparks = [];
  bool hit = false, started = false;

  @override
  void initState() {
    super.initState();
    // El perdedor más cercano recibe el golpe; todos los perdedores estallan.
    losers.sort((a, b) => (a.value.rect.center - win.rect.center)
        .distance
        .compareTo((b.value.rect.center - win.rect.center).distance));
    target = losers.first.value.rect;
    final d = target.center - win.rect.center;
    dashDir = d.distance == 0 ? const Offset(0, -1) : d / d.distance;
    dashEnd = Offset.lerp(win.rect.center, target.center, .78)!;
    for (final l in losers) {
      final r = l.value.rect;
      final impactLocal = (l.key == losers.first.key)
          ? Offset.lerp(r.center, win.rect.center, .25)! - r.topLeft
          : r.center - r.topLeft;
      shards[l.key] = _makeShards(r.size, impactLocal);
    }
    for (var i = 0; i < 46; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final s = 250 + rnd.nextDouble() * 900;
      sparks.add(Spark(Offset(math.cos(a), math.sin(a)) * s, 2 + rnd.nextDouble() * 3,
          .5 + rnd.nextDouble() * .7));
    }
    c.addListener(() {
      if (!hit && c.value >= tImpact) {
        hit = true;
        HapticFeedback.heavyImpact();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (started) return;
    started = true;
    if (MediaQuery.of(context).disableAnimations) {
      c.value = 1;
    } else {
      c.forward();
    }
  }

  List<Shard> _makeShards(Size s, Offset impact) {
    const cols = 5, rows = 6;
    final pts = List.generate(rows + 1, (y) {
      return List.generate(cols + 1, (x) {
        var px = s.width * x / cols, py = s.height * y / rows;
        if (x > 0 && x < cols) px += (rnd.nextDouble() - .5) * s.width / cols * .7;
        if (y > 0 && y < rows) py += (rnd.nextDouble() - .5) * s.height / rows * .7;
        return Offset(px, py);
      });
    });
    final out = <Shard>[];
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final a = pts[y][x], b = pts[y][x + 1], cc = pts[y + 1][x + 1], d = pts[y + 1][x];
        final tris = (x + y).isEven
            ? [[a, b, cc], [a, cc, d]]
            : [[a, b, d], [b, cc, d]];
        for (final t in tris) {
          final cen = (t[0] + t[1] + t[2]) / 3;
          final away = cen - impact;
          final dist = away.distance;
          final u = dist == 0 ? const Offset(0, -1) : away / dist;
          final speed = 320 + rnd.nextDouble() * 620 + math.max(0.0, 420 - dist) * 1.3;
          final vel = u * speed + dashDir * 380 + Offset(0, -220 * rnd.nextDouble());
          out.add(Shard(Path()..addPolygon(t, true), cen, vel, (rnd.nextDouble() - .5) * 14));
        }
      }
    }
    return out;
  }

  @override
  void dispose() {
    c.dispose();
    // Aquí y no al cerrar la ruta: durante el desvanecido aún se dibujan.
    for (final s in widget.shots.values) {
      s.img.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (c.isAnimating) c.value = 1;
        },
        child: AnimatedBuilder(
          animation: c,
          builder: (context, _) {
            final t = c.value;
            final b = Curves.easeOutCubic.transform(((t - .42) / .2).clamp(0.0, 1.0));
            final acts = ((t - .78) / .12).clamp(0.0, 1.0);
            return Stack(children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: VictoryPainter(
                    t: t,
                    win: win,
                    losers: losers,
                    shards: shards,
                    sparks: sparks,
                    target: target,
                    dashEnd: dashEnd,
                    tCharge: tCharge,
                    tImpact: tImpact,
                    totalMs: total,
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: size.height * .08,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: b,
                    child: Transform.scale(
                      scale: 1.7 - .7 * b,
                      child: _banner(),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16 + MediaQuery.of(context).padding.bottom,
                child: IgnorePointer(
                  ignoring: acts < 1,
                  child: Opacity(
                    opacity: acts,
                    child: Row(children: [
                      _act('Ver tablero', () => Navigator.pop(context)),
                      _act('Deshacer', () => Navigator.pop(context, 'undo')),
                      _act('Revancha', () => Navigator.pop(context, 'rematch'), gold: true),
                    ]),
                  ),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _ornament() => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 120,
          height: 2,
          decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Colors.transparent, kGold])),
        ),
        const SizedBox(width: 10),
        Transform.rotate(
            angle: math.pi / 4, child: Container(width: 11, height: 11, color: kGold)),
        const SizedBox(width: 10),
        Container(
          width: 120,
          height: 2,
          decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [kGold, Colors.transparent])),
        ),
      ]);

  Widget _banner() => Column(mainAxisSize: MainAxisSize.min, children: [
        _ornament(),
        const SizedBox(height: 6),
        FittedBox(
          child: ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF3C8), kGold, Color(0xFFA8741C)],
              stops: [0, .55, 1],
            ).createShader(r),
            child: Text('VICTORIA',
                style: GoogleFonts.cinzel(
                  fontSize: 72,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 5,
                  shadows: [Shadow(color: kGold.withValues(alpha: .6), blurRadius: 24)],
                )),
          ),
        ),
        const SizedBox(height: 6),
        _ornament(),
        const SizedBox(height: 10),
        Text('¡${widget.name}, eres el Campeón de la Grieta!',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kInk)),
        const SizedBox(height: 8),
        Text('${widget.losers.join(' · ')} · DERROTA',
            textAlign: TextAlign.center,
            style: GoogleFonts.cinzel(
                fontSize: 14, fontWeight: FontWeight.w700, color: kRed, letterSpacing: 1.5)),
      ]);

  Widget _act(String t, VoidCallback f, {bool gold = false}) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SizedBox(
            height: 50,
            child: TextButton(
              onPressed: f,
              style: TextButton.styleFrom(
                backgroundColor: gold ? kGold : kBg2,
                foregroundColor: gold ? kGoldDark : kInk,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: FittedBox(
                  child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800))),
            ),
          ),
        ),
      );
}
