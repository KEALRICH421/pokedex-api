import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../models/pokemon_detail.dart';

class PokemonProvider extends ChangeNotifier {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://pokeapi.co/api/v2/'));

  List<Pokemon> _allPokemons = [];
  List<Pokemon> filteredPokemons = [];

  List<Pokemon> get allPokemons => _allPokemons;

  bool isLoading = false;
  String searchQuery = '';
  int selectedGeneration = 0; // 0 significa todas

  // Filtro de tipos
  List<String> selectedTypes = [];
  final List<String> availableTypes = [
    'normal',
    'fighting',
    'flying',
    'poison',
    'ground',
    'rock',
    'bug',
    'ghost',
    'steel',
    'fire',
    'water',
    'grass',
    'electric',
    'psychic',
    'ice',
    'dragon',
    'dark',
    'fairy',
  ];
  final Map<String, Set<String>> _typePokemonsCache = {};

  PokemonProvider() {
    loadAllPokemons();
  }

  Future<void> loadAllPokemons() async {
    isLoading = true;
    notifyListeners();

    try {
      // Limitamos a 1025 para obtener solo los Pokémon base (hasta la Gen 9)
      // y evitar las "formas" (IDs > 10000) que causan error 404 en la ruta species.
      final response = await _dio.get('pokemon?limit=1025');
      final List<dynamic> results = response.data['results'];

      _allPokemons = results.map((json) => Pokemon.fromJson(json)).toList();
      await _applyFiltersAsync();
    } catch (e, stackTrace) {
      debugPrint('Error cargando pokemons: $e\n$stackTrace');
      isLoading = false;
      notifyListeners();
    }
  }

  void search(String query) {
    searchQuery = query;
    _applyFiltersAsync();
  }

  void setGeneration(int gen) {
    selectedGeneration = gen;
    _applyFiltersAsync();
  }

  void toggleType(String type) {
    if (selectedTypes.contains(type)) {
      selectedTypes.remove(type);
    } else {
      if (selectedTypes.length < 2) {
        selectedTypes.add(type);
      } else {
        return; // Máximo 2 tipos
      }
    }
    _applyFiltersAsync();
  }

  Future<Set<String>> _getPokemonsForType(String type) async {
    if (_typePokemonsCache.containsKey(type)) return _typePokemonsCache[type]!;
    try {
      final res = await _dio.get('type/$type');
      final pokemonsInType = res.data['pokemon'] as List;
      final names = pokemonsInType
          .map((p) => p['pokemon']['name'] as String)
          .toSet();
      _typePokemonsCache[type] = names;
      return names;
    } catch (e, stackTrace) {
      debugPrint('Error cargando tipo $type: $e\n$stackTrace');
      return {};
    }
  }

  Future<void> _applyFiltersAsync() async {
    isLoading = true;
    notifyListeners();

    var temp = _allPokemons;

    // 1. Filtrar por generación
    if (selectedGeneration > 0) {
      int startId = 0, endId = 0;
      switch (selectedGeneration) {
        case 1:
          startId = 1;
          endId = 151;
          break;
        case 2:
          startId = 152;
          endId = 251;
          break;
        case 3:
          startId = 252;
          endId = 386;
          break;
        case 4:
          startId = 387;
          endId = 493;
          break;
        case 5:
          startId = 494;
          endId = 649;
          break;
        case 6:
          startId = 650;
          endId = 721;
          break;
        case 7:
          startId = 722;
          endId = 809;
          break;
        case 8:
          startId = 810;
          endId = 898;
          break;
        case 9:
          startId = 899;
          endId = 1025;
          break;
      }
      temp = temp.where((p) => p.id >= startId && p.id <= endId).toList();
    }

    // 2. Filtrar por tipos seleccionados (Intersección)
    if (selectedTypes.isNotEmpty) {
      List<Set<String>> typeSets = [];
      for (String type in selectedTypes) {
        typeSets.add(await _getPokemonsForType(type));
      }
      if (typeSets.isNotEmpty) {
        Set<String> intersected = typeSets.first;
        for (int i = 1; i < typeSets.length; i++) {
          intersected = intersected.intersection(typeSets[i]);
        }
        temp = temp.where((p) => intersected.contains(p.name)).toList();
      }
    }

    // 3. Filtrar por texto
    if (searchQuery.isNotEmpty) {
      temp = temp
          .where(
            (p) => p.name.toLowerCase().contains(searchQuery.toLowerCase()),
          )
          .toList();
    }

    filteredPokemons = temp;
    isLoading = false;
    notifyListeners();
  }

  final Map<String, PokemonDetail> _detailsCache = {};

  Future<PokemonDetail?> getPokemonDetail(String idOrName) async {
    if (_detailsCache.containsKey(idOrName)) {
      return _detailsCache[idOrName];
    }

    try {
      final response = await _dio.get('pokemon/$idOrName');

      // Obtener descripción y cadena de evolución
      String description = "Descripción no disponible.";
      List<Map<String, String>> evolutions = [];
      try {
        final speciesResponse = await _dio.get('pokemon-species/$idOrName');
        final entries = speciesResponse.data['flavor_text_entries'] as List;
        final esEntry = entries.firstWhere(
          (e) => e['language']['name'] == 'es',
          orElse: () => entries.firstWhere(
            (e) => e['language']['name'] == 'en',
            orElse: () => null,
          ),
        );
        if (esEntry != null) {
          description = esEntry['flavor_text']
              .replaceAll('\n', ' ')
              .replaceAll('\f', ' ');
        }

        // Obtener cadena de evolución
        if (speciesResponse.data['evolution_chain'] != null) {
          final evoChainUrl =
              speciesResponse.data['evolution_chain']['url'] as String;
          final evoResponse = await _dio.get(evoChainUrl);

          void traverseChain(Map<String, dynamic> node) {
            final species = node['species'];
            final url = species['url'] as String;
            final parts = url.split('/');
            final id = parts[parts.length - 2];

            evolutions.add({
              'id': id,
              'name': species['name'],
              'imageUrl':
                  'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png',
            });

            final evolvesTo = node['evolves_to'] as List;
            for (var evo in evolvesTo) {
              traverseChain(evo);
            }
          }

          traverseChain(evoResponse.data['chain']);
        }
      } catch (e, stackTrace) {
        debugPrint('Error cargando species/evolución: $e\n$stackTrace');
      }

      // Calcular debilidades reales usando la tabla de tipos
      Map<String, double> damageMultipliers = {
        for (var t in availableTypes) t: 1.0,
      };
      List<String> types = (response.data['types'] as List)
          .map((t) => t['type']['name'] as String)
          .toList();

      for (String typeName in types) {
        try {
          final typeRes = await _dio.get('type/$typeName');
          final damageRelations = typeRes.data['damage_relations'];

          for (var t in damageRelations['double_damage_from']) {
            if (damageMultipliers.containsKey(t['name'])) {
              damageMultipliers[t['name']] =
                  damageMultipliers[t['name']]! * 2.0;
            }
          }
          for (var t in damageRelations['half_damage_from']) {
            if (damageMultipliers.containsKey(t['name'])) {
              damageMultipliers[t['name']] =
                  damageMultipliers[t['name']]! * 0.5;
            }
          }
          for (var t in damageRelations['no_damage_from']) {
            if (damageMultipliers.containsKey(t['name'])) {
              damageMultipliers[t['name']] = 0.0;
            }
          }
        } catch (e, stackTrace) {
          debugPrint('Error cargando relaciones de daño: $e\n$stackTrace');
        }
      }

      // Filtrar los que hacen x2 o x4 de daño
      List<String> weaknesses = damageMultipliers.entries
          .where((e) => e.value > 1.0)
          .map((e) => e.key)
          .toList();

      final detail = PokemonDetail.fromJson(
        response.data,
        description,
        weaknesses,
        evolutions,
      );
      _detailsCache[idOrName] = detail;
      return detail;
    } catch (e, stackTrace) {
      debugPrint('Error cargando detalle: $e\n$stackTrace');
      return null;
    }
  }
}
