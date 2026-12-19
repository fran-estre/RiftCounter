import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Captura de un panel: su imagen y dónde estaba en pantalla.
class Shot {
  final ui.Image img;
  final Rect rect;
  final bool flipped;
  Shot(this.img, this.rect, this.flipped);
}

class Shard {
  final Path path;
  final Offset centroid, vel;
  final double spin;
  Shard(this.path, this.centroid, this.vel, this.spin);
}

class Spark {
  final Offset vel;
  final double size, life;
  Spark(this.vel, this.size, this.life);
}
