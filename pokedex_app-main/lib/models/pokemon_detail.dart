import '../utils/helpers.dart';

class PokemonDetail {
  final int id;
  final String name;
  final int height;
  final int weight;
  final List<String> types;
  final String description;
  final List<String> weaknesses;
  final List<Map<String, String>> evolutions;
  final Map<String, int> stats;

  PokemonDetail({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    this.description = '',
    this.weaknesses = const [],
    this.evolutions = const [],
    this.stats = const {},
  });

  factory PokemonDetail.fromJson(Map<String, dynamic> json, [String description = '', List<String> weaknesses = const [], List<Map<String, String>> evolutions = const []]) {
    var typesList = json['types'] as List;
    List<String> types = typesList.map((t) => translateType(t['type']['name'] as String)).toList();

    Map<String, int> statsMap = {};
    if (json['stats'] != null) {
      for (var stat in json['stats']) {
        statsMap[stat['stat']['name'] as String] = stat['base_stat'] as int;
      }
    }

    return PokemonDetail(
      id: json['id'],
      name: json['name'],
      height: json['height'],
      weight: json['weight'],
      types: types,
      description: description,
      weaknesses: weaknesses.map((w) => translateType(w)).toList(),
      evolutions: evolutions,
      stats: statsMap,
    );
  }

  String get imageUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';
}
