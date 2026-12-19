import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../entities/legend.dart';

Widget domDot(Color c, {double size = 10}) => Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
      ),
    );

Widget legendDots(Legend l) => Row(mainAxisSize: MainAxisSize.min, children: [
      for (final c in l.colors) Padding(padding: const EdgeInsets.only(right: 5), child: domDot(c)),
    ]);
