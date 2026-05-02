import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pokemon_provider.dart';
import '../widgets/pokemon_card.dart';
import '../utils/helpers.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showGenerationModal(BuildContext context, PokemonProvider provider) {
    final regions = [
      'Todas',
      'Kanto',
      'Johto',
      'Hoenn',
      'Sinnoh',
      'Teselia',
      'Kalos',
      'Alola',
      'Galar',
      'Paldea',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(25),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(40),
              topRight: Radius.circular(40),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Regiones / Generaciones',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2D3142),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Filtra los Pokémon según la región donde fueron descubiertos.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 25),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(regions.length, (index) {
                  final isSelected = provider.selectedGeneration == index;
                  return ChoiceChip(
                    label: Text(
                      index == 0
                          ? regions[index]
                          : '${regions[index]} (Gen $index)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : Colors.black87,
                        fontSize: 13,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: Colors.redAccent,
                    backgroundColor: const Color(0xFFF0F4F8),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onSelected: (selected) {
                      provider.setGeneration(index);
                      Navigator.pop(context);
                    },
                    elevation: isSelected ? 3 : 0,
                  );
                }),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PokemonProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pokédex')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
            child: Text(
              "¿Qué Pokémon\nestás buscando?",
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2D3142),
                height: 1.2,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextField(
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'Ej. Pikachu, Charizard...',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontWeight: FontWeight.w500,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Colors.grey.shade400,
                  ),
                  suffixIcon: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: provider.selectedGeneration > 0
                          ? Colors.redAccent
                          : Colors.redAccent.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.tune_rounded,
                        color: provider.selectedGeneration > 0
                            ? Colors.white
                            : Colors.redAccent,
                        size: 20,
                      ),
                      onPressed: () => _showGenerationModal(context, provider),
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 18),
                ),
                onChanged: (value) {
                  context.read<PokemonProvider>().search(value);
                },
              ),
            ),
          ),

          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: provider.availableTypes.length,
              itemBuilder: (context, index) {
                final type = provider.availableTypes[index];
                final isSelected = provider.selectedTypes.contains(type);
                final color = getTypeColor(type);
                final icon = getTypeIcon(type);

                return Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: FilterChip(
                    avatar: Icon(
                      icon,
                      color: isSelected ? Colors.white : color,
                      size: 18,
                    ),
                    label: Text(
                      translateType(type).toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : color,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      provider.toggleType(type);
                    },
                    backgroundColor: Colors.white,
                    selectedColor: color,
                    checkmarkColor: Colors.transparent,
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(
                        color: isSelected
                            ? Colors.transparent
                            : color.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    elevation: isSelected ? 4 : 0,
                    shadowColor: color.withValues(alpha: 0.4),
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.redAccent),
                  )
                : provider.filteredPokemons.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.catching_pokemon,
                          size: 80,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          'No se encontraron Pokémon',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                        ),
                    itemCount: provider.filteredPokemons.length,
                    itemBuilder: (context, index) {
                      final pokemon = provider.filteredPokemons[index];
                      return PokemonCard(pokemon: pokemon);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
