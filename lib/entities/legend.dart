import 'dart:ui';

import '../core/colors.dart';
import 'domain.dart';

const kSets = <List<String>>[
  ['RAD', 'Radiance'],
  ['VEN', 'Vendetta'],
  ['UNL', 'Unleashed'],
  ['SFD', 'Spiritforged'],
  ['OGS', 'Proving Grounds'],
  ['OGN', 'Origins'],
];

class Legend {
  final String id, champion, title, set;
  final List<String> domains;
  const Legend(this.id, this.champion, this.title, this.set, this.domains);
  factory Legend.fromJson(Map<String, dynamic> j) => Legend(
        j['id'] as String,
        j['champion'] as String,
        j['title'] as String,
        j['set'] as String,
        (j['domains'] as List).cast<String>().toList(),
      );
  List<Color> get colors => [for (final d in domains) kDomains[d]?.color ?? kGold];
  String get domTxt => domains.map((d) => kDomains[d]?.es ?? d).join(' + ');
  String get key => ([...domains]..sort()).join(',');
}
