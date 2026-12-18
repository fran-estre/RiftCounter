import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../entities/legend.dart';

/// Lista de leyendas, leída de assets/leyendas_riftbound.json.
/// Para añadir leyendas nuevas basta con editar ese archivo.
class Legends {
  static List<Legend> all = [];
  static Map<String, Legend> byId = {};
  static Future<void> load() async {
    try {
      final raw = await rootBundle.loadString('assets/leyendas_riftbound.json');
      final j = jsonDecode(raw) as Map<String, dynamic>;
      all = (j['legends'] as List)
          .map((e) => Legend.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      byId = {for (final l in all) l.id: l};
    } catch (e) {
      debugPrint('No se pudieron cargar las leyendas: $e');
    }
  }
}
