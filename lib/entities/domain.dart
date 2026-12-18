import 'dart:ui';

class Domain {
  final String es;
  final Color color;
  const Domain(this.es, this.color);
}

const kDomains = <String, Domain>{
  'fury': Domain('Furia', Color(0xFFE5484D)),
  'calm': Domain('Calma', Color(0xFF2FB67C)),
  'mind': Domain('Mente', Color(0xFF4F86FF)),
  'body': Domain('Cuerpo', Color(0xFFFF8A3D)),
  'chaos': Domain('Caos', Color(0xFF9B5CFF)),
  'order': Domain('Orden', Color(0xFFE8B64C)),
};
