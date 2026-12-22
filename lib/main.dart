// Contador Riftbound — contador de puntos con animación de victoria.
//
// Reglas que aplica:
//  * Mantener / Conquistar: cada campo de batalla puntúa una vez por turno.
//  * Punto final: si llega por Conquistar y no puntuaste todos los campos
//    este turno, robas una carta en lugar del punto.
//  * Ganas al llegar a la meta yendo estrictamente por delante.

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/legends.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Legends.load();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const RiftApp());
}
