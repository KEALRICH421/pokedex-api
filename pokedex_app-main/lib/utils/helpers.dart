import 'package:flutter/material.dart';

const Map<String, String> typeTranslations = {
  'normal': 'normal',
  'fighting': 'lucha',
  'flying': 'volador',
  'poison': 'veneno',
  'ground': 'tierra',
  'rock': 'roca',
  'bug': 'bicho',
  'ghost': 'fantasma',
  'steel': 'acero',
  'fire': 'fuego',
  'water': 'agua',
  'grass': 'planta',
  'electric': 'eléctrico',
  'psychic': 'psíquico',
  'ice': 'hielo',
  'dragon': 'dragón',
  'dark': 'siniestro',
  'fairy': 'hada',
};

String translateType(String englishType) {
  return typeTranslations[englishType.toLowerCase()] ?? englishType;
}

const Map<String, Color> typeColors = {
  'normal': Color(0xFFA8A77A),
  'lucha': Color(0xFFC22E28),
  'volador': Color(0xFFA98FF3),
  'veneno': Color(0xFFA33EA1),
  'tierra': Color(0xFFE2BF65),
  'roca': Color(0xFFB6A136),
  'bicho': Color(0xFFA6B91A),
  'fantasma': Color(0xFF735797),
  'acero': Color(0xFFB7B7CE),
  'fuego': Color(0xFFEE8130),
  'agua': Color(0xFF6390F0),
  'planta': Color(0xFF7AC74C),
  'eléctrico': Color(0xFFF7D02C),
  'psíquico': Color(0xFFF95587),
  'hielo': Color(0xFF96D9D6),
  'dragón': Color(0xFF6F35FC),
  'siniestro': Color(0xFF705746),
  'hada': Color(0xFFD685AD),
};

Color getTypeColor(String type) {
  return typeColors[type.toLowerCase()] ?? Colors.blueGrey;
}

String getGeneration(int id) {
  if (id <= 151) return 'Gen 1';
  if (id <= 251) return 'Gen 2';
  if (id <= 386) return 'Gen 3';
  if (id <= 493) return 'Gen 4';
  if (id <= 649) return 'Gen 5';
  if (id <= 721) return 'Gen 6';
  if (id <= 809) return 'Gen 7';
  if (id <= 898) return 'Gen 8';
  return 'Gen 9';
}

IconData getTypeIcon(String type) {
  switch (type.toLowerCase()) {
    case 'fire': return Icons.local_fire_department_rounded;
    case 'water': return Icons.water_drop_rounded;
    case 'grass': return Icons.grass_rounded;
    case 'electric': return Icons.bolt_rounded;
    case 'psychic': return Icons.visibility_rounded;
    case 'ice': return Icons.ac_unit_rounded;
    case 'dragon': return Icons.whatshot_rounded;
    case 'dark': return Icons.dark_mode_rounded;
    case 'fairy': return Icons.auto_awesome_rounded;
    case 'normal': return Icons.lens_rounded;
    case 'fighting': return Icons.sports_mma_rounded;
    case 'flying': return Icons.air_rounded;
    case 'poison': return Icons.science_rounded;
    case 'ground': return Icons.landscape_rounded;
    case 'rock': return Icons.terrain_rounded;
    case 'bug': return Icons.bug_report_rounded;
    case 'ghost': return Icons.visibility_off_rounded;
    case 'steel': return Icons.shield_rounded;
    default: return Icons.category_rounded;
  }
}
