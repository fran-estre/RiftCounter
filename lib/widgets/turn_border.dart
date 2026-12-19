import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../core/colors.dart';
import 'card_frame.dart';

/// Borde del banner del nombre: una luz dorada recorre todo el contorno
/// mientras [active] es true, para indicar de quién es el turno.
class TurnBorder extends StatefulWidget {
  final bool active;
  final Widget child;
  const TurnBorder({super.key, required this.active, required this.child});
  @override
  State<TurnBorder> createState() => _TurnBorderState();
}

class _TurnBorderState extends State<TurnBorder> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2800));
  bool still = false;

  void _sync() {
    if (widget.active && !still) {
      if (!c.isAnimating) c.repeat();
    } else {
      c.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Con las animaciones desactivadas en el sistema, el borde brilla fijo.
    still = MediaQuery.of(context).disableAnimations;
    _sync();
  }

  @override
  void didUpdateWidget(covariant TurnBorder old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        widget.child,
        if (widget.active)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: TurnBorderPainter(c, still)),
              ),
            ),
          ),
      ]);
}

class TurnBorderPainter extends CustomPainter {
  final Animation<double> anim;
  final bool still;
  TurnBorderPainter(this.anim, this.still) : super(repaint: anim);

  static const _light = Color(0xFFFFE9A8);
  static const _tail = .5; // parte del contorno que ocupa el destello
  static const _peak = .15; // punto más brillante, medido desde el frente
  static const _steps = 32; // suavidad del difuminado

  Paint _stroke(Color color, double width, [double blur = 0]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color
    ..maskFilter = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null;

  @override
  void paint(Canvas canvas, Size size) {
    final path = bannerPath(size);
    if (still) {
      canvas.drawPath(path, _stroke(kGold, 5, 5));
      canvas.drawPath(path, _stroke(_light, 2.5));
      return;
    }
    canvas.drawPath(path, _stroke(kGold.withValues(alpha: .45), 1.5));

    final m = path.computeMetrics().first;
    // Tramo entre dos distancias; si cruza el inicio del contorno, continúa.
    Path part(double from, double to) {
      final a = from % m.length;
      final b = a + (to - from);
      final p = m.extractPath(a, math.min(b, m.length));
      if (b > m.length) p.addPath(m.extractPath(0, b - m.length), Offset.zero);
      return p;
    }

    // Un solo destello: trazos del mismo color, cada uno contenido en el
    // anterior, que suman luz hacia el punto más brillante. Así se difumina
    // de forma continua en los dos extremos, sin cortes.
    final head = anim.value * m.length;
    final len = m.length * _tail;
    final light = [
      for (var i = 0; i < _steps; i++)
        part(
          head - len * (1 - (1 - _peak) * math.sqrt(i / _steps)),
          head - len * _peak * i / _steps,
        ),
    ];
    final area = path.getBounds().inflate(24);
    void draw(double width, Paint layer) {
      final paint = _stroke(_light.withValues(alpha: 1 / _steps), width)..blendMode = BlendMode.plus;
      canvas.saveLayer(area, layer);
      for (final p in light) {
        canvas.drawPath(p, paint);
      }
      canvas.restore();
    }

    draw(8, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4, tileMode: TileMode.decal));
    draw(2.5, Paint());
  }

  @override
  bool shouldRepaint(covariant TurnBorderPainter old) => old.anim != anim || old.still != still;
}
