class Pokemon {
  final int id;
  final String name;
  final String url;

  Pokemon({
    required this.id,
    required this.name,
    required this.url,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    // Extract ID from URL (e.g., https://pokeapi.co/api/v2/pokemon/1/)
    final url = json['url'] as String;
    final parts = url.split('/');
    final id = int.parse(parts[parts.length - 2]);

    return Pokemon(
      id: id,
      name: json['name'],
      url: url,
    );
  }

  String get imageUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';
}
