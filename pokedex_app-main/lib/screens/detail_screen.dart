import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/pokemon.dart';
import '../models/pokemon_detail.dart';
import '../providers/pokemon_provider.dart';
import '../utils/helpers.dart';

class DetailScreen extends StatefulWidget {
  final Pokemon pokemon;
  final int initialIndex;
  final List<Pokemon> pokemonsList;

  const DetailScreen({
    super.key,
    required this.pokemon,
    required this.initialIndex,
    required this.pokemonsList,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10.0, top: 8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.black87,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.pokemonsList.length,
        itemBuilder: (context, index) {
          return _PokemonDetailPage(
            pokemon: widget.pokemonsList[index],
            allPokemons: context.read<PokemonProvider>().allPokemons,
          );
        },
      ),
    );
  }
}

class _PokemonDetailPage extends StatefulWidget {
  final Pokemon pokemon;
  final List<Pokemon> allPokemons;

  const _PokemonDetailPage({required this.pokemon, required this.allPokemons});

  @override
  State<_PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends State<_PokemonDetailPage> {
  bool isShiny = false;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PokemonDetail?>(
      future: context.read<PokemonProvider>().getPokemonDetail(
        widget.pokemon.id.toString(),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.redAccent),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: Text('Error cargando detalles'));
        }

        final detail = snapshot.data!;
        final primaryColor = detail.types.isNotEmpty
            ? getTypeColor(detail.types.first)
            : Colors.grey;

        final imageUrl = isShiny
            ? 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/shiny/${widget.pokemon.id}.png'
            : detail.imageUrl;

        return SingleChildScrollView(
          child: Column(
            children: [
              // Header curvo con color dinámico
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 80, bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.topRight,
                      children: [
                        // Fondo decorativo del Pokémon
                        Container(
                          width: 250,
                          height: 250,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: primaryColor.withValues(alpha: 0.1),
                          ),
                          child: Hero(
                            tag: 'pokemon_${widget.pokemon.id}',
                            child: CachedNetworkImage(
                              imageUrl: imageUrl,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error, size: 50),
                            ),
                          ),
                        ),
                        // Botón Shiny estilo burbuja
                        Positioned(
                          right: 10,
                          top: 10,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: Icon(
                                Icons.auto_awesome_rounded,
                                color: isShiny
                                    ? Colors.amber
                                    : Colors.grey.shade400,
                              ),
                              onPressed: () =>
                                  setState(() => isShiny = !isShiny),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      detail.name[0].toUpperCase() +
                          detail.name.substring(1).toLowerCase(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '#${widget.pokemon.id.toString().padLeft(3, '0')} • ${getGeneration(widget.pokemon.id)}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: detail.types
                          .map(
                            (type) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: getTypeColor(type),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: getTypeColor(
                                      type,
                                    ).withValues(alpha: 0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Text(
                                type.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),
                    // Descripción
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        detail.description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          fontStyle: FontStyle.italic,
                          color: Color(0xFF6B7280),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Estadísticas Base
                    const Text(
                      'Estadísticas Base',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Column(
                        children: [
                          _buildStatBar(
                            'PS',
                            detail.stats['hp'] ?? 0,
                            Colors.green.shade400,
                          ),
                          _buildStatBar(
                            'ATQ',
                            detail.stats['attack'] ?? 0,
                            Colors.red.shade400,
                          ),
                          _buildStatBar(
                            'DEF',
                            detail.stats['defense'] ?? 0,
                            Colors.blue.shade400,
                          ),
                          _buildStatBar(
                            'ATQ.E',
                            detail.stats['special-attack'] ?? 0,
                            Colors.purple.shade400,
                          ),
                          _buildStatBar(
                            'DEF.E',
                            detail.stats['special-defense'] ?? 0,
                            Colors.indigo.shade400,
                          ),
                          _buildStatBar(
                            'VEL',
                            detail.stats['speed'] ?? 0,
                            Colors.orange.shade400,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Físico
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildPhysicsCard(
                          Icons.height_rounded,
                          'Altura',
                          '${detail.height / 10} m',
                          primaryColor,
                        ),
                        _buildPhysicsCard(
                          Icons.fitness_center_rounded,
                          'Peso',
                          '${detail.weight / 10} kg',
                          primaryColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // Debilidades
                    if (detail.weaknesses.isNotEmpty) ...[
                      const Text(
                        'Debilidades',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: detail.weaknesses.map((w) {
                          final c = getTypeColor(w);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              color: c.withValues(alpha: 0.1),
                              border: Border.all(
                                color: c.withValues(alpha: 0.5),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  w.toUpperCase(),
                                  style: TextStyle(
                                    color: c,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 35),
                    ],

                    // Línea Evolutiva
                    if (detail.evolutions.length > 1) ...[
                      const Text(
                        'Línea Evolutiva',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: detail.evolutions.map((evo) {
                              final isLast = detail.evolutions.last == evo;
                              return Row(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      final targetId = int.parse(evo['id']!);
                                      final evoIndex = widget.allPokemons
                                          .indexWhere((p) => p.id == targetId);
                                      if (evoIndex != -1) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => DetailScreen(
                                              pokemon:
                                                  widget.allPokemons[evoIndex],
                                              initialIndex: evoIndex,
                                              pokemonsList: widget.allPokemons,
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 15,
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: primaryColor.withValues(
                                                alpha: 0.05,
                                              ),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: primaryColor.withValues(
                                                  alpha: 0.2,
                                                ),
                                                width: 2,
                                              ),
                                            ),
                                            child: CachedNetworkImage(
                                              imageUrl: evo['imageUrl']!,
                                              width: 55,
                                              placeholder: (context, url) =>
                                                  const SizedBox(
                                                    width: 55,
                                                    height: 55,
                                                    child:
                                                        CircularProgressIndicator(),
                                                  ),
                                              errorWidget:
                                                  (context, url, error) =>
                                                      const Icon(Icons.error),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            evo['name']![0].toUpperCase() +
                                                evo['name']!.substring(1),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                              color: Color(0xFF2D3142),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (!isLast)
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: Colors.grey.shade300,
                                      size: 20,
                                    ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatBar(String label, int value, Color color) {
    double progress = value / 150.0;
    if (progress > 1.0) progress = 1.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
          SizedBox(
            width: 35,
            child: Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2D3142),
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
                minHeight: 8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhysicsCard(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D3142),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
