import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../core/colors.dart';
import 'victory_entities.dart';

class VictoryPainter extends CustomPainter {
  final double t, tCharge, tImpact, totalMs;
  final Shot win;
  final List<MapEntry<int, Shot>> losers;
  final Map<int, List<Shard>> shards;
  final List<Spark> sparks;
  final Rect target;
  final Offset dashEnd;

  VictoryPainter({
    required this.t,
    required this.win,
    required this.losers,
    required this.shards,
    required this.sparks,
    required this.target,
    required this.dashEnd,
    required this.tCharge,
    required this.tImpact,
    required this.totalMs,
  });

  double _l(double a, double b, double p) => a + (b - a) * p;

  void _img(Canvas canvas, ui.Image img, Rect dst, [double op = 1]) {
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      dst,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(255, 255, 255, op.clamp(0.0, 1.0)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    // Fondo
    canvas.drawRect(full, Paint()..color = kBg.withValues(alpha: (t / .06).clamp(0.0, 1.0)));

    final after = t - tImpact; // fracción tras el choque
    final sec = after * totalMs / 1000 * .7; // segundos tras el choque (algo más lento para que se vean los fragmentos)

    // Temblor de pantalla
    var shake = Offset.zero;
    if (after > 0 && after < .12) {
      final k = (1 - after / .12) * 16;
      shake = Offset(math.sin(t * 913) * k, math.cos(t * 701) * k);
    }
    canvas.save();
    canvas.translate(shake.dx, shake.dy);

    // Resplandor dorado de fondo tras el choque
    if (after > 0) {
      final gl = (after / .25).clamp(0.0, 1.0);
      canvas.drawRect(
        full,
        Paint()
          ..shader = RadialGradient(
            colors: [kGold.withValues(alpha: .28 * gl), kGold.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(
              center: Offset(size.width / 2, size.height * .62),
              radius: size.longestSide * .6)),
      );
    }

    // Perdedores: tiemblan y luego estallan en fragmentos
    for (final l in losers) {
      final s = l.value;
      if (after <= 0) {
        var tr = Offset.zero;
        if (t > tCharge) {
          final k = (t - tCharge) / (tImpact - tCharge) * 5;
          tr = Offset(math.sin(t * 1200) * k, math.cos(t * 1500) * k * .6);
        }
        _img(canvas, s.img, s.rect.shift(tr));
      } else {
        for (final sh in shards[l.key]!) {
          final op = 1 - sec / 1.4;
          if (op <= 0) continue;
          final pos = sh.centroid + sh.vel * sec + Offset(0, .5 * 1500 * sec * sec);
          canvas.save();
          canvas.translate(s.rect.left + pos.dx, s.rect.top + pos.dy);
          canvas.rotate(sh.spin * sec);
          canvas.translate(-sh.centroid.dx, -sh.centroid.dy);
          canvas.save();
          canvas.clipPath(sh.path);
          _img(canvas, s.img, Offset.zero & s.rect.size, op);
          // destello en los fragmentos recién rotos
          if (sec < .25) {
            canvas.drawRect(Offset.zero & s.rect.size,
                Paint()..color = Colors.white.withValues(alpha: .55 * (1 - sec / .25)));
          }
          canvas.restore();
          canvas.drawPath(
              sh.path,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.4
                ..color = kGold.withValues(alpha: .8 * op));
          canvas.restore();
        }
      }
    }

    // Ganador: carga, embiste, rebota y sube al centro
    final finalScale = math.min(1.25,
        math.min(size.width * .86 / win.rect.width, size.height * .34 / win.rect.height));
    final finalRect = Rect.fromCenter(
        center: Offset(size.width / 2, size.height * .64),
        width: win.rect.width * finalScale,
        height: win.rect.height * finalScale);
    Rect wr;
    double angle = win.flipped ? math.pi : 0;
    double glow;
    final trail = <Rect>[];
    if (t < tCharge) {
      final p = Curves.easeOut.transform(t / tCharge);
      wr = Rect.fromCenter(
          center: win.rect.center,
          width: win.rect.width * (1 + .08 * p),
          height: win.rect.height * (1 + .08 * p));
      glow = p;
    } else if (t < tImpact) {
      Offset at(double q) =>
          Offset.lerp(win.rect.center, dashEnd, Curves.easeInCubic.transform(q.clamp(0.0, 1.0)))!;
      final q = (t - tCharge) / (tImpact - tCharge);
      final w = win.rect.width * 1.08, h = win.rect.height * 1.08;
      wr = Rect.fromCenter(center: at(q), width: w, height: h);
      for (var i = 1; i <= 3; i++) {
        trail.add(Rect.fromCenter(center: at(q - i * .07), width: w, height: h));
      }
      glow = 1;
    } else {
      final q = ((t - tImpact) / .32).clamp(0.0, 1.0);
      final p = Curves.easeOutBack.transform(q);
      final from = Rect.fromCenter(
          center: dashEnd, width: win.rect.width * 1.08, height: win.rect.height * 1.08);
      wr = Rect.fromLTRB(
        _l(from.left, finalRect.left, p),
        _l(from.top, finalRect.top, p),
        _l(from.right, finalRect.right, p),
        _l(from.bottom, finalRect.bottom, p),
      );
      if (win.flipped) angle = math.pi * (1 + Curves.easeInOut.transform(q));
      glow = 1;
    }

    void drawWinner(Rect r, double op) {
      canvas.save();
      canvas.translate(r.center.dx, r.center.dy);
      // la captura ya viene girada si el panel estaba girado; se endereza al final
      canvas.rotate(angle - (win.flipped ? math.pi : 0));
      final local = Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height);
      _img(canvas, win.img, local, op);
      canvas.restore();
    }

    for (var i = trail.length - 1; i >= 0; i--) {
      drawWinner(trail[i], .22 - i * .06);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(wr.inflate(6), const Radius.circular(24)),
      Paint()
        ..color = kGold.withValues(alpha: .55 * glow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );
    drawWinner(wr, 1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(wr.deflate(2), const Radius.circular(20)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = kGold.withValues(alpha: glow),
    );

    // Onda expansiva y chispas en el punto de impacto
    if (after > 0) {
      final impact = Offset.lerp(dashEnd, target.center, .5)!;
      if (after < .22) {
        final q = after / .22;
        canvas.drawCircle(
          impact,
          _l(30, size.longestSide * .75, Curves.easeOut.transform(q)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 14 * (1 - q) + 1
            ..color = kGold.withValues(alpha: 1 - q),
        );
      }
      for (final sp in sparks) {
        final op = 1 - sec / sp.life;
        if (op <= 0) continue;
        final p = impact + sp.vel * sec + Offset(0, 600 * sec * sec);
        canvas.drawCircle(
            p, sp.size * 2.2, Paint()..color = kGold.withValues(alpha: .35 * op)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
        canvas.drawCircle(p, sp.size, Paint()..color = const Color(0xFFFFF0C2).withValues(alpha: op));
      }
    }
    canvas.restore();

    // Destello blanco del impacto
    if (after > 0 && after < .07) {
      canvas.drawRect(full, Paint()..color = Colors.white.withValues(alpha: .5 * (1 - after / .07)));
    }
  }

  @override
  bool shouldRepaint(covariant VictoryPainter old) => old.t != t;
}
