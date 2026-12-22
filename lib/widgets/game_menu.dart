import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/colors.dart';
import '../entities/game.dart';

/// Abre el menú inferior con las opciones de la partida y el historial.
void showGameMenu(
  BuildContext context,
  Game game, {
  required VoidCallback onNewGame,
  required VoidCallback onRematch,
  VoidCallback? onDecideStarter,
  required VoidCallback onFlip,
  required VoidCallback onSwitchActive,
  required VoidCallback onPreviewVictory,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: kBg2,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) {
      Widget item(String t, VoidCallback f) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              height: 48,
              child: TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  f();
                },
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white10,
                  foregroundColor: kInk,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          );
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: .7,
        maxChildSize: .92,
        builder: (_, sc) => ListView(
          controller: sc,
          padding: const EdgeInsets.all(18),
          children: [
            Text('Menú',
                style: GoogleFonts.cinzel(
                    fontSize: 22, fontWeight: FontWeight.w800, color: kGold)),
            const SizedBox(height: 12),
            item('Nueva partida', onNewGame),
            item('Revancha (mismos jugadores)', onRematch),
            if (onDecideStarter != null) item('Sortear quién empieza', onDecideStarter),
            item('Girar panel de arriba', onFlip),
            item('Cambiar quién juega ahora', onSwitchActive),
            item('Probar animación de victoria', onPreviewVictory),
            const SizedBox(height: 10),
            Text('Historial',
                style: GoogleFonts.cinzel(
                    fontSize: 18, fontWeight: FontWeight.w800, color: kGold)),
            const SizedBox(height: 6),
            if (game.log.isEmpty)
              const Text('Aún no hay jugadas.', style: TextStyle(color: kMute)),
            for (final l in game.log)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.white12))),
                child: Text(l, style: const TextStyle(fontSize: 14)),
              ),
            const SizedBox(height: 12),
            const Text(
              'Mantener: controlas el campo al inicio de tu turno. Conquistar: tomas un '
              'campo que aún no puntuaste este turno. Cada campo puntúa una vez por turno. '
              'Punto final: si llega por Conquistar y no puntuaste todos los campos este '
              'turno, robas una carta. Para ganar hay que llegar a la meta y estar '
              'estrictamente por delante. + y − sirven para efectos de cartas y correcciones.',
              style: TextStyle(fontSize: 13, color: kMute),
            ),
          ],
        ),
      );
    },
  );
}
