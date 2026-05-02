import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/pokemon.dart';
import '../models/pokemon_detail.dart';
import '../screens/detail_screen.dart';
import '../providers/pokemon_provider.dart';
import '../utils/helpers.dart';

class PokemonCard extends StatefulWidget {
  final Pokemon pokemon;

  const PokemonCard({super.key, required this.pokemon});

  @override
  State<PokemonCard> createState() => _PokemonCardState();
}

class _PokemonCardState extends State<PokemonCard> {
  bool isHovered = false;
  bool isPressed = false;
  Future<PokemonDetail?>? _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = context.read<PokemonProvider>().getPokemonDetail(
      widget.pokemon.id.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PokemonDetail?>(
      future: _detailFuture,
      builder: (context, snapshot) {
        final detail = snapshot.data;
        final primaryColor = detail?.types.isNotEmpty == true
            ? getTypeColor(detail!.types.first)
            : const Color(0xFFF0F4F8);

        final isActive = isHovered || isPressed;
        final scale = isPressed ? 0.95 : (isHovered ? 1.02 : 1.0);

        return MouseRegion(
          onEnter: (_) => setState(() => isHovered = true),
          onExit: (_) => setState(() => isHovered = false),
          child: GestureDetector(
            onTapDown: (_) => setState(() => isPressed = true),
            onTapUp: (_) => setState(() => isPressed = false),
            onTapCancel: () => setState(() => isPressed = false),
            onTap: () {
              final provider = context.read<PokemonProvider>();
              final index = provider.filteredPokemons.indexOf(widget.pokemon);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailScreen(
                    pokemon: widget.pokemon,
                    initialIndex: index,
                    pokemonsList: provider.filteredPokemons,
                  ),
                ),
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              transformAlignment: Alignment.center,
              transform: Matrix4.diagonal3Values(scale, scale, 1.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isActive
                      ? primaryColor.withValues(alpha: 0.5)
                      : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isActive
                        ? primaryColor.withValues(alpha: 0.15)
                        : Colors.black.withValues(alpha: 0.04),
                    blurRadius: isActive ? 20 : 15,
                    spreadRadius: isActive ? 2 : 0,
                    offset: Offset(0, isActive ? 12 : 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Círculo decorativo de fondo dinámico
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(
                        alpha: isActive ? 0.2 : 0.1,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Hero(
                      tag: 'pokemon_${widget.pokemon.id}',
                      child: CachedNetworkImage(
                        imageUrl: widget.pokemon.imageUrl,
                        height: 90,
                        placeholder: (context, url) => SizedBox(
                          height: 90,
                          child: CircularProgressIndicator(
                            color: primaryColor,
                            strokeWidth: 2,
                          ),
                        ),
                        errorWidget: (context, url, error) => const Icon(
                          Icons.catching_pokemon,
                          color: Colors.grey,
                          size: 50,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '#${widget.pokemon.id.toString().padLeft(3, '0')}',
                    style: TextStyle(
                      color: Colors.grey.shade600, // Más oscuro para contraste
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.pokemon.name[0].toUpperCase() +
                        widget.pokemon.name.substring(1).toLowerCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: Color(0xFF2D3142),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
