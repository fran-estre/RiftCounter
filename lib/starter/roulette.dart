import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/colors.dart';

/// Ruleta con un sector por jugador y una flecha que gira en el centro.
class Roulette extends StatefulWidget {
  final List<String> names;
  final List<Color> colors;
  final math.Random random;
  final ValueChanged<int> onWinner;
  const Roulette({
    super.key,
    required this.names,
    required this.colors,
    required this.random,
    required this.onWinner,
  });
  @override
  State<Roulette> createState() => _RouletteState();
}

class _RouletteState extends State<Roulette> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  static const from = -math.pi / 2;
  double to = from;
  bool spinning = false;
  int? winner;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _spin() async {
    if (spinning || winner != null) return;
    final n = widget.names.length;
    final w = widget.random.nextInt(n);
    final slice = math.pi * 2 / n;
    // La flecha se detiene lejos de los bordes para que no haya dudas.
    final end = -math.pi + slice * (w + .12 + .76 * widget.random.nextDouble());
    setState(() {
      spinning = true;
      to = from + (end - from) % (math.pi * 2) + math.pi * 2 * 6;
    });
    HapticFeedback.selectionClick();
    if (MediaQuery.of(context).disableAnimations) {
      c.value = 1;
    } else {
      await c.forward(from: 0);
    }
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      spinning = false;
      winner = w;
    });
    widget.onWinner(w);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(
            winner != null
                ? 'La flecha señala a ${widget.names[winner!]}'
                : (spinning ? 'Girando…' : 'Toca la ruleta para girar la flecha'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: kMute)),
        const SizedBox(height: 12),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: Semantics(
                button: true,
                label: 'Girar la ruleta',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _spin,
                  child: AnimatedBuilder(
                    animation: c,
                    builder: (_, _) => CustomPaint(
                      painter: RoulettePainter(
                        names: widget.names,
                        colors: widget.colors,
                        angle: from + (to - from) * Curves.easeOutQuart.transform(c.value),
                        winner: winner,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]);
}

class RoulettePainter extends CustomPainter {
  final List<String> names;
  final List<Color> colors;
  final double angle;
  final int? winner;
  const RoulettePainter({
    required this.names,
    required this.colors,
    this.angle = -math.pi / 4,
    this.winner,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 * .96;
    final line = math.max(1.5, r * .018);
    final slice = math.pi * 2 / colors.length;
    final wheel = Rect.fromCircle(center: center, radius: r);

    // El primer jugador queda arriba, como en el tablero.
    for (var i = 0; i < colors.length; i++) {
      final lit = winner == null || winner == i;
      canvas.drawArc(
        wheel,
        -math.pi + slice * i,
        slice,
        true,
        Paint()
          ..shader = RadialGradient(colors: [
            Color.lerp(kBg2, colors[i], lit ? .45 : .12)!,
            Color.lerp(kBg2, colors[i], lit ? .95 : .28)!,
          ]).createShader(wheel),
      );
    }
    for (var i = 0; i < colors.length; i++) {
      canvas.drawLine(
          center,
          center + Offset.fromDirection(-math.pi + slice * i, r),
          Paint()
            ..color = kGold
            ..strokeWidth = line);
    }
    canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line * 2
          ..color = kGold);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final arrow = Path()
      ..moveTo(r * .5, 0)
      ..lineTo(r * .3, -r * .13)
      ..lineTo(r * .32, -r * .045)
      ..lineTo(-r * .2, -r * .045)
      ..lineTo(-r * .28, -r * .1)
      ..lineTo(-r * .28, r * .1)
      ..lineTo(-r * .2, r * .045)
      ..lineTo(r * .32, r * .045)
      ..lineTo(r * .3, r * .13)
      ..close();
    canvas.drawPath(
        arrow,
        Paint()
          ..color = Colors.black54
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .03));
    canvas.drawPath(arrow, Paint()..color = kInk);
    canvas.drawPath(
        arrow,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = line
          ..color = kGoldDark);
    canvas.restore();
    canvas.drawCircle(center, r * .085, Paint()..color = kGold);

    for (var i = 0; i < names.length; i++) {
      final t = TextPainter(
        text: TextSpan(
          text: names[i],
          style: TextStyle(
              fontSize: r * .105,
              fontWeight: FontWeight.w800,
              color: winner == null || winner == i ? Colors.white : Colors.white38,
              shadows: const [Shadow(color: Colors.black87, blurRadius: 4)]),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: r * .72);
      final at = center + Offset.fromDirection(-math.pi + slice * (i + .5), r * .7);
      t.paint(canvas, at - Offset(t.width / 2, t.height / 2));
      t.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant RoulettePainter old) =>
      old.angle != angle || old.winner != winner || old.names != names || old.colors != colors;
}
