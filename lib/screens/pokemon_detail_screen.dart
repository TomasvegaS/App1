import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/poke_service.dart';

const kPokeRed = Color(0xFFCC0000);
const kPokeYellow = Color(0xFFFFCC00);
const kCardBg = Color(0xFF16213E);
const kTextLight = Color(0xFFE0E0E0);
const kTextMuted = Color(0xFF9E9E9E);

final _favoritesStore = <String>{};

Color _bgColorForType(String type) {
  switch (type) {
    case 'fire':
      return const Color(0xFF2D1000);
    case 'water':
      return const Color(0xFF001A2D);
    case 'electric':
      return const Color(0xFF2D2200);
    case 'grass':
      return const Color(0xFF002D0A);
    case 'psychic':
      return const Color(0xFF2D0016);
    case 'normal':
      return const Color(0xFF1A1A1A);
    default:
      return const Color(0xFF1A1A2E);
  }
}

class PokemonDetailScreen extends StatefulWidget {
  final String idONombre;
  const PokemonDetailScreen({super.key, required this.idONombre});

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  Pokemon? _pokemon;
  bool _cargando = true;
  String? _error;
  bool _imageVisible = false;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _isFavorite = _favoritesStore.contains(widget.idONombre);
    _cargarPokemon();
  }

  Future<void> _cargarPokemon() async {
    setState(() {
      _cargando = true;
      _error = null;
      _imageVisible = false;
    });
    try {
      final pokemon = await PokeService().obtenerPokemon(widget.idONombre);
      setState(() {
        _pokemon = pokemon;
        _cargando = false;
      });
    } on Exception catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error inesperado: $e';
        _cargando = false;
      });
    }
  }

  void _toggleFavorite() {
    setState(() {
      if (_isFavorite) {
        _favoritesStore.remove(widget.idONombre);
      } else {
        _favoritesStore.add(widget.idONombre);
      }
      _isFavorite = !_isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return Scaffold(
        backgroundColor: const Color(0xFF1A1A2E),
        appBar: AppBar(title: const Text('Pokédex'), centerTitle: true),
        body: const Center(
          child: CircularProgressIndicator(color: kPokeYellow),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF1A1A2E),
        appBar: AppBar(title: const Text('Pokédex'), centerTitle: true),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.catching_pokemon, size: 64, color: kPokeYellow),
              const SizedBox(height: 16),
              Text(
                _error!,
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextButton.icon(
                onPressed: _cargarPokemon,
                icon: const Icon(Icons.refresh, color: kPokeYellow),
                label: const Text(
                  'Reintentar',
                  style: TextStyle(color: kPokeYellow),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final pokemon = _pokemon!;
    final bgColor = _bgColorForType(pokemon.types.first);

    return Theme(
      data: Theme.of(context).copyWith(scaffoldBackgroundColor: bgColor),
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: const Text(
            'Pokédex',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: IconButton(
                key: ValueKey(_isFavorite),
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.redAccent : Colors.white,
                ),
                onPressed: _toggleFavorite,
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              AnimatedOpacity(
                opacity: _imageVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeIn,
                child: Center(
                  child: Image.network(
                    pokemon.imageUrl,
                    height: 220,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted && !_imageVisible) {
                            setState(() => _imageVisible = true);
                          }
                        });
                        return child;
                      }
                      return const SizedBox(
                        height: 220,
                        child: Center(
                          child: CircularProgressIndicator(color: kPokeYellow),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stack) => const Icon(
                      Icons.catching_pokemon,
                      size: 80,
                      color: kPokeYellow,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${pokemon.id.toString().padLeft(3, '0')}',
                      style: const TextStyle(
                        color: kTextMuted,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          pokemon.name.toUpperCase(),
                          style: const TextStyle(
                            color: kTextLight,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Row(
                          children: pokemon.types
                              .map(
                                (t) => Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: _TypeChip(type: t),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _InfoItem(label: 'Altura', value: '${pokemon.height}m'),
                        _InfoItem(label: 'Peso', value: '${pokemon.weight}kg'),
                        _InfoItem(label: 'XP base', value: '${pokemon.baseXp}'),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(color: Colors.white12),
                    ),
                    const Text(
                      'Stats',
                      style: TextStyle(
                        color: kTextMuted,
                        fontSize: 13,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...pokemon.stats.map(
                      (s) => _StatBar(
                        name: s['name'] as String,
                        value: s['value'] as int,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String type;
  const _TypeChip({required this.type});

  Color _colorForType(String type) {
    switch (type) {
      case 'fire':
        return Colors.deepOrange;
      case 'water':
        return Colors.blue;
      case 'electric':
        return Colors.amber;
      case 'grass':
        return Colors.green;
      case 'psychic':
        return Colors.pink;
      case 'normal':
        return Colors.grey;
      default:
        return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _colorForType(type),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        type,
        style: const TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  const _InfoItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(color: kTextMuted, fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: kTextLight,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _StatBar extends StatelessWidget {
  final String name;
  final int value;
  const _StatBar({required this.name, required this.value});

  Color _barColor() {
    if (value >= 80) return Colors.green;
    if (value >= 50) return Colors.amber;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              name,
              style: const TextStyle(color: kTextMuted, fontSize: 12),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value / 150,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation(_barColor()),
                minHeight: 8,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Text(
              value.toString(),
              textAlign: TextAlign.right,
              style: const TextStyle(color: kTextLight, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
