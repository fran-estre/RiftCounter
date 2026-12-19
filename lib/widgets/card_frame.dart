import 'package:material_ui/material_ui.dart';

import '../core/colors.dart';

Path chamfer(Rect r, double k) => Path()
  ..moveTo(r.left + k, r.top)
  ..lineTo(r.right - k, r.top)
  ..lineTo(r.right, r.top + k)
  ..lineTo(r.right, r.bottom - k)
  ..lineTo(r.right - k, r.bottom)
  ..lineTo(r.left + k, r.bottom)
  ..lineTo(r.left, r.bottom - k)
  ..lineTo(r.left, r.top + k)
  ..close();

/// Borde negro exterior, filete dorado con esquinas biseladas,
/// fondo con el color del jugador y un segundo filete fino por dentro.
class CardFramePainter extends CustomPainter {
  final Color color, color2;
  final bool on;
  const CardFramePainter(this.color, this.color2, this.on);

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRRect(RRect.fromRectAndRadius(all, const Radius.circular(18)),
        Paint()..color = const Color(0xFF0B0A14));

    final gold = all.deflate(6);
    final goldColors = on
        ? const [Color(0xFFF8DC8E), Color(0xFFB8862C), Color(0xFFF2C862), Color(0xFF8A611C), Color(0xFFD9A94A)]
        : const [Color(0xFF9C8A62), Color(0xFF6B5532), Color(0xFF94784A), Color(0xFF514026), Color(0xFF85704A)];
    canvas.drawPath(
      chamfer(gold, 16),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: goldColors,
          stops: const [0, .35, .55, .8, 1],
        ).createShader(gold),
    );

    const base = Color(0xFF16132E);
    final inner = gold.deflate(2.5);
    final innerPath = chamfer(inner, 15);
    canvas.drawPath(innerPath, Paint()..color = base);
    canvas.save();
    canvas.clipPath(innerPath);
    // un dominio en la esquina superior izquierda, el otro en la inferior derecha
    canvas.drawRect(
      inner,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.topLeft,
          radius: 1.1,
          colors: [Color.lerp(base, color, .5)!, base.withValues(alpha: 0)],
        ).createShader(inner),
    );
    canvas.drawRect(
      inner,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.bottomRight,
          radius: 1.1,
          colors: [Color.lerp(base, color2, .42)!, base.withValues(alpha: 0)],
        ).createShader(inner),
    );
    canvas.restore();

    canvas.drawPath(
      chamfer(all.deflate(14), 12),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = kGold.withValues(alpha: .35),
    );
  }

  @override
  bool shouldRepaint(covariant CardFramePainter old) => old.color != color || old.color2 != color2 || old.on != on;
}

/// Contorno de la banda del nombre, con el extremo derecho en diagonal.
Path bannerPath(Size s) => Path()
  ..moveTo(24, 0)
  ..lineTo(s.width, 0)
  ..lineTo(s.width - 10, s.height)
  ..lineTo(24, s.height)
  ..close();

/// Recorta la banda del nombre con la forma de [bannerPath].
class BannerClipper extends CustomClipper<Path> {
  const BannerClipper();
  @override
  Path getClip(Size s) => bannerPath(s);
  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}
