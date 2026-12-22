import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

typedef V3 = (double, double, double);

V3 _add(V3 a, V3 b) => (a.$1 + b.$1, a.$2 + b.$2, a.$3 + b.$3);
V3 _mul(V3 a, double k) => (a.$1 * k, a.$2 * k, a.$3 * k);
V3 _sub(V3 a, V3 b) => _add(a, _mul(b, -1));
double _dot(V3 a, V3 b) => a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;
V3 _cross(V3 a, V3 b) =>
    (a.$2 * b.$3 - a.$3 * b.$2, a.$3 * b.$1 - a.$1 * b.$3, a.$1 * b.$2 - a.$2 * b.$1);
V3 _unit(V3 a) => _mul(a, 1 / math.sqrt(_dot(a, a)));

/// Gira [p] alrededor de [axis] (unitario) el ángulo [a].
V3 _rotate(V3 p, V3 axis, double a) => _add(
      _add(_mul(p, math.cos(a)), _mul(_cross(axis, p), math.sin(a))),
      _mul(axis, _dot(axis, p) * (1 - math.cos(a))),
    );

/// Cara del dado: sus vértices, su centro y los ejes sobre los que se
/// escribe el número.
class D20Face {
  final int number;
  final List<V3> pts;
  final V3 center, normal, up, right;
  const D20Face(this.number, this.pts, this.center, this.normal, this.up, this.right);
}

/// Las 20 caras de un icosaedro de radio 1. Las opuestas suman 21.
final List<D20Face> kD20 = _buildD20();

List<D20Face> _buildD20() {
  final phi = (1 + math.sqrt(5)) / 2;
  final vs = <V3>[
    for (final a in [-1.0, 1.0])
      for (final b in [-phi, phi]) ...[(0, a, b), (a, b, 0), (b, 0, a)],
  ];
  bool edge(V3 a, V3 b) => (_dot(_sub(a, b), _sub(a, b)) - 4).abs() < .01;
  final tris = <List<V3>>[
    for (var i = 0; i < 12; i++)
      for (var j = i + 1; j < 12; j++)
        for (var k = j + 1; k < 12; k++)
          if (edge(vs[i], vs[j]) && edge(vs[j], vs[k]) && edge(vs[i], vs[k]))
            [_unit(vs[i]), _unit(vs[j]), _unit(vs[k])],
  ];
  V3 mid(List<V3> t) => _mul(_add(_add(t[0], t[1]), t[2]), 1 / 3);
  final numbers = List<int>.filled(tris.length, 0);
  var next = 1;
  for (var i = 0; i < tris.length; i++) {
    if (numbers[i] != 0) continue;
    final opposite = tris.indexWhere((t) => _dot(_unit(mid(t)), _unit(mid(tris[i]))) < -.99);
    // Se alternan altos y bajos para repartirlos por el dado.
    final n = next.isOdd ? next : 21 - next;
    numbers[i] = n;
    numbers[opposite] = 21 - n;
    next++;
  }
  D20Face face(int i) {
    final c = mid(tris[i]);
    final n = _unit(c);
    final up = _unit(_sub(tris[i][0], c));
    return D20Face(numbers[i], tris[i], c, n, up, _cross(up, n));
  }

  return [for (var i = 0; i < tris.length; i++) face(i)];
}

/// Dibuja el dado con la cara [number] al frente cuando [spin] es 0.
class D20Painter extends CustomPainter {
  final Color color;
  final int number;
  final V3 axis;
  final double spin, opacity;
  const D20Painter({
    required this.color,
    required this.number,
    this.axis = (0, 1, 0),
    this.spin = 0,
    this.opacity = 1,
  });

  static final Map<int, TextPainter> _labels = {};
  static TextPainter _label(int n) => _labels[n] ??= TextPainter(
        // El punto distingue el 6 del 9, como en los dados reales.
        text: TextSpan(
          text: n == 6 || n == 9 ? '$n.' : '$n',
          style: GoogleFonts.cinzel(
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              shadows: const [Shadow(color: Colors.black54, blurRadius: 5)]),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 * .96;
    final front = kD20.firstWhere((f) => f.number == number);
    // A coordenadas de pantalla: x a la derecha, y hacia abajo, z hacia quien mira.
    V3 view(V3 p) =>
        _rotate((_dot(p, front.right), -_dot(p, front.up), _dot(p, front.normal)), axis, spin);
    Offset flat(V3 p) => Offset(p.$1 * r, p.$2 * r);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.drawCircle(
      Offset(0, r * .12),
      r * .86,
      Paint()
        ..color = Colors.black.withValues(alpha: .45 * opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .12),
    );
    final light = _unit((-.45, -.7, .8));
    for (final f in kD20) {
      final n = view(f.normal);
      if (n.$3 <= .02) continue; // cara oculta
      final shade = math.max(0.0, _dot(n, light));
      final base = Color.lerp(
          Color.lerp(Colors.black, color, .42 + .5 * shade)!, Colors.white, .12 * shade * shade)!;
      final path = Path()..addPolygon([for (final p in f.pts) flat(view(p))], true);
      canvas.drawPath(path, Paint()..color = base.withValues(alpha: opacity));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = math.max(1, r * .018)
          ..color = Colors.white.withValues(alpha: .45 * opacity),
      );
      // El número se deforma con la cara, como si estuviera grabado en ella.
      final o = flat(view(f.center)), ex = view(f.right), ey = view(_mul(f.up, -1));
      final t = _label(f.number);
      final k = r * .0092;
      canvas.save();
      canvas.transform((Matrix4.identity()
            ..setEntry(0, 0, ex.$1 * k)
            ..setEntry(1, 0, ex.$2 * k)
            ..setEntry(0, 1, ey.$1 * k)
            ..setEntry(1, 1, ey.$2 * k)
            ..setEntry(0, 3, o.dx)
            ..setEntry(1, 3, o.dy))
          .storage);
      t.paint(canvas, Offset(-t.width / 2, -t.height / 2));
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant D20Painter old) =>
      old.spin != spin ||
      old.number != number ||
      old.axis != axis ||
      old.color != color ||
      old.opacity != opacity;
}

/// Dado de 20 caras que se lanza al tocarlo.
class D20Die extends StatefulWidget {
  final Color color;
  final double size;
  final bool enabled, dim;
  final math.Random random;
  final VoidCallback onStart;
  final ValueChanged<int> onRolled;
  const D20Die({
    super.key,
    required this.color,
    required this.size,
    required this.enabled,
    required this.random,
    required this.onStart,
    required this.onRolled,
    this.dim = false,
  });
  @override
  State<D20Die> createState() => _D20DieState();
}

class _D20DieState extends State<D20Die> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1900), value: 1);
  int number = 20;
  V3 axis = (0, 1, 0);
  double turns = 0;
  bool rolling = false;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _roll() async {
    if (rolling || !widget.enabled) return;
    final rnd = widget.random;
    setState(() {
      rolling = true;
      number = rnd.nextInt(20) + 1;
      final a = rnd.nextDouble() * math.pi * 2;
      axis = _unit((math.cos(a), math.sin(a), .35));
      turns = math.pi * (7 + rnd.nextDouble() * 3);
    });
    widget.onStart();
    HapticFeedback.selectionClick();
    if (!MediaQuery.of(context).disableAnimations) await c.forward(from: 0);
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() => rolling = false);
    widget.onRolled(number);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: widget.enabled,
        label: 'Dado de 20 caras',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _roll,
          child: AnimatedBuilder(
            animation: c,
            builder: (_, _) {
              final left = 1 - Curves.easeOutCubic.transform(c.value);
              final jump = math.sin(c.value * math.pi) * .05;
              return Transform.translate(
                offset: Offset(0, -widget.size * jump),
                child: CustomPaint(
                  size: Size.square(widget.size),
                  painter: D20Painter(
                    color: widget.color,
                    number: number,
                    axis: axis,
                    spin: turns * left,
                    opacity: widget.dim ? .35 : 1,
                  ),
                ),
              );
            },
          ),
        ),
      );
}
